import 'package:flutter/foundation.dart';
import '../model/exam_models.dart';
import '../model/student_exam_models.dart';
import '../repo/student_exam_repo.dart';
import '../repo/student_exam_repo_impl.dart';

class StudentExamProvider with ChangeNotifier {
  final StudentExamRepo _repo;

  StudentExamProvider({StudentExamRepo? repo})
    : _repo = repo ?? StudentExamRepoImpl();

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StudentProfileInfoModel? _student;
  StudentInstitutionInfoModel? _institution;
  List<StudentExamTermModel> _terms = [];
  List<StudentExamRoutineModel> _allRoutines = [];
  List<StudentExamResultModel> _allResults = [];
  List<ExamGradeScaleModel> _gradeScales = [];
  List<StudentExamDocumentModel> _documents = [];
  StudentExamSummaryModel _summary = const StudentExamSummaryModel();
  String? _selectedTermId;

  StudentProfileInfoModel? get student => _student;
  StudentInstitutionInfoModel? get institution => _institution;
  List<StudentExamTermModel> get terms => _terms;
  String? get selectedTermId => _selectedTermId;
  List<ExamGradeScaleModel> get gradeScales => _gradeScales;
  StudentExamSummaryModel get summary => _summary;
  List<StudentExamDocumentModel> get documents => _documents;

  StudentExamTermModel? get selectedTerm {
    if (_selectedTermId == null || _terms.isEmpty) {
      return _terms.isNotEmpty ? _terms.first : null;
    }
    return _terms.firstWhere(
      (t) => t.id == _selectedTermId,
      orElse: () => _terms.first,
    );
  }

  List<StudentExamRoutineModel> get routines {
    final termId =
        _selectedTermId ?? (terms.isNotEmpty ? terms.first.id : null);
    if (termId == null || termId.isEmpty) {
      return [];
    }
    return _allRoutines.where((r) => r.examTermId == termId).toList();
  }

  StudentExamRoutineModel? get nextExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = routines.where((r) {
      final examDate = DateTime(r.date.year, r.date.month, r.date.day);
      return !examDate.isBefore(today);
    }).toList();
    return upcoming.isNotEmpty ? upcoming.first : null;
  }

  List<StudentExamResultModel> get results {
    final termId =
        _selectedTermId ?? (terms.isNotEmpty ? terms.first.id : null);
    if (termId == null || termId.isEmpty) {
      return [];
    }
    return _allResults.where((r) => r.examTermId == termId).toList();
  }

  List<StudentExamDocumentModel> get termDocuments {
    final termId =
        _selectedTermId ?? (terms.isNotEmpty ? terms.first.id : null);
    if (termId == null || termId.isEmpty) {
      return [];
    }
    return _documents.where((d) => d.examTermId == termId).toList();
  }

  StudentExamDocumentModel? get admitCardDocument {
    try {
      return termDocuments.firstWhere(
        (d) => d.documentType.toUpperCase() == 'ADMIT_CARD',
      );
    } catch (_) {
      try {
        return _documents.firstWhere(
          (d) => d.documentType.toUpperCase() == 'ADMIT_CARD',
        );
      } catch (_) {
        return null;
      }
    }
  }

  List<StudentExamDocumentModel> get gradeSheetDocuments {
    return termDocuments
        .where(
          (d) =>
              d.documentType.toUpperCase() == 'MARKSHEET_OLD' ||
              d.documentType.toUpperCase() == 'MARKSHEET_NEW',
        )
        .toList();
  }

  List<StudentExamDocumentModel> get otherDocuments {
    return termDocuments
        .where(
          (d) =>
              d.documentType.toUpperCase() != 'ADMIT_CARD' &&
              d.documentType.toUpperCase() != 'MARKSHEET_OLD' &&
              d.documentType.toUpperCase() != 'MARKSHEET_NEW',
        )
        .toList();
  }

  void selectTerm(String termId) {
    if (_selectedTermId != termId) {
      _selectedTermId = termId;
      notifyListeners();
    }
  }

  Future<void> fetchExams({bool silent = false}) async {
    final hasData = _terms.isNotEmpty || _allRoutines.isNotEmpty;
    if (!silent && !hasData) {
      _loading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _repo.getStudentExams(),
        _repo.getStudentDocuments(),
      ]);

      final examPayload = results[0] as StudentExamPayloadModel;
      final docs = results[1] as List<StudentExamDocumentModel>;

      _student = examPayload.student;
      _institution = examPayload.institution;
      _terms = examPayload.terms;
      _allRoutines = examPayload.routines;
      _allResults = examPayload.results;
      _gradeScales = examPayload.gradeScales;
      _summary = examPayload.summary;
      _documents = docs.isNotEmpty ? docs : examPayload.documents;

      if (_terms.isNotEmpty) {
        if (_selectedTermId == null ||
            !_terms.any((t) => t.id == _selectedTermId)) {
          final admitDoc = _documents
              .where((d) => d.documentType.toUpperCase() == 'ADMIT_CARD')
              .firstOrNull;
          if (admitDoc != null && _terms.any((t) => t.id == admitDoc.examTermId)) {
            _selectedTermId = admitDoc.examTermId;
          } else {
            _selectedTermId = _terms.first.id;
          }
        }
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ StudentExamProvider error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
