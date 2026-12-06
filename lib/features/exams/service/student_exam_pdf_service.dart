import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:public_file_saver/public_file_saver.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/features/profile/model/profile_model.dart';
import 'package:sikshya_nexa/features/profile/model/student_profile_model.dart';
import 'package:sikshya_nexa/features/profile/provider/profile_provider.dart';
import 'student_exam_service.dart';

class StudentExamPdfService {
  static final StudentExamService _examService = StudentExamService();

  static const _brandColor = PdfColor.fromInt(0xFF1B4332);
  static const _darkText = PdfColor.fromInt(0xFF0F172A);
  static const _mutedText = PdfColor.fromInt(0xFF64748B);
  static const _lightBg = PdfColor.fromInt(0xFFF8FAFC);
  static const _borderColor = PdfColor.fromInt(0xFFE2E8F0);

  /// Resolves any relative URL to an absolute URL.
  static String? _resolveImageUrl(dynamic rawUrl) {
    if (rawUrl == null) return null;
    final str = rawUrl.toString().trim();
    if (str.isEmpty || str == 'null' || str == 'N/A') return null;
    if (str.startsWith('http://') || str.startsWith('https://')) return str;
    if (str.startsWith('/')) return '${ApiEndpoints.origin}$str';
    return '${ApiEndpoints.origin}/$str';
  }

  /// Downloads and caches an image provider with multiple fallbacks and auth headers.
  static Future<pw.ImageProvider?> _fetchNetworkImage(
    List<dynamic> candidates,
  ) async {
    final validUrls = <String>[];
    for (final c in candidates) {
      final resolved = _resolveImageUrl(c);
      if (resolved != null && !validUrls.contains(resolved)) {
        validUrls.add(resolved);
      }
    }

    if (validUrls.isEmpty) return null;

    Map<String, String>? headers;
    try {
      headers = await THttpHelper().getHeaders();
    } catch (_) {}

    for (final urlStr in validUrls) {
      try {
        final uri = Uri.parse(urlStr);
        final requestHeaders = THttpHelper.isTrustedApiHost(urlStr)
            ? headers
            : null;
        // Try with auth headers first when targeting trusted API host
        http.Response? res;
        try {
          res = await http
              .get(uri, headers: requestHeaders)
              .timeout(const Duration(seconds: 6));
        } catch (_) {}

        // Fallback to unauthenticated GET if auth headers caused issues
        if (requestHeaders != null &&
            (res == null || res.statusCode != 200 || res.bodyBytes.isEmpty)) {
          try {
            res = await http.get(uri).timeout(const Duration(seconds: 5));
          } catch (_) {}
        }

        if (res != null && res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
          return pw.MemoryImage(res.bodyBytes);
        }
      } catch (e) {
        debugPrint('⚠️ Error downloading image ($urlStr): $e');
      }
    }
    return null;
  }

  /// Generates and previews/downloads the official Admit Card PDF.
  static Future<void> generateAndDownloadAdmitCard(
    BuildContext context, {
    required String termId,
    required String documentNumber,
    UserProfile? profile,
    StudentProfileModel? studentProfile,
  }) async {
    // Resolve profile fallback if not passed directly
    UserProfile? userProf = profile;
    StudentProfileModel? studProf = studentProfile;
    if (userProf == null || studProf == null) {
      try {
        final prov = context.read<ProfileProvider>();
        userProf ??= prov.profile;
        studProf ??= prov.studentProfile;
      } catch (_) {}
    }

    _showGeneratingDialog(context, 'Preparing Official Admit Card...');

    try {
      final docData = await _examService.fetchDocumentDetail(
        termId,
        'ADMIT_CARD',
      );

      if (docData == null) {
        if (context.mounted) {
          _hideDialog(context);
          AppSnackbar.showError(
            context,
            'Admit card is not published for this term.',
          );
        }
        return;
      }

      final institution = docData['institution'] as Map? ?? {};
      final term = docData['term'] as Map? ?? {};
      final student = docData['student'] as Map? ?? {};
      final routines =
          (docData['routines'] as List?)?.whereType<Map>().toList() ?? [];
      final docNum = docData['documentNumber']?.toString() ?? documentNumber;

      // Extract details with fallback
      final instName =
          (institution['name'] ??
                  institution['institution_name'] ??
                  userProf?.institutionName ??
                  studProf?.institutionName ??
                  'NexaEDU Academy')
              .toString();
      final instAddress =
          (institution['address'] ??
                  userProf?.institutionAddress ??
                  userProf?.schoolAddress ??
                  '')
              .toString();
      final instPhone =
          (institution['official_phone'] ??
                  institution['phone'] ??
                  userProf?.schoolOfficialPhone ??
                  '')
              .toString();
      final instEmail =
          (institution['official_email'] ??
                  institution['email'] ??
                  userProf?.schoolOfficialEmail ??
                  '')
              .toString();

      final studentName =
          (student['full_name'] ??
                  student['name'] ??
                  studProf?.fullName ??
                  userProf?.fullName ??
                  'Student')
              .toString();
      final rollNum =
          (student['roll_number'] ??
                  student['rollNo'] ??
                  studProf?.rollNumber ??
                  '—')
              .toString();
      final className =
          (student['class_name'] ?? studProf?.className ?? 'Standard')
              .toString();
      final sectionName =
          (student['section_name'] ?? studProf?.sectionName ?? '').toString();
      final admNum =
          (student['admission_number'] ??
                  studProf?.iemisCode ??
                  studProf?.registrationNumber ??
                  'ADM-$rollNum')
              .toString();

      // Fetch images with complete fallbacks
      final logoImage = await _fetchNetworkImage([
        institution['logo_url'],
        institution['logo'],
        institution['logoUrl'],
        institution['institution_logo'],
        userProf?.institutionLogo,
        userProf?.institution?.logoUrl,
        studProf?.institution?.logoUrl,
      ]);

      final photoImage = await _fetchNetworkImage([
        student['profile_image_url'],
        student['profileImageUrl'],
        student['avatar_url'],
        student['photo'],
        student['image'],
        studProf?.profileImageUrl,
        userProf?.avatarUrl,
      ]);

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _borderColor, width: 1.5),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              padding: const pw.EdgeInsets.all(22),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // 1. Institution Header
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (logoImage != null)
                        pw.Container(
                          width: 50,
                          height: 50,
                          margin: const pw.EdgeInsets.only(right: 14),
                          child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                        )
                      else
                        pw.Container(
                          width: 48,
                          height: 48,
                          margin: const pw.EdgeInsets.only(right: 14),
                          decoration: pw.BoxDecoration(
                            color: _brandColor,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(6),
                            ),
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              instName.isNotEmpty ? instName[0] : 'S',
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 24,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              instName.toUpperCase(),
                              style: pw.TextStyle(
                                color: _brandColor,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                            if (instAddress.isNotEmpty)
                              pw.Text(
                                instAddress,
                                style: const pw.TextStyle(
                                  color: _mutedText,
                                  fontSize: 9.5,
                                ),
                              ),
                            if (instPhone.isNotEmpty || instEmail.isNotEmpty)
                              pw.Text(
                                '${instPhone.isNotEmpty ? 'Tel: $instPhone' : ''} ${instEmail.isNotEmpty ? '• Email: $instEmail' : ''}',
                                style: const pw.TextStyle(
                                  color: _mutedText,
                                  fontSize: 8.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: const pw.BoxDecoration(
                              color: _brandColor,
                              borderRadius: pw.BorderRadius.all(
                                pw.Radius.circular(4),
                              ),
                            ),
                            child: pw.Text(
                              'ADMIT CARD',
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            docNum,
                            style: pw.TextStyle(
                              color: _darkText,
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 12),
                  pw.Divider(color: _borderColor, thickness: 1),
                  pw.SizedBox(height: 8),

                  // 2. Term Title Ribbon
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 10,
                    ),
                    alignment: pw.Alignment.center,
                    decoration: const pw.BoxDecoration(
                      color: _lightBg,
                      borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Text(
                      '${(term['name'] ?? 'TERMINAL EXAMINATION').toString().toUpperCase()} ${(term['academic_year_name'] != null ? '• ${term['academic_year_name']}' : '')}',
                      style: pw.TextStyle(
                        color: _brandColor,
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 14),

                  // 3. Candidate Credentials & Photo Card
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: _borderColor, width: 0.8),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(6),
                      ),
                    ),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _buildCardInfoRow(
                                'Candidate Name',
                                studentName,
                                isBold: true,
                              ),
                              _buildCardInfoRow(
                                'Class / Section',
                                '$className ${sectionName.isNotEmpty ? '- Sec $sectionName' : ''}',
                              ),
                              _buildCardInfoRow('Roll Number', rollNum),
                              _buildCardInfoRow('Admission No.', admNum),
                              _buildCardInfoRow(
                                'Exam Center',
                                'Main Examination Hall / Center A',
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 14),
                        pw.Container(
                          width: 68,
                          height: 80,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: _borderColor,
                              width: 1.2,
                            ),
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                            color: _lightBg,
                          ),
                          child: photoImage != null
                              ? pw.ClipRRect(
                                  horizontalRadius: 3,
                                  verticalRadius: 3,
                                  child: pw.Image(
                                    photoImage,
                                    fit: pw.BoxFit.cover,
                                  ),
                                )
                              : pw.Center(
                                  child: pw.Column(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.center,
                                    children: [
                                      pw.Text(
                                        'CANDIDATE',
                                        style: const pw.TextStyle(
                                          color: _mutedText,
                                          fontSize: 7.5,
                                        ),
                                      ),
                                      pw.Text(
                                        'PHOTO',
                                        style: pw.TextStyle(
                                          color: _brandColor,
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 14),

                  // 4. Examination Schedule Table
                  pw.Text(
                    'EXAMINATION SCHEDULE & VENUE',
                    style: pw.TextStyle(
                      color: _brandColor,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  pw.SizedBox(height: 6),

                  pw.Table(
                    border: pw.TableBorder.all(color: _borderColor, width: 0.8),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: _lightBg),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: pw.Text(
                              'S.N.',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: pw.Text(
                              'Date',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: pw.Text(
                              'Time',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: pw.Text(
                              'Subject',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: pw.Text(
                              'Room / Venue',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (routines.isNotEmpty)
                        ...routines.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final r = entry.value;
                          final rawDate = r['exam_date']?.toString() ?? '-';
                          String fmtDate = rawDate;
                          try {
                            fmtDate = DateFormat(
                              'dd MMM yyyy',
                            ).format(DateTime.parse(rawDate));
                          } catch (_) {}

                          final start = r['start_time']?.toString() ?? '';
                          final end = r['end_time']?.toString() ?? '';
                          final timeStr = start.isNotEmpty
                              ? '$start - $end'
                              : '10:00 AM - 1:00 PM';

                          return pw.TableRow(
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: pw.Text(
                                  '$idx',
                                  style: const pw.TextStyle(fontSize: 8),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: pw.Text(
                                  fmtDate,
                                  style: const pw.TextStyle(fontSize: 8),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: pw.Text(
                                  timeStr,
                                  style: const pw.TextStyle(fontSize: 8),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: pw.Text(
                                  (r['subject_name'] ?? '-').toString(),
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: pw.Text(
                                  (r['room_name'] ?? 'Assigned Hall')
                                      .toString(),
                                  style: const pw.TextStyle(fontSize: 8),
                                ),
                              ),
                            ],
                          );
                        })
                      else
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                '1',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                'As Scheduled',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                '10:00 AM - 1:00 PM',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                'Terminal Subjects',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                'Assigned Exam Hall',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),

                  pw.SizedBox(height: 12),

                  // 5. Candidate Instructions
                  pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: _lightBg,
                      border: pw.Border.all(color: _borderColor, width: 0.8),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'IMPORTANT EXAMINATION RULES:',
                          style: pw.TextStyle(
                            color: _brandColor,
                            fontSize: 7.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          '1. Candidate must present this printed or digital official Admit Card at the entrance of each examination hall.\n'
                          '2. Report to the examination room at least 15 minutes before the scheduled commencement of the test.\n'
                          '3. Mobile phones, smartwatches, digital devices, and unauthorized paper materials are strictly prohibited.\n'
                          '4. Any candidate involved in unfair practices will face immediate cancellation of their examination.',
                          style: const pw.TextStyle(
                            color: _mutedText,
                            fontSize: 7,
                            lineSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  pw.Spacer(),

                  // 6. Signatures & Official Verification Footer
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 110,
                            height: 0.8,
                            color: _borderColor,
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            "Candidate's Signature",
                            style: const pw.TextStyle(
                              fontSize: 8,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: _brandColor, width: 1.0),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Text(
                          'OFFICIALLY VERIFIED',
                          style: pw.TextStyle(
                            color: _brandColor,
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 120,
                            height: 0.8,
                            color: _borderColor,
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Controller of Examinations / Principal',
                            style: const pw.TextStyle(
                              fontSize: 8,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final fileName = '${docNum}_AdmitCard.pdf';

      if (context.mounted) {
        _hideDialog(context);
        await _saveAndDownloadPdf(
          context: context,
          pdfBytes: pdfBytes,
          fileName: fileName,
          documentTitle: 'Admit Card',
        );
      }
    } catch (e) {
      debugPrint('❌ Error generating admit card: $e');
      if (context.mounted) {
        _hideDialog(context);
        AppSnackbar.showError(context, 'Could not generate Admit Card: $e');
      }
    }
  }

  /// Generates and previews/downloads the official Grade Sheet / Mark Sheet PDF.
  static Future<void> generateAndDownloadGradeSheet(
    BuildContext context, {
    required String termId,
    required String documentType,
    required String documentNumber,
    UserProfile? profile,
    StudentProfileModel? studentProfile,
  }) async {
    // Resolve profile fallback if not passed directly
    UserProfile? userProf = profile;
    StudentProfileModel? studProf = studentProfile;
    if (userProf == null || studProf == null) {
      try {
        final prov = context.read<ProfileProvider>();
        userProf ??= prov.profile;
        studProf ??= prov.studentProfile;
      } catch (_) {}
    }

    _showGeneratingDialog(context, 'Preparing Official Grade Sheet...');

    try {
      final docData = await _examService.fetchDocumentDetail(
        termId,
        documentType,
      );

      if (docData == null) {
        if (context.mounted) {
          _hideDialog(context);
          AppSnackbar.showError(
            context,
            'Grade sheet is not published for this term.',
          );
        }
        return;
      }

      final institution = docData['institution'] as Map? ?? {};
      final term = docData['term'] as Map? ?? {};
      final student = docData['student'] as Map? ?? {};
      final results =
          (docData['results'] as List?)?.whereType<Map>().toList() ?? [];
      final gradePoints = (docData['gradePoints'] as Map?) ?? {};
      final docNum = docData['documentNumber']?.toString() ?? documentNumber;

      // Institution metadata with fallbacks
      final instName =
          (institution['name'] ??
                  institution['institution_name'] ??
                  userProf?.institutionName ??
                  studProf?.institutionName ??
                  'NexaEDU Academy')
              .toString();
      final instAddress =
          (institution['address'] ??
                  userProf?.institutionAddress ??
                  userProf?.schoolAddress ??
                  '')
              .toString();
      final instPhone =
          (institution['official_phone'] ??
                  institution['phone'] ??
                  userProf?.schoolOfficialPhone ??
                  '')
              .toString();
      final instEmail =
          (institution['official_email'] ??
                  institution['email'] ??
                  userProf?.schoolOfficialEmail ??
                  '')
              .toString();

      // Student metadata with fallbacks
      final studentName =
          (student['full_name'] ??
                  student['name'] ??
                  studProf?.fullName ??
                  userProf?.fullName ??
                  'Student')
              .toString();
      final rollNum =
          (student['roll_number'] ??
                  student['rollNo'] ??
                  studProf?.rollNumber ??
                  '—')
              .toString();
      final className =
          (student['class_name'] ?? studProf?.className ?? 'Standard')
              .toString();
      final sectionName =
          (student['section_name'] ?? studProf?.sectionName ?? '').toString();
      final admNum =
          (student['admission_number'] ??
                  studProf?.iemisCode ??
                  studProf?.registrationNumber ??
                  'ADM-$rollNum')
              .toString();

      // Calculate totals
      double totalFull = 0.0;
      double totalObtained = 0.0;
      double totalGradePoints = 0.0;
      int validSubjects = 0;
      bool hasFailedAny = false;

      for (final r in results) {
        final full = (r['total_marks'] is num)
            ? (r['total_marks'] as num).toDouble()
            : 100.0;
        final pass = (r['pass_marks'] is num)
            ? (r['pass_marks'] as num).toDouble()
            : 40.0;
        final obt = (r['marks_obtained'] is num)
            ? (r['marks_obtained'] as num).toDouble()
            : 0.0;
        final isAbsent = r['is_absent'] == true || r['is_absent'] == 1;

        totalFull += full;
        if (!isAbsent) {
          totalObtained += obt;
          if (obt < pass) hasFailedAny = true;
        } else {
          hasFailedAny = true;
        }

        final gr = r['grade']?.toString() ?? '';
        if (gr.isNotEmpty && gradePoints[gr] != null) {
          final gp = (gradePoints[gr] is num)
              ? (gradePoints[gr] as num).toDouble()
              : 0.0;
          totalGradePoints += gp;
          validSubjects++;
        }
      }

      final pct = totalFull > 0
          ? ((totalObtained / totalFull) * 100).toStringAsFixed(1)
          : '-';
      final gpaStr = validSubjects > 0
          ? (totalGradePoints / validSubjects).toStringAsFixed(2)
          : '-';

      // Fetch images with complete fallbacks
      final logoImage = await _fetchNetworkImage([
        institution['logo_url'],
        institution['logo'],
        institution['logoUrl'],
        institution['institution_logo'],
        userProf?.institutionLogo,
        userProf?.institution?.logoUrl,
        studProf?.institution?.logoUrl,
      ]);

      final photoImage = await _fetchNetworkImage([
        student['profile_image_url'],
        student['profileImageUrl'],
        student['avatar_url'],
        student['photo'],
        student['image'],
        studProf?.profileImageUrl,
        userProf?.avatarUrl,
      ]);

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _borderColor, width: 1.5),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              padding: const pw.EdgeInsets.all(22),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // 1. Institution Header
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (logoImage != null)
                        pw.Container(
                          width: 50,
                          height: 50,
                          margin: const pw.EdgeInsets.only(right: 14),
                          child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                        )
                      else
                        pw.Container(
                          width: 48,
                          height: 48,
                          margin: const pw.EdgeInsets.only(right: 14),
                          decoration: pw.BoxDecoration(
                            color: _brandColor,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(6),
                            ),
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              instName.isNotEmpty ? instName[0] : 'S',
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 24,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              instName.toUpperCase(),
                              style: pw.TextStyle(
                                color: _brandColor,
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                            if (instAddress.isNotEmpty)
                              pw.Text(
                                instAddress,
                                style: const pw.TextStyle(
                                  color: _mutedText,
                                  fontSize: 9.5,
                                ),
                              ),
                            if (instPhone.isNotEmpty || instEmail.isNotEmpty)
                              pw.Text(
                                '${instPhone.isNotEmpty ? 'Tel: $instPhone' : ''} ${instEmail.isNotEmpty ? '• Email: $instEmail' : ''}',
                                style: const pw.TextStyle(
                                  color: _mutedText,
                                  fontSize: 8.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: const pw.BoxDecoration(
                              color: _brandColor,
                              borderRadius: pw.BorderRadius.all(
                                pw.Radius.circular(4),
                              ),
                            ),
                            child: pw.Text(
                              'GRADE SHEET',
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            docNum,
                            style: pw.TextStyle(
                              color: _darkText,
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 12),
                  pw.Divider(color: _borderColor, thickness: 1),
                  pw.SizedBox(height: 8),

                  // 2. Title Banner
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 10,
                    ),
                    alignment: pw.Alignment.center,
                    decoration: const pw.BoxDecoration(
                      color: _lightBg,
                      borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Text(
                      'OFFICIAL PERFORMANCE TRANSCRIPT - ${(term['name'] ?? 'TERMINAL EXAMINATION').toString().toUpperCase()} ${(term['academic_year_name'] != null ? '(${term['academic_year_name']})' : '')}',
                      style: pw.TextStyle(
                        color: _brandColor,
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 14),

                  // 3. Student Credentials & Candidate Photo Card
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: _borderColor, width: 0.8),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(6),
                      ),
                    ),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _buildCardInfoRow(
                                'Student Name',
                                studentName,
                                isBold: true,
                              ),
                              _buildCardInfoRow(
                                'Class / Section',
                                '$className ${sectionName.isNotEmpty ? '- Sec $sectionName' : ''}',
                              ),
                              _buildCardInfoRow('Roll Number', rollNum),
                              _buildCardInfoRow('Admission No.', admNum),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 14),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _buildCardInfoRow(
                                'Document No.',
                                docNum,
                                isBold: true,
                              ),
                              _buildCardInfoRow(
                                'Issued Date',
                                DateFormat(
                                  'dd MMM yyyy',
                                ).format(DateTime.now()),
                              ),
                              _buildCardInfoRow(
                                'Exam Term',
                                (term['name'] ?? 'Regular Term').toString(),
                              ),
                              _buildCardInfoRow(
                                'Result Status',
                                hasFailedAny
                                    ? 'NEEDS IMPROVEMENT'
                                    : 'PASSED & PROMOTED',
                                color: hasFailedAny
                                    ? PdfColor.fromInt(0xFFDC2626)
                                    : PdfColor.fromInt(0xFF059669),
                              ),
                            ],
                          ),
                        ),
                        if (photoImage != null) ...[
                          pw.SizedBox(width: 14),
                          pw.Container(
                            width: 60,
                            height: 72,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: _borderColor,
                                width: 1.0,
                              ),
                              borderRadius: const pw.BorderRadius.all(
                                pw.Radius.circular(4),
                              ),
                            ),
                            child: pw.ClipRRect(
                              horizontalRadius: 3,
                              verticalRadius: 3,
                              child: pw.Image(photoImage, fit: pw.BoxFit.cover),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 14),

                  // 4. Marks & Grades Table
                  pw.Text(
                    'ACADEMIC PERFORMANCE & SUBJECT-WISE GRADES',
                    style: pw.TextStyle(
                      color: _brandColor,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  pw.SizedBox(height: 6),

                  pw.Table(
                    border: pw.TableBorder.all(color: _borderColor, width: 0.8),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: _lightBg),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Text(
                              'S.N.',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Text(
                              'Subject Name',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Align(
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                'Full',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Align(
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                'Pass',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Align(
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                'Obtained',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Align(
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                'Grade',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 5,
                            ),
                            child: pw.Text(
                              'Remarks',
                              style: pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (results.isNotEmpty)
                        ...results.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final r = entry.value;
                          final isAbsent =
                              r['is_absent'] == true || r['is_absent'] == 1;
                          final obtStr = isAbsent
                              ? 'ABS'
                              : (r['marks_obtained'] != null
                                    ? (r['marks_obtained'] as num)
                                          .toStringAsFixed(1)
                                    : '-');

                          return pw.TableRow(
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Text(
                                  '$idx',
                                  style: const pw.TextStyle(fontSize: 7.5),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Text(
                                  (r['subject_name'] ?? '-').toString(),
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Align(
                                  alignment: pw.Alignment.centerRight,
                                  child: pw.Text(
                                    (r['total_marks'] ?? '100').toString(),
                                    style: const pw.TextStyle(fontSize: 7.5),
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Align(
                                  alignment: pw.Alignment.centerRight,
                                  child: pw.Text(
                                    (r['pass_marks'] ?? '40').toString(),
                                    style: const pw.TextStyle(fontSize: 7.5),
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Align(
                                  alignment: pw.Alignment.centerRight,
                                  child: pw.Text(
                                    obtStr,
                                    style: pw.TextStyle(
                                      fontSize: 8,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Align(
                                  alignment: pw.Alignment.center,
                                  child: pw.Text(
                                    (r['grade'] ?? '-').toString(),
                                    style: pw.TextStyle(
                                      fontSize: 8,
                                      fontWeight: pw.FontWeight.bold,
                                      color: _brandColor,
                                    ),
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4.5,
                                ),
                                child: pw.Text(
                                  (r['remarks'] ?? 'Good').toString(),
                                  style: const pw.TextStyle(fontSize: 7.5),
                                ),
                              ),
                            ],
                          );
                        })
                      else
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '1',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                'No published results',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '-',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '-',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '-',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '-',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: pw.Text(
                                '-',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),

                  pw.SizedBox(height: 12),

                  // 5. Performance Summary Box
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _lightBg,
                      border: pw.Border.all(color: _borderColor, width: 0.8),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem(
                          'Total Full Marks',
                          '${totalFull.toInt()}',
                        ),
                        _buildSummaryItem(
                          'Total Obtained',
                          '${totalObtained.toInt()}',
                        ),
                        _buildSummaryItem(
                          'Percentage',
                          pct != '-' ? '$pct%' : '-',
                        ),
                        _buildSummaryItem('Cumulative GPA', gpaStr),
                        _buildSummaryItem(
                          'Final Result',
                          hasFailedAny ? 'REVIEW' : 'PASS',
                          color: hasFailedAny
                              ? PdfColor.fromInt(0xFFDC2626)
                              : PdfColor.fromInt(0xFF059669),
                        ),
                      ],
                    ),
                  ),

                  pw.Spacer(),

                  // 6. Signatures Footer
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 95,
                            height: 0.8,
                            color: _borderColor,
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Class Teacher',
                            style: const pw.TextStyle(
                              fontSize: 7.5,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 95,
                            height: 0.8,
                            color: _borderColor,
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Exam Controller',
                            style: const pw.TextStyle(
                              fontSize: 7.5,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: _brandColor, width: 1.0),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Text(
                          'OFFICIAL SEAL',
                          style: pw.TextStyle(
                            color: _brandColor,
                            fontSize: 7.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 95,
                            height: 0.8,
                            color: _borderColor,
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Principal',
                            style: const pw.TextStyle(
                              fontSize: 7.5,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final fileName = '${docNum}_$documentType.pdf';

      if (context.mounted) {
        await _saveAndDownloadPdf(
          context: context,
          pdfBytes: pdfBytes,
          fileName: fileName,
          documentTitle: 'Grade Sheet',
        );
      }
    } catch (e) {
      debugPrint('❌ Error generating grade sheet: $e');
      if (context.mounted) {
        AppSnackbar.showError(context, 'Could not generate Grade Sheet: $e');
      }
    } finally {
      if (context.mounted) {
        _hideDialog(context);
      }
    }
  }

  static pw.Widget _buildCardInfoRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 85,
            child: pw.Text(
              '$label:',
              style: const pw.TextStyle(fontSize: 8, color: _mutedText),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: color ?? _darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryItem(
    String label,
    String value, {
    PdfColor? color,
  }) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 7.5, color: _mutedText),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9.5,
            color: color ?? _brandColor,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static void _showGeneratingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Downloading official PDF...',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _hideDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  /// Saves the generated PDF directly to the device's public Downloads directory and provides instant open capability.
  static Future<void> _saveAndDownloadPdf({
    required BuildContext context,
    required Uint8List pdfBytes,
    required String fileName,
    required String documentTitle,
  }) async {
    try {
      if (kIsWeb) {
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
        if (context.mounted) {
          AppSnackbar.show(
            context,
            message: '$documentTitle downloaded successfully',
            type: AppSnackbarType.success,
          );
        }
        return;
      }

      // 1. Save directly to public Downloads directory on the device
      try {
        await PublicFileSaver().save(
          bytes: pdfBytes,
          fileName: fileName,
          mimeType: 'application/pdf',
        );

        // 2. Cache to temp storage so OpenFile can immediately launch it
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/$fileName');
        await tempFile.writeAsBytes(pdfBytes);

        if (context.mounted) {
          AppSnackbar.show(
            context,
            message: '$documentTitle downloaded to Downloads ($fileName)',
            type: AppSnackbarType.success,
            action: SnackBarAction(
              label: 'OPEN',
              textColor: Colors.amberAccent,
              onPressed: () {
                OpenFile.open(tempFile.path);
              },
            ),
          );

          // Automatically open the downloaded PDF in default viewer
          try {
            await OpenFile.open(tempFile.path);
          } catch (_) {}
        }
      } catch (_) {
        // Fallback for restricted storage environments
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
        if (context.mounted) {
          AppSnackbar.show(
            context,
            message: '$documentTitle saved successfully',
            type: AppSnackbarType.success,
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error saving PDF: $e');
      if (context.mounted) {
        AppSnackbar.showError(context, 'Could not save PDF to Downloads: $e');
      }
    }
  }
}
