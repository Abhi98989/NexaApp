// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedAssignmentsTable extends CachedAssignments
    with TableInfo<$CachedAssignmentsTable, CachedAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assignmentTypeMeta = const VerificationMeta(
    'assignmentType',
  );
  @override
  late final GeneratedColumn<String> assignmentType = GeneratedColumn<String>(
    'assignment_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classNameMeta = const VerificationMeta(
    'className',
  );
  @override
  late final GeneratedColumn<String> className = GeneratedColumn<String>(
    'class_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionNameMeta = const VerificationMeta(
    'sectionName',
  );
  @override
  late final GeneratedColumn<String> sectionName = GeneratedColumn<String>(
    'section_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectNameMeta = const VerificationMeta(
    'subjectName',
  );
  @override
  late final GeneratedColumn<String> subjectName = GeneratedColumn<String>(
    'subject_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectCodeMeta = const VerificationMeta(
    'subjectCode',
  );
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
    'subject_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isClassTeacherMeta = const VerificationMeta(
    'isClassTeacher',
  );
  @override
  late final GeneratedColumn<bool> isClassTeacher = GeneratedColumn<bool>(
    'is_class_teacher',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_class_teacher" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _canTakeDailyAttendanceMeta =
      const VerificationMeta('canTakeDailyAttendance');
  @override
  late final GeneratedColumn<bool> canTakeDailyAttendance =
      GeneratedColumn<bool>(
        'can_take_daily_attendance',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("can_take_daily_attendance" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _canTakeSubjectAttendanceMeta =
      const VerificationMeta('canTakeSubjectAttendance');
  @override
  late final GeneratedColumn<bool> canTakeSubjectAttendance =
      GeneratedColumn<bool>(
        'can_take_subject_attendance',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("can_take_subject_attendance" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _isCollegeClassMeta = const VerificationMeta(
    'isCollegeClass',
  );
  @override
  late final GeneratedColumn<bool> isCollegeClass = GeneratedColumn<bool>(
    'is_college_class',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_college_class" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assignmentType,
    classId,
    className,
    sectionId,
    sectionName,
    subjectId,
    subjectName,
    subjectCode,
    isClassTeacher,
    canTakeDailyAttendance,
    canTakeSubjectAttendance,
    isCollegeClass,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('assignment_type')) {
      context.handle(
        _assignmentTypeMeta,
        assignmentType.isAcceptableOrUnknown(
          data['assignment_type']!,
          _assignmentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assignmentTypeMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('class_name')) {
      context.handle(
        _classNameMeta,
        className.isAcceptableOrUnknown(data['class_name']!, _classNameMeta),
      );
    } else if (isInserting) {
      context.missing(_classNameMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('section_name')) {
      context.handle(
        _sectionNameMeta,
        sectionName.isAcceptableOrUnknown(
          data['section_name']!,
          _sectionNameMeta,
        ),
      );
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    if (data.containsKey('subject_name')) {
      context.handle(
        _subjectNameMeta,
        subjectName.isAcceptableOrUnknown(
          data['subject_name']!,
          _subjectNameMeta,
        ),
      );
    }
    if (data.containsKey('subject_code')) {
      context.handle(
        _subjectCodeMeta,
        subjectCode.isAcceptableOrUnknown(
          data['subject_code']!,
          _subjectCodeMeta,
        ),
      );
    }
    if (data.containsKey('is_class_teacher')) {
      context.handle(
        _isClassTeacherMeta,
        isClassTeacher.isAcceptableOrUnknown(
          data['is_class_teacher']!,
          _isClassTeacherMeta,
        ),
      );
    }
    if (data.containsKey('can_take_daily_attendance')) {
      context.handle(
        _canTakeDailyAttendanceMeta,
        canTakeDailyAttendance.isAcceptableOrUnknown(
          data['can_take_daily_attendance']!,
          _canTakeDailyAttendanceMeta,
        ),
      );
    }
    if (data.containsKey('can_take_subject_attendance')) {
      context.handle(
        _canTakeSubjectAttendanceMeta,
        canTakeSubjectAttendance.isAcceptableOrUnknown(
          data['can_take_subject_attendance']!,
          _canTakeSubjectAttendanceMeta,
        ),
      );
    }
    if (data.containsKey('is_college_class')) {
      context.handle(
        _isCollegeClassMeta,
        isCollegeClass.isAcceptableOrUnknown(
          data['is_college_class']!,
          _isCollegeClassMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedAssignment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAssignment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assignmentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignment_type'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      className: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_name'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      sectionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_name'],
      ),
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      ),
      subjectName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_name'],
      ),
      subjectCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_code'],
      ),
      isClassTeacher: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_class_teacher'],
      )!,
      canTakeDailyAttendance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_take_daily_attendance'],
      )!,
      canTakeSubjectAttendance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_take_subject_attendance'],
      )!,
      isCollegeClass: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_college_class'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedAssignmentsTable createAlias(String alias) {
    return $CachedAssignmentsTable(attachedDatabase, alias);
  }
}

class CachedAssignment extends DataClass
    implements Insertable<CachedAssignment> {
  final String id;
  final String assignmentType;
  final String classId;
  final String className;
  final String? sectionId;
  final String? sectionName;
  final String? subjectId;
  final String? subjectName;
  final String? subjectCode;
  final bool isClassTeacher;
  final bool canTakeDailyAttendance;
  final bool canTakeSubjectAttendance;
  final bool isCollegeClass;
  final DateTime updatedAt;
  const CachedAssignment({
    required this.id,
    required this.assignmentType,
    required this.classId,
    required this.className,
    this.sectionId,
    this.sectionName,
    this.subjectId,
    this.subjectName,
    this.subjectCode,
    required this.isClassTeacher,
    required this.canTakeDailyAttendance,
    required this.canTakeSubjectAttendance,
    required this.isCollegeClass,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['assignment_type'] = Variable<String>(assignmentType);
    map['class_id'] = Variable<String>(classId);
    map['class_name'] = Variable<String>(className);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    if (!nullToAbsent || sectionName != null) {
      map['section_name'] = Variable<String>(sectionName);
    }
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<String>(subjectId);
    }
    if (!nullToAbsent || subjectName != null) {
      map['subject_name'] = Variable<String>(subjectName);
    }
    if (!nullToAbsent || subjectCode != null) {
      map['subject_code'] = Variable<String>(subjectCode);
    }
    map['is_class_teacher'] = Variable<bool>(isClassTeacher);
    map['can_take_daily_attendance'] = Variable<bool>(canTakeDailyAttendance);
    map['can_take_subject_attendance'] = Variable<bool>(
      canTakeSubjectAttendance,
    );
    map['is_college_class'] = Variable<bool>(isCollegeClass);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return CachedAssignmentsCompanion(
      id: Value(id),
      assignmentType: Value(assignmentType),
      classId: Value(classId),
      className: Value(className),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      sectionName: sectionName == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionName),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
      subjectName: subjectName == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectName),
      subjectCode: subjectCode == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectCode),
      isClassTeacher: Value(isClassTeacher),
      canTakeDailyAttendance: Value(canTakeDailyAttendance),
      canTakeSubjectAttendance: Value(canTakeSubjectAttendance),
      isCollegeClass: Value(isCollegeClass),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAssignment(
      id: serializer.fromJson<String>(json['id']),
      assignmentType: serializer.fromJson<String>(json['assignmentType']),
      classId: serializer.fromJson<String>(json['classId']),
      className: serializer.fromJson<String>(json['className']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      sectionName: serializer.fromJson<String?>(json['sectionName']),
      subjectId: serializer.fromJson<String?>(json['subjectId']),
      subjectName: serializer.fromJson<String?>(json['subjectName']),
      subjectCode: serializer.fromJson<String?>(json['subjectCode']),
      isClassTeacher: serializer.fromJson<bool>(json['isClassTeacher']),
      canTakeDailyAttendance: serializer.fromJson<bool>(
        json['canTakeDailyAttendance'],
      ),
      canTakeSubjectAttendance: serializer.fromJson<bool>(
        json['canTakeSubjectAttendance'],
      ),
      isCollegeClass: serializer.fromJson<bool>(json['isCollegeClass']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assignmentType': serializer.toJson<String>(assignmentType),
      'classId': serializer.toJson<String>(classId),
      'className': serializer.toJson<String>(className),
      'sectionId': serializer.toJson<String?>(sectionId),
      'sectionName': serializer.toJson<String?>(sectionName),
      'subjectId': serializer.toJson<String?>(subjectId),
      'subjectName': serializer.toJson<String?>(subjectName),
      'subjectCode': serializer.toJson<String?>(subjectCode),
      'isClassTeacher': serializer.toJson<bool>(isClassTeacher),
      'canTakeDailyAttendance': serializer.toJson<bool>(canTakeDailyAttendance),
      'canTakeSubjectAttendance': serializer.toJson<bool>(
        canTakeSubjectAttendance,
      ),
      'isCollegeClass': serializer.toJson<bool>(isCollegeClass),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedAssignment copyWith({
    String? id,
    String? assignmentType,
    String? classId,
    String? className,
    Value<String?> sectionId = const Value.absent(),
    Value<String?> sectionName = const Value.absent(),
    Value<String?> subjectId = const Value.absent(),
    Value<String?> subjectName = const Value.absent(),
    Value<String?> subjectCode = const Value.absent(),
    bool? isClassTeacher,
    bool? canTakeDailyAttendance,
    bool? canTakeSubjectAttendance,
    bool? isCollegeClass,
    DateTime? updatedAt,
  }) => CachedAssignment(
    id: id ?? this.id,
    assignmentType: assignmentType ?? this.assignmentType,
    classId: classId ?? this.classId,
    className: className ?? this.className,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    sectionName: sectionName.present ? sectionName.value : this.sectionName,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
    subjectName: subjectName.present ? subjectName.value : this.subjectName,
    subjectCode: subjectCode.present ? subjectCode.value : this.subjectCode,
    isClassTeacher: isClassTeacher ?? this.isClassTeacher,
    canTakeDailyAttendance:
        canTakeDailyAttendance ?? this.canTakeDailyAttendance,
    canTakeSubjectAttendance:
        canTakeSubjectAttendance ?? this.canTakeSubjectAttendance,
    isCollegeClass: isCollegeClass ?? this.isCollegeClass,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedAssignment copyWithCompanion(CachedAssignmentsCompanion data) {
    return CachedAssignment(
      id: data.id.present ? data.id.value : this.id,
      assignmentType: data.assignmentType.present
          ? data.assignmentType.value
          : this.assignmentType,
      classId: data.classId.present ? data.classId.value : this.classId,
      className: data.className.present ? data.className.value : this.className,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      sectionName: data.sectionName.present
          ? data.sectionName.value
          : this.sectionName,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      subjectName: data.subjectName.present
          ? data.subjectName.value
          : this.subjectName,
      subjectCode: data.subjectCode.present
          ? data.subjectCode.value
          : this.subjectCode,
      isClassTeacher: data.isClassTeacher.present
          ? data.isClassTeacher.value
          : this.isClassTeacher,
      canTakeDailyAttendance: data.canTakeDailyAttendance.present
          ? data.canTakeDailyAttendance.value
          : this.canTakeDailyAttendance,
      canTakeSubjectAttendance: data.canTakeSubjectAttendance.present
          ? data.canTakeSubjectAttendance.value
          : this.canTakeSubjectAttendance,
      isCollegeClass: data.isCollegeClass.present
          ? data.isCollegeClass.value
          : this.isCollegeClass,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAssignment(')
          ..write('id: $id, ')
          ..write('assignmentType: $assignmentType, ')
          ..write('classId: $classId, ')
          ..write('className: $className, ')
          ..write('sectionId: $sectionId, ')
          ..write('sectionName: $sectionName, ')
          ..write('subjectId: $subjectId, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('isClassTeacher: $isClassTeacher, ')
          ..write('canTakeDailyAttendance: $canTakeDailyAttendance, ')
          ..write('canTakeSubjectAttendance: $canTakeSubjectAttendance, ')
          ..write('isCollegeClass: $isCollegeClass, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assignmentType,
    classId,
    className,
    sectionId,
    sectionName,
    subjectId,
    subjectName,
    subjectCode,
    isClassTeacher,
    canTakeDailyAttendance,
    canTakeSubjectAttendance,
    isCollegeClass,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAssignment &&
          other.id == this.id &&
          other.assignmentType == this.assignmentType &&
          other.classId == this.classId &&
          other.className == this.className &&
          other.sectionId == this.sectionId &&
          other.sectionName == this.sectionName &&
          other.subjectId == this.subjectId &&
          other.subjectName == this.subjectName &&
          other.subjectCode == this.subjectCode &&
          other.isClassTeacher == this.isClassTeacher &&
          other.canTakeDailyAttendance == this.canTakeDailyAttendance &&
          other.canTakeSubjectAttendance == this.canTakeSubjectAttendance &&
          other.isCollegeClass == this.isCollegeClass &&
          other.updatedAt == this.updatedAt);
}

class CachedAssignmentsCompanion extends UpdateCompanion<CachedAssignment> {
  final Value<String> id;
  final Value<String> assignmentType;
  final Value<String> classId;
  final Value<String> className;
  final Value<String?> sectionId;
  final Value<String?> sectionName;
  final Value<String?> subjectId;
  final Value<String?> subjectName;
  final Value<String?> subjectCode;
  final Value<bool> isClassTeacher;
  final Value<bool> canTakeDailyAttendance;
  final Value<bool> canTakeSubjectAttendance;
  final Value<bool> isCollegeClass;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedAssignmentsCompanion({
    this.id = const Value.absent(),
    this.assignmentType = const Value.absent(),
    this.classId = const Value.absent(),
    this.className = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.sectionName = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.isClassTeacher = const Value.absent(),
    this.canTakeDailyAttendance = const Value.absent(),
    this.canTakeSubjectAttendance = const Value.absent(),
    this.isCollegeClass = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAssignmentsCompanion.insert({
    required String id,
    required String assignmentType,
    required String classId,
    required String className,
    this.sectionId = const Value.absent(),
    this.sectionName = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.isClassTeacher = const Value.absent(),
    this.canTakeDailyAttendance = const Value.absent(),
    this.canTakeSubjectAttendance = const Value.absent(),
    this.isCollegeClass = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assignmentType = Value(assignmentType),
       classId = Value(classId),
       className = Value(className);
  static Insertable<CachedAssignment> custom({
    Expression<String>? id,
    Expression<String>? assignmentType,
    Expression<String>? classId,
    Expression<String>? className,
    Expression<String>? sectionId,
    Expression<String>? sectionName,
    Expression<String>? subjectId,
    Expression<String>? subjectName,
    Expression<String>? subjectCode,
    Expression<bool>? isClassTeacher,
    Expression<bool>? canTakeDailyAttendance,
    Expression<bool>? canTakeSubjectAttendance,
    Expression<bool>? isCollegeClass,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assignmentType != null) 'assignment_type': assignmentType,
      if (classId != null) 'class_id': classId,
      if (className != null) 'class_name': className,
      if (sectionId != null) 'section_id': sectionId,
      if (sectionName != null) 'section_name': sectionName,
      if (subjectId != null) 'subject_id': subjectId,
      if (subjectName != null) 'subject_name': subjectName,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (isClassTeacher != null) 'is_class_teacher': isClassTeacher,
      if (canTakeDailyAttendance != null)
        'can_take_daily_attendance': canTakeDailyAttendance,
      if (canTakeSubjectAttendance != null)
        'can_take_subject_attendance': canTakeSubjectAttendance,
      if (isCollegeClass != null) 'is_college_class': isCollegeClass,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAssignmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? assignmentType,
    Value<String>? classId,
    Value<String>? className,
    Value<String?>? sectionId,
    Value<String?>? sectionName,
    Value<String?>? subjectId,
    Value<String?>? subjectName,
    Value<String?>? subjectCode,
    Value<bool>? isClassTeacher,
    Value<bool>? canTakeDailyAttendance,
    Value<bool>? canTakeSubjectAttendance,
    Value<bool>? isCollegeClass,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedAssignmentsCompanion(
      id: id ?? this.id,
      assignmentType: assignmentType ?? this.assignmentType,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      subjectCode: subjectCode ?? this.subjectCode,
      isClassTeacher: isClassTeacher ?? this.isClassTeacher,
      canTakeDailyAttendance:
          canTakeDailyAttendance ?? this.canTakeDailyAttendance,
      canTakeSubjectAttendance:
          canTakeSubjectAttendance ?? this.canTakeSubjectAttendance,
      isCollegeClass: isCollegeClass ?? this.isCollegeClass,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assignmentType.present) {
      map['assignment_type'] = Variable<String>(assignmentType.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (className.present) {
      map['class_name'] = Variable<String>(className.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (sectionName.present) {
      map['section_name'] = Variable<String>(sectionName.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (subjectName.present) {
      map['subject_name'] = Variable<String>(subjectName.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (isClassTeacher.present) {
      map['is_class_teacher'] = Variable<bool>(isClassTeacher.value);
    }
    if (canTakeDailyAttendance.present) {
      map['can_take_daily_attendance'] = Variable<bool>(
        canTakeDailyAttendance.value,
      );
    }
    if (canTakeSubjectAttendance.present) {
      map['can_take_subject_attendance'] = Variable<bool>(
        canTakeSubjectAttendance.value,
      );
    }
    if (isCollegeClass.present) {
      map['is_college_class'] = Variable<bool>(isCollegeClass.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('assignmentType: $assignmentType, ')
          ..write('classId: $classId, ')
          ..write('className: $className, ')
          ..write('sectionId: $sectionId, ')
          ..write('sectionName: $sectionName, ')
          ..write('subjectId: $subjectId, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('isClassTeacher: $isClassTeacher, ')
          ..write('canTakeDailyAttendance: $canTakeDailyAttendance, ')
          ..write('canTakeSubjectAttendance: $canTakeSubjectAttendance, ')
          ..write('isCollegeClass: $isCollegeClass, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedStudentsTable extends CachedStudents
    with TableInfo<$CachedStudentsTable, CachedStudent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedStudentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rollNumberMeta = const VerificationMeta(
    'rollNumber',
  );
  @override
  late final GeneratedColumn<String> rollNumber = GeneratedColumn<String>(
    'roll_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    membershipId,
    userId,
    classId,
    sectionId,
    fullName,
    rollNumber,
    avatarUrl,
    gender,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_students';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedStudent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('roll_number')) {
      context.handle(
        _rollNumberMeta,
        rollNumber.isAcceptableOrUnknown(data['roll_number']!, _rollNumberMeta),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedStudent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedStudent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      rollNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_number'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedStudentsTable createAlias(String alias) {
    return $CachedStudentsTable(attachedDatabase, alias);
  }
}

class CachedStudent extends DataClass implements Insertable<CachedStudent> {
  final String id;
  final String studentId;
  final String? membershipId;
  final String? userId;
  final String classId;
  final String? sectionId;
  final String fullName;
  final String? rollNumber;
  final String? avatarUrl;
  final String? gender;
  final DateTime updatedAt;
  const CachedStudent({
    required this.id,
    required this.studentId,
    this.membershipId,
    this.userId,
    required this.classId,
    this.sectionId,
    required this.fullName,
    this.rollNumber,
    this.avatarUrl,
    this.gender,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['student_id'] = Variable<String>(studentId);
    if (!nullToAbsent || membershipId != null) {
      map['membership_id'] = Variable<String>(membershipId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['class_id'] = Variable<String>(classId);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || rollNumber != null) {
      map['roll_number'] = Variable<String>(rollNumber);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedStudentsCompanion toCompanion(bool nullToAbsent) {
    return CachedStudentsCompanion(
      id: Value(id),
      studentId: Value(studentId),
      membershipId: membershipId == null && nullToAbsent
          ? const Value.absent()
          : Value(membershipId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      classId: Value(classId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      fullName: Value(fullName),
      rollNumber: rollNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(rollNumber),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedStudent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedStudent(
      id: serializer.fromJson<String>(json['id']),
      studentId: serializer.fromJson<String>(json['studentId']),
      membershipId: serializer.fromJson<String?>(json['membershipId']),
      userId: serializer.fromJson<String?>(json['userId']),
      classId: serializer.fromJson<String>(json['classId']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      fullName: serializer.fromJson<String>(json['fullName']),
      rollNumber: serializer.fromJson<String?>(json['rollNumber']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      gender: serializer.fromJson<String?>(json['gender']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studentId': serializer.toJson<String>(studentId),
      'membershipId': serializer.toJson<String?>(membershipId),
      'userId': serializer.toJson<String?>(userId),
      'classId': serializer.toJson<String>(classId),
      'sectionId': serializer.toJson<String?>(sectionId),
      'fullName': serializer.toJson<String>(fullName),
      'rollNumber': serializer.toJson<String?>(rollNumber),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'gender': serializer.toJson<String?>(gender),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedStudent copyWith({
    String? id,
    String? studentId,
    Value<String?> membershipId = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    String? classId,
    Value<String?> sectionId = const Value.absent(),
    String? fullName,
    Value<String?> rollNumber = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    DateTime? updatedAt,
  }) => CachedStudent(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    membershipId: membershipId.present ? membershipId.value : this.membershipId,
    userId: userId.present ? userId.value : this.userId,
    classId: classId ?? this.classId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    fullName: fullName ?? this.fullName,
    rollNumber: rollNumber.present ? rollNumber.value : this.rollNumber,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    gender: gender.present ? gender.value : this.gender,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedStudent copyWithCompanion(CachedStudentsCompanion data) {
    return CachedStudent(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      userId: data.userId.present ? data.userId.value : this.userId,
      classId: data.classId.present ? data.classId.value : this.classId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      rollNumber: data.rollNumber.present
          ? data.rollNumber.value
          : this.rollNumber,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      gender: data.gender.present ? data.gender.value : this.gender,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedStudent(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('membershipId: $membershipId, ')
          ..write('userId: $userId, ')
          ..write('classId: $classId, ')
          ..write('sectionId: $sectionId, ')
          ..write('fullName: $fullName, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('gender: $gender, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    membershipId,
    userId,
    classId,
    sectionId,
    fullName,
    rollNumber,
    avatarUrl,
    gender,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedStudent &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.membershipId == this.membershipId &&
          other.userId == this.userId &&
          other.classId == this.classId &&
          other.sectionId == this.sectionId &&
          other.fullName == this.fullName &&
          other.rollNumber == this.rollNumber &&
          other.avatarUrl == this.avatarUrl &&
          other.gender == this.gender &&
          other.updatedAt == this.updatedAt);
}

class CachedStudentsCompanion extends UpdateCompanion<CachedStudent> {
  final Value<String> id;
  final Value<String> studentId;
  final Value<String?> membershipId;
  final Value<String?> userId;
  final Value<String> classId;
  final Value<String?> sectionId;
  final Value<String> fullName;
  final Value<String?> rollNumber;
  final Value<String?> avatarUrl;
  final Value<String?> gender;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedStudentsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.userId = const Value.absent(),
    this.classId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.fullName = const Value.absent(),
    this.rollNumber = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.gender = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedStudentsCompanion.insert({
    required String id,
    required String studentId,
    this.membershipId = const Value.absent(),
    this.userId = const Value.absent(),
    required String classId,
    this.sectionId = const Value.absent(),
    required String fullName,
    this.rollNumber = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.gender = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       studentId = Value(studentId),
       classId = Value(classId),
       fullName = Value(fullName);
  static Insertable<CachedStudent> custom({
    Expression<String>? id,
    Expression<String>? studentId,
    Expression<String>? membershipId,
    Expression<String>? userId,
    Expression<String>? classId,
    Expression<String>? sectionId,
    Expression<String>? fullName,
    Expression<String>? rollNumber,
    Expression<String>? avatarUrl,
    Expression<String>? gender,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (membershipId != null) 'membership_id': membershipId,
      if (userId != null) 'user_id': userId,
      if (classId != null) 'class_id': classId,
      if (sectionId != null) 'section_id': sectionId,
      if (fullName != null) 'full_name': fullName,
      if (rollNumber != null) 'roll_number': rollNumber,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (gender != null) 'gender': gender,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedStudentsCompanion copyWith({
    Value<String>? id,
    Value<String>? studentId,
    Value<String?>? membershipId,
    Value<String?>? userId,
    Value<String>? classId,
    Value<String?>? sectionId,
    Value<String>? fullName,
    Value<String?>? rollNumber,
    Value<String?>? avatarUrl,
    Value<String?>? gender,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedStudentsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      membershipId: membershipId ?? this.membershipId,
      userId: userId ?? this.userId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (rollNumber.present) {
      map['roll_number'] = Variable<String>(rollNumber.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedStudentsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('membershipId: $membershipId, ')
          ..write('userId: $userId, ')
          ..write('classId: $classId, ')
          ..write('sectionId: $sectionId, ')
          ..write('fullName: $fullName, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('gender: $gender, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineAttendanceQueueTable extends OfflineAttendanceQueue
    with TableInfo<$OfflineAttendanceQueueTable, OfflineAttendanceQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineAttendanceQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordsJsonMeta = const VerificationMeta(
    'recordsJson',
  );
  @override
  late final GeneratedColumn<String> recordsJson = GeneratedColumn<String>(
    'records_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PENDING'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classId,
    sectionId,
    subjectId,
    date,
    type,
    recordsJson,
    syncStatus,
    lastError,
    createdAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_attendance_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineAttendanceQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('records_json')) {
      context.handle(
        _recordsJsonMeta,
        recordsJson.isAcceptableOrUnknown(
          data['records_json']!,
          _recordsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordsJsonMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineAttendanceQueueData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineAttendanceQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      recordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}records_json'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $OfflineAttendanceQueueTable createAlias(String alias) {
    return $OfflineAttendanceQueueTable(attachedDatabase, alias);
  }
}

class OfflineAttendanceQueueData extends DataClass
    implements Insertable<OfflineAttendanceQueueData> {
  final String id;
  final String classId;
  final String? sectionId;
  final String? subjectId;
  final String date;
  final String type;
  final String recordsJson;
  final String syncStatus;
  final String? lastError;
  final DateTime createdAt;
  final DateTime? syncedAt;
  const OfflineAttendanceQueueData({
    required this.id,
    required this.classId,
    this.sectionId,
    this.subjectId,
    required this.date,
    required this.type,
    required this.recordsJson,
    required this.syncStatus,
    this.lastError,
    required this.createdAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['class_id'] = Variable<String>(classId);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<String>(subjectId);
    }
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    map['records_json'] = Variable<String>(recordsJson);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  OfflineAttendanceQueueCompanion toCompanion(bool nullToAbsent) {
    return OfflineAttendanceQueueCompanion(
      id: Value(id),
      classId: Value(classId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
      date: Value(date),
      type: Value(type),
      recordsJson: Value(recordsJson),
      syncStatus: Value(syncStatus),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory OfflineAttendanceQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineAttendanceQueueData(
      id: serializer.fromJson<String>(json['id']),
      classId: serializer.fromJson<String>(json['classId']),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      subjectId: serializer.fromJson<String?>(json['subjectId']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      recordsJson: serializer.fromJson<String>(json['recordsJson']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'classId': serializer.toJson<String>(classId),
      'sectionId': serializer.toJson<String?>(sectionId),
      'subjectId': serializer.toJson<String?>(subjectId),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'recordsJson': serializer.toJson<String>(recordsJson),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  OfflineAttendanceQueueData copyWith({
    String? id,
    String? classId,
    Value<String?> sectionId = const Value.absent(),
    Value<String?> subjectId = const Value.absent(),
    String? date,
    String? type,
    String? recordsJson,
    String? syncStatus,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => OfflineAttendanceQueueData(
    id: id ?? this.id,
    classId: classId ?? this.classId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
    date: date ?? this.date,
    type: type ?? this.type,
    recordsJson: recordsJson ?? this.recordsJson,
    syncStatus: syncStatus ?? this.syncStatus,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  OfflineAttendanceQueueData copyWithCompanion(
    OfflineAttendanceQueueCompanion data,
  ) {
    return OfflineAttendanceQueueData(
      id: data.id.present ? data.id.value : this.id,
      classId: data.classId.present ? data.classId.value : this.classId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      recordsJson: data.recordsJson.present
          ? data.recordsJson.value
          : this.recordsJson,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineAttendanceQueueData(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('sectionId: $sectionId, ')
          ..write('subjectId: $subjectId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('recordsJson: $recordsJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    classId,
    sectionId,
    subjectId,
    date,
    type,
    recordsJson,
    syncStatus,
    lastError,
    createdAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineAttendanceQueueData &&
          other.id == this.id &&
          other.classId == this.classId &&
          other.sectionId == this.sectionId &&
          other.subjectId == this.subjectId &&
          other.date == this.date &&
          other.type == this.type &&
          other.recordsJson == this.recordsJson &&
          other.syncStatus == this.syncStatus &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.syncedAt == this.syncedAt);
}

class OfflineAttendanceQueueCompanion
    extends UpdateCompanion<OfflineAttendanceQueueData> {
  final Value<String> id;
  final Value<String> classId;
  final Value<String?> sectionId;
  final Value<String?> subjectId;
  final Value<String> date;
  final Value<String> type;
  final Value<String> recordsJson;
  final Value<String> syncStatus;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const OfflineAttendanceQueueCompanion({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.recordsJson = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineAttendanceQueueCompanion.insert({
    required String id,
    required String classId,
    this.sectionId = const Value.absent(),
    this.subjectId = const Value.absent(),
    required String date,
    required String type,
    required String recordsJson,
    this.syncStatus = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       classId = Value(classId),
       date = Value(date),
       type = Value(type),
       recordsJson = Value(recordsJson);
  static Insertable<OfflineAttendanceQueueData> custom({
    Expression<String>? id,
    Expression<String>? classId,
    Expression<String>? sectionId,
    Expression<String>? subjectId,
    Expression<String>? date,
    Expression<String>? type,
    Expression<String>? recordsJson,
    Expression<String>? syncStatus,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classId != null) 'class_id': classId,
      if (sectionId != null) 'section_id': sectionId,
      if (subjectId != null) 'subject_id': subjectId,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (recordsJson != null) 'records_json': recordsJson,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineAttendanceQueueCompanion copyWith({
    Value<String>? id,
    Value<String>? classId,
    Value<String?>? sectionId,
    Value<String?>? subjectId,
    Value<String>? date,
    Value<String>? type,
    Value<String>? recordsJson,
    Value<String>? syncStatus,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return OfflineAttendanceQueueCompanion(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      type: type ?? this.type,
      recordsJson: recordsJson ?? this.recordsJson,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (recordsJson.present) {
      map['records_json'] = Variable<String>(recordsJson.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineAttendanceQueueCompanion(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('sectionId: $sectionId, ')
          ..write('subjectId: $subjectId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('recordsJson: $recordsJson, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedAssignmentsTable cachedAssignments =
      $CachedAssignmentsTable(this);
  late final $CachedStudentsTable cachedStudents = $CachedStudentsTable(this);
  late final $OfflineAttendanceQueueTable offlineAttendanceQueue =
      $OfflineAttendanceQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedAssignments,
    cachedStudents,
    offlineAttendanceQueue,
  ];
}

typedef $$CachedAssignmentsTableCreateCompanionBuilder =
    CachedAssignmentsCompanion Function({
      required String id,
      required String assignmentType,
      required String classId,
      required String className,
      Value<String?> sectionId,
      Value<String?> sectionName,
      Value<String?> subjectId,
      Value<String?> subjectName,
      Value<String?> subjectCode,
      Value<bool> isClassTeacher,
      Value<bool> canTakeDailyAttendance,
      Value<bool> canTakeSubjectAttendance,
      Value<bool> isCollegeClass,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedAssignmentsTableUpdateCompanionBuilder =
    CachedAssignmentsCompanion Function({
      Value<String> id,
      Value<String> assignmentType,
      Value<String> classId,
      Value<String> className,
      Value<String?> sectionId,
      Value<String?> sectionName,
      Value<String?> subjectId,
      Value<String?> subjectName,
      Value<String?> subjectCode,
      Value<bool> isClassTeacher,
      Value<bool> canTakeDailyAttendance,
      Value<bool> canTakeSubjectAttendance,
      Value<bool> isCollegeClass,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAssignmentsTable> {
  $$CachedAssignmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignmentType => $composableBuilder(
    column: $table.assignmentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionName => $composableBuilder(
    column: $table.sectionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isClassTeacher => $composableBuilder(
    column: $table.isClassTeacher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canTakeDailyAttendance => $composableBuilder(
    column: $table.canTakeDailyAttendance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canTakeSubjectAttendance => $composableBuilder(
    column: $table.canTakeSubjectAttendance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCollegeClass => $composableBuilder(
    column: $table.isCollegeClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAssignmentsTable> {
  $$CachedAssignmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignmentType => $composableBuilder(
    column: $table.assignmentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionName => $composableBuilder(
    column: $table.sectionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isClassTeacher => $composableBuilder(
    column: $table.isClassTeacher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canTakeDailyAttendance => $composableBuilder(
    column: $table.canTakeDailyAttendance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canTakeSubjectAttendance => $composableBuilder(
    column: $table.canTakeSubjectAttendance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCollegeClass => $composableBuilder(
    column: $table.isCollegeClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAssignmentsTable> {
  $$CachedAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assignmentType => $composableBuilder(
    column: $table.assignmentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<String> get className =>
      $composableBuilder(column: $table.className, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get sectionName => $composableBuilder(
    column: $table.sectionName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isClassTeacher => $composableBuilder(
    column: $table.isClassTeacher,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canTakeDailyAttendance => $composableBuilder(
    column: $table.canTakeDailyAttendance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canTakeSubjectAttendance => $composableBuilder(
    column: $table.canTakeSubjectAttendance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCollegeClass => $composableBuilder(
    column: $table.isCollegeClass,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedAssignmentsTable,
          CachedAssignment,
          $$CachedAssignmentsTableFilterComposer,
          $$CachedAssignmentsTableOrderingComposer,
          $$CachedAssignmentsTableAnnotationComposer,
          $$CachedAssignmentsTableCreateCompanionBuilder,
          $$CachedAssignmentsTableUpdateCompanionBuilder,
          (
            CachedAssignment,
            BaseReferences<
              _$AppDatabase,
              $CachedAssignmentsTable,
              CachedAssignment
            >,
          ),
          CachedAssignment,
          PrefetchHooks Function()
        > {
  $$CachedAssignmentsTableTableManager(
    _$AppDatabase db,
    $CachedAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAssignmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assignmentType = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String> className = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> sectionName = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<String?> subjectName = const Value.absent(),
                Value<String?> subjectCode = const Value.absent(),
                Value<bool> isClassTeacher = const Value.absent(),
                Value<bool> canTakeDailyAttendance = const Value.absent(),
                Value<bool> canTakeSubjectAttendance = const Value.absent(),
                Value<bool> isCollegeClass = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAssignmentsCompanion(
                id: id,
                assignmentType: assignmentType,
                classId: classId,
                className: className,
                sectionId: sectionId,
                sectionName: sectionName,
                subjectId: subjectId,
                subjectName: subjectName,
                subjectCode: subjectCode,
                isClassTeacher: isClassTeacher,
                canTakeDailyAttendance: canTakeDailyAttendance,
                canTakeSubjectAttendance: canTakeSubjectAttendance,
                isCollegeClass: isCollegeClass,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assignmentType,
                required String classId,
                required String className,
                Value<String?> sectionId = const Value.absent(),
                Value<String?> sectionName = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<String?> subjectName = const Value.absent(),
                Value<String?> subjectCode = const Value.absent(),
                Value<bool> isClassTeacher = const Value.absent(),
                Value<bool> canTakeDailyAttendance = const Value.absent(),
                Value<bool> canTakeSubjectAttendance = const Value.absent(),
                Value<bool> isCollegeClass = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAssignmentsCompanion.insert(
                id: id,
                assignmentType: assignmentType,
                classId: classId,
                className: className,
                sectionId: sectionId,
                sectionName: sectionName,
                subjectId: subjectId,
                subjectName: subjectName,
                subjectCode: subjectCode,
                isClassTeacher: isClassTeacher,
                canTakeDailyAttendance: canTakeDailyAttendance,
                canTakeSubjectAttendance: canTakeSubjectAttendance,
                isCollegeClass: isCollegeClass,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedAssignmentsTable,
      CachedAssignment,
      $$CachedAssignmentsTableFilterComposer,
      $$CachedAssignmentsTableOrderingComposer,
      $$CachedAssignmentsTableAnnotationComposer,
      $$CachedAssignmentsTableCreateCompanionBuilder,
      $$CachedAssignmentsTableUpdateCompanionBuilder,
      (
        CachedAssignment,
        BaseReferences<
          _$AppDatabase,
          $CachedAssignmentsTable,
          CachedAssignment
        >,
      ),
      CachedAssignment,
      PrefetchHooks Function()
    >;
typedef $$CachedStudentsTableCreateCompanionBuilder =
    CachedStudentsCompanion Function({
      required String id,
      required String studentId,
      Value<String?> membershipId,
      Value<String?> userId,
      required String classId,
      Value<String?> sectionId,
      required String fullName,
      Value<String?> rollNumber,
      Value<String?> avatarUrl,
      Value<String?> gender,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedStudentsTableUpdateCompanionBuilder =
    CachedStudentsCompanion Function({
      Value<String> id,
      Value<String> studentId,
      Value<String?> membershipId,
      Value<String?> userId,
      Value<String> classId,
      Value<String?> sectionId,
      Value<String> fullName,
      Value<String?> rollNumber,
      Value<String?> avatarUrl,
      Value<String?> gender,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedStudentsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedStudentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedStudentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedStudentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedStudentsTable,
          CachedStudent,
          $$CachedStudentsTableFilterComposer,
          $$CachedStudentsTableOrderingComposer,
          $$CachedStudentsTableAnnotationComposer,
          $$CachedStudentsTableCreateCompanionBuilder,
          $$CachedStudentsTableUpdateCompanionBuilder,
          (
            CachedStudent,
            BaseReferences<_$AppDatabase, $CachedStudentsTable, CachedStudent>,
          ),
          CachedStudent,
          PrefetchHooks Function()
        > {
  $$CachedStudentsTableTableManager(
    _$AppDatabase db,
    $CachedStudentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedStudentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedStudentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedStudentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> studentId = const Value.absent(),
                Value<String?> membershipId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String?> rollNumber = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedStudentsCompanion(
                id: id,
                studentId: studentId,
                membershipId: membershipId,
                userId: userId,
                classId: classId,
                sectionId: sectionId,
                fullName: fullName,
                rollNumber: rollNumber,
                avatarUrl: avatarUrl,
                gender: gender,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String studentId,
                Value<String?> membershipId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                required String classId,
                Value<String?> sectionId = const Value.absent(),
                required String fullName,
                Value<String?> rollNumber = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedStudentsCompanion.insert(
                id: id,
                studentId: studentId,
                membershipId: membershipId,
                userId: userId,
                classId: classId,
                sectionId: sectionId,
                fullName: fullName,
                rollNumber: rollNumber,
                avatarUrl: avatarUrl,
                gender: gender,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedStudentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedStudentsTable,
      CachedStudent,
      $$CachedStudentsTableFilterComposer,
      $$CachedStudentsTableOrderingComposer,
      $$CachedStudentsTableAnnotationComposer,
      $$CachedStudentsTableCreateCompanionBuilder,
      $$CachedStudentsTableUpdateCompanionBuilder,
      (
        CachedStudent,
        BaseReferences<_$AppDatabase, $CachedStudentsTable, CachedStudent>,
      ),
      CachedStudent,
      PrefetchHooks Function()
    >;
typedef $$OfflineAttendanceQueueTableCreateCompanionBuilder =
    OfflineAttendanceQueueCompanion Function({
      required String id,
      required String classId,
      Value<String?> sectionId,
      Value<String?> subjectId,
      required String date,
      required String type,
      required String recordsJson,
      Value<String> syncStatus,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });
typedef $$OfflineAttendanceQueueTableUpdateCompanionBuilder =
    OfflineAttendanceQueueCompanion Function({
      Value<String> id,
      Value<String> classId,
      Value<String?> sectionId,
      Value<String?> subjectId,
      Value<String> date,
      Value<String> type,
      Value<String> recordsJson,
      Value<String> syncStatus,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });

class $$OfflineAttendanceQueueTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineAttendanceQueueTable> {
  $$OfflineAttendanceQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordsJson => $composableBuilder(
    column: $table.recordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineAttendanceQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineAttendanceQueueTable> {
  $$OfflineAttendanceQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordsJson => $composableBuilder(
    column: $table.recordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineAttendanceQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineAttendanceQueueTable> {
  $$OfflineAttendanceQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get recordsJson => $composableBuilder(
    column: $table.recordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$OfflineAttendanceQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineAttendanceQueueTable,
          OfflineAttendanceQueueData,
          $$OfflineAttendanceQueueTableFilterComposer,
          $$OfflineAttendanceQueueTableOrderingComposer,
          $$OfflineAttendanceQueueTableAnnotationComposer,
          $$OfflineAttendanceQueueTableCreateCompanionBuilder,
          $$OfflineAttendanceQueueTableUpdateCompanionBuilder,
          (
            OfflineAttendanceQueueData,
            BaseReferences<
              _$AppDatabase,
              $OfflineAttendanceQueueTable,
              OfflineAttendanceQueueData
            >,
          ),
          OfflineAttendanceQueueData,
          PrefetchHooks Function()
        > {
  $$OfflineAttendanceQueueTableTableManager(
    _$AppDatabase db,
    $OfflineAttendanceQueueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineAttendanceQueueTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineAttendanceQueueTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineAttendanceQueueTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> recordsJson = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineAttendanceQueueCompanion(
                id: id,
                classId: classId,
                sectionId: sectionId,
                subjectId: subjectId,
                date: date,
                type: type,
                recordsJson: recordsJson,
                syncStatus: syncStatus,
                lastError: lastError,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String classId,
                Value<String?> sectionId = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                required String date,
                required String type,
                required String recordsJson,
                Value<String> syncStatus = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineAttendanceQueueCompanion.insert(
                id: id,
                classId: classId,
                sectionId: sectionId,
                subjectId: subjectId,
                date: date,
                type: type,
                recordsJson: recordsJson,
                syncStatus: syncStatus,
                lastError: lastError,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineAttendanceQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineAttendanceQueueTable,
      OfflineAttendanceQueueData,
      $$OfflineAttendanceQueueTableFilterComposer,
      $$OfflineAttendanceQueueTableOrderingComposer,
      $$OfflineAttendanceQueueTableAnnotationComposer,
      $$OfflineAttendanceQueueTableCreateCompanionBuilder,
      $$OfflineAttendanceQueueTableUpdateCompanionBuilder,
      (
        OfflineAttendanceQueueData,
        BaseReferences<
          _$AppDatabase,
          $OfflineAttendanceQueueTable,
          OfflineAttendanceQueueData
        >,
      ),
      OfflineAttendanceQueueData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedAssignmentsTableTableManager get cachedAssignments =>
      $$CachedAssignmentsTableTableManager(_db, _db.cachedAssignments);
  $$CachedStudentsTableTableManager get cachedStudents =>
      $$CachedStudentsTableTableManager(_db, _db.cachedStudents);
  $$OfflineAttendanceQueueTableTableManager get offlineAttendanceQueue =>
      $$OfflineAttendanceQueueTableTableManager(
        _db,
        _db.offlineAttendanceQueue,
      );
}
