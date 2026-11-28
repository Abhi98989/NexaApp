import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// 1. Cached Teacher Class & Subject Assignments Table
class CachedAssignments extends Table {
  TextColumn get id => text()(); // e.g. composite or unique id
  TextColumn get assignmentType => text()(); // 'CLASS' or 'SUBJECT'
  TextColumn get classId => text()();
  TextColumn get className => text()();
  TextColumn get sectionId => text().nullable()();
  TextColumn get sectionName => text().nullable()();
  TextColumn get subjectId => text().nullable()();
  TextColumn get subjectName => text().nullable()();
  TextColumn get subjectCode => text().nullable()();
  BoolColumn get isClassTeacher =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get canTakeDailyAttendance =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get canTakeSubjectAttendance =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isCollegeClass =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 2. Cached Student Roster Table (Per Class / Section)
class CachedStudents extends Table {
  TextColumn get id =>
      text()(); // `${classId}_${sectionId ?? 'none'}_${studentId}`
  TextColumn get studentId => text()();
  TextColumn get membershipId => text().nullable()();
  TextColumn get userId => text().nullable()();
  TextColumn get classId => text()();
  TextColumn get sectionId => text().nullable()();
  TextColumn get fullName => text()();
  TextColumn get rollNumber => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get gender => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 3. Offline Attendance Queue Table (Pending Submissions)
class OfflineAttendanceQueue extends Table {
  TextColumn get id => text()(); // UUID or timestamp string
  TextColumn get classId => text()();
  TextColumn get sectionId => text().nullable()();
  TextColumn get subjectId => text().nullable()();
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get type => text()(); // 'DAILY' or 'SUBJECT'
  TextColumn get recordsJson =>
      text()(); // JSON string representation of List<AttendanceRecordModel>
  TextColumn get syncStatus => text().withDefault(
    const Constant('PENDING'),
  )(); // 'PENDING', 'SYNCING', 'SYNCED', 'FAILED'
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [CachedAssignments, CachedStudents, OfflineAttendanceQueue],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase();

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'sikshya_nexa_db');
  }

  // --- Assignments Queries ---
  Future<void> cacheAssignments(
    List<CachedAssignmentsCompanion> entries,
  ) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(cachedAssignments, entries);
    });
  }

  Future<void> clearAssignments() async {
    await delete(cachedAssignments).go();
  }

  Future<List<CachedAssignment>> getCachedAssignments() {
    return (select(
      cachedAssignments,
    )..orderBy([(t) => OrderingTerm(expression: t.className)])).get();
  }

  // --- Students Queries ---
  Future<void> cacheStudents(List<CachedStudentsCompanion> entries) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(cachedStudents, entries);
    });
  }

  Future<void> replaceStudentsForClass({
    required String classId,
    String? sectionId,
    required List<CachedStudentsCompanion> entries,
  }) async {
    final normalizedSection = (sectionId != null && sectionId.isNotEmpty)
        ? sectionId
        : null;
    await transaction(() async {
      await (delete(cachedStudents)..where(
            (t) => normalizedSection != null
                ? (t.classId.equals(classId) &
                      t.sectionId.equals(normalizedSection))
                : (t.classId.equals(classId) & t.sectionId.isNull()),
          ))
          .go();
      if (entries.isNotEmpty) {
        await batch((b) {
          b.insertAllOnConflictUpdate(cachedStudents, entries);
        });
      }
    });
  }

  Future<void> clearStudents() async {
    await delete(cachedStudents).go();
  }

  Future<List<CachedStudent>> getStudentsForClass({
    required String classId,
    String? sectionId,
    bool includeAllSections = false,
  }) {
    final query = select(cachedStudents)
      ..where((t) {
        if (sectionId != null && sectionId.isNotEmpty) {
          return t.classId.equals(classId) & t.sectionId.equals(sectionId);
        }
        return includeAllSections
            ? t.classId.equals(classId)
            : (t.classId.equals(classId) & t.sectionId.isNull());
      })
      ..orderBy([
        (t) => OrderingTerm(expression: t.rollNumber),
        (t) => OrderingTerm(expression: t.fullName),
      ]);
    return query.get();
  }

  // --- Offline Attendance Queue Queries ---
  Future<void> enqueueAttendance(OfflineAttendanceQueueCompanion entry) async {
    await into(offlineAttendanceQueue).insertOnConflictUpdate(entry);
  }

  Future<List<OfflineAttendanceQueueData>> getPendingAttendanceSubmissions() {
    return (select(offlineAttendanceQueue)
          ..where(
            (t) =>
                t.syncStatus.equals('PENDING') | t.syncStatus.equals('FAILED'),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
  }

  Stream<List<OfflineAttendanceQueueData>> watchPendingAttendanceSubmissions() {
    return (select(offlineAttendanceQueue)
          ..where(
            (t) =>
                t.syncStatus.equals('PENDING') | t.syncStatus.equals('FAILED'),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .watch();
  }

  Future<int> getPendingSubmissionsCount() async {
    final countExp = offlineAttendanceQueue.id.count();
    final query = selectOnly(offlineAttendanceQueue)
      ..addColumns([countExp])
      ..where(
        offlineAttendanceQueue.syncStatus.equals('PENDING') |
            offlineAttendanceQueue.syncStatus.equals('FAILED'),
      );
    final result = await query.map((row) => row.read(countExp)).getSingle();
    return result ?? 0;
  }

  Future<void> updateSyncStatus({
    required String id,
    required String status,
    String? error,
  }) async {
    await (update(offlineAttendanceQueue)..where((t) => t.id.equals(id))).write(
      OfflineAttendanceQueueCompanion(
        syncStatus: Value(status),
        lastError: Value(error),
        syncedAt: status == 'SYNCED'
            ? Value(DateTime.now())
            : const Value(null),
      ),
    );
  }

  Future<void> resetStaleSyncingSubmissions() async {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 5));
    await (update(offlineAttendanceQueue)..where(
          (t) =>
              t.syncStatus.equals('SYNCING') &
              t.createdAt.isSmallerThanValue(cutoff),
        ))
        .write(
          const OfflineAttendanceQueueCompanion(
            syncStatus: Value('PENDING'),
            lastError: Value('Reset from stale SYNCING state'),
          ),
        );
  }

  Future<void> deleteSyncedSubmissions() async {
    await (delete(offlineAttendanceQueue)..where(
          (t) =>
              t.syncStatus.equals('SYNCED') | t.syncStatus.equals('REJECTED'),
        ))
        .go();
  }

  Future<void> deleteSubmissionsForSession({
    required String classId,
    required String date,
    String? sectionId,
    String? subjectId,
  }) async {
    await (delete(offlineAttendanceQueue)..where((t) {
          var expr = t.classId.equals(classId) & t.date.equals(date);
          expr =
              expr &
              (sectionId == null
                  ? t.sectionId.isNull()
                  : t.sectionId.equals(sectionId));
          expr =
              expr &
              (subjectId == null
                  ? t.subjectId.isNull()
                  : t.subjectId.equals(subjectId));
          return expr;
        }))
        .go();
  }

  Future<void> deleteSubmissionById(String id) async {
    await (delete(offlineAttendanceQueue)..where((t) => t.id.equals(id))).go();
  }

  Future<void> clearAllPendingAttendanceSubmissions() async {
    await delete(offlineAttendanceQueue).go();
  }

  Future<List<OfflineAttendanceQueueData>> getAllQueueSubmissions() {
    return (select(offlineAttendanceQueue)..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
        .get();
  }
}
