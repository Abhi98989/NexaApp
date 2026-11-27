import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:public_file_saver/public_file_saver.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../profile/model/profile_model.dart';
import '../../../profile/model/student_profile_model.dart';
import '../../model/student_fee_model.dart';

class OfficialFeeReceiptDialog extends StatefulWidget {
  final FeePayment? payment;
  final FeeInvoice? invoice;
  final UserProfile? profile;
  final StudentProfileModel? studentProfile;

  const OfficialFeeReceiptDialog({
    super.key,
    this.payment,
    this.invoice,
    this.profile,
    this.studentProfile,
  });

  static void show(
    BuildContext context, {
    FeePayment? payment,
    FeeInvoice? invoice,
    UserProfile? profile,
    StudentProfileModel? studentProfile,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => OfficialFeeReceiptDialog(
        payment: payment,
        invoice: invoice,
        profile: profile,
        studentProfile: studentProfile,
      ),
    );
  }

  @override
  State<OfficialFeeReceiptDialog> createState() =>
      _OfficialFeeReceiptDialogState();
}

class _OfficialFeeReceiptDialogState extends State<OfficialFeeReceiptDialog> {
  bool _isDownloading = false;

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]}, ${dt.year} $hour:$min $ampm';
    } catch (_) {
      return raw;
    }
  }

  String _formatCurrency(double amount) {
    return 'Rs. ${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}';
  }

  String _getReceiptNumber() {
    if (widget.payment != null && widget.payment!.receiptNumber.isNotEmpty) {
      return widget.payment!.receiptNumber;
    }
    if (widget.invoice != null && widget.invoice!.invoiceNumber.isNotEmpty) {
      final cleanInv = widget.invoice!.invoiceNumber.replaceAll(
        RegExp(r'[^0-9A-Za-z]'),
        '',
      );
      return 'REC-$cleanInv';
    }
    return 'REC-OFFICIAL';
  }

  String _getInvoiceNumber() {
    if (widget.invoice != null && widget.invoice!.invoiceNumber.isNotEmpty) {
      return widget.invoice!.invoiceNumber;
    }
    if (widget.payment != null && widget.payment!.invoiceNumber.isNotEmpty) {
      return widget.payment!.invoiceNumber;
    }
    return 'INV-SETTLED';
  }

  String _getStudentName() {
    if (widget.profile?.fullName != null &&
        widget.profile!.fullName.trim().isNotEmpty) {
      return widget.profile!.fullName;
    }
    if (widget.studentProfile?.fullName != null &&
        widget.studentProfile!.fullName.trim().isNotEmpty) {
      return widget.studentProfile!.fullName;
    }
    return 'Student';
  }

  String _getInstitutionName() {
    if (widget.profile?.institutionName != null &&
        widget.profile!.institutionName!.trim().isNotEmpty) {
      return widget.profile!.institutionName!;
    }
    if (widget.studentProfile?.institutionName != null &&
        widget.studentProfile!.institutionName!.trim().isNotEmpty) {
      return widget.studentProfile!.institutionName!;
    }
    return 'NexaEDU Academy';
  }

  String _getInstitutionAddress() {
    return widget.profile?.institutionAddress ??
        widget.profile?.schoolAddress ??
        'Education Hub, Kathmandu';
  }

  String _getClassInfo() {
    final cName = widget.studentProfile?.className ?? '';
    final sName = widget.studentProfile?.sectionName ?? '';
    if (cName.isNotEmpty && sName.isNotEmpty) {
      return '$cName - Sec $sName';
    }
    if (cName.isNotEmpty) return cName;
    return 'Standard Class';
  }

  String _getRollNumber() {
    return widget.studentProfile?.rollNumber ?? '—';
  }

  String _getAdmissionNo() {
    return widget.studentProfile?.iemisCode ??
        widget.studentProfile?.registrationNumber ??
        'ADM-${_getRollNumber()}';
  }

  double _getPaidAmount() {
    if (widget.payment != null && widget.payment!.amount > 0) {
      return widget.payment!.amount;
    }
    if (widget.invoice != null && widget.invoice!.paidAmount > 0) {
      return widget.invoice!.paidAmount;
    }
    if (widget.invoice != null &&
        widget.invoice!.totalAmount > 0 &&
        widget.invoice!.isPaid) {
      return widget.invoice!.totalAmount;
    }
    return 0.0;
  }

  double _getTotalAmount() {
    if (widget.invoice != null && widget.invoice!.totalAmount > 0) {
      return widget.invoice!.totalAmount;
    }
    if (widget.payment != null && widget.payment!.amount > 0) {
      return widget.payment!.amount;
    }
    return _getPaidAmount();
  }

  double _getDueAmount() {
    if (widget.invoice != null) {
      return widget.invoice!.dueAmount;
    }
    return 0.0;
  }

  String _getPaymentMethod() {
    if (widget.payment != null && widget.payment!.paymentMethod.isNotEmpty) {
      return widget.payment!.paymentMethod.toUpperCase();
    }
    return 'ONLINE SETTLEMENT';
  }

  String _getPaidDate() {
    if (widget.payment != null && widget.payment!.paidAt.isNotEmpty) {
      return _formatDate(widget.payment!.paidAt);
    }
    if (widget.invoice != null && widget.invoice!.createdAt.isNotEmpty) {
      return _formatDate(widget.invoice!.createdAt);
    }
    return _formatDate(DateTime.now().toIso8601String());
  }

  void _copyReceiptToClipboard() {
    final receiptNum = _getReceiptNumber();
    final buffer = StringBuffer();
    buffer.writeln('==============================');
    buffer.writeln('OFFICIAL FEE INVOICE & RECEIPT');
    buffer.writeln(_getInstitutionName());
    if (_getInstitutionAddress().isNotEmpty) {
      buffer.writeln(_getInstitutionAddress());
    }
    buffer.writeln('==============================');
    buffer.writeln('Invoice No : ${_getInvoiceNumber()}');
    buffer.writeln('Receipt No : $receiptNum');
    buffer.writeln('Date       : ${_getPaidDate()}');
    buffer.writeln('Status     : PAID & SETTLED');
    buffer.writeln('Student    : ${_getStudentName()}');
    buffer.writeln('Class      : ${_getClassInfo()}');
    buffer.writeln('Roll No    : ${_getRollNumber()}');
    buffer.writeln('Payment Via: ${_getPaymentMethod()}');
    buffer.writeln('------------------------------');
    buffer.writeln('Total Billed: ${_formatCurrency(_getTotalAmount())}');
    buffer.writeln('Amount Paid : ${_formatCurrency(_getPaidAmount())}');
    buffer.writeln('Balance Due : ${_formatCurrency(_getDueAmount())}');
    buffer.writeln('==============================');
    buffer.writeln('Computer-generated authenticated receipt.');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    AppSnackbar.showSuccess(context, 'Invoice text copied to clipboard');
  }

  Future<void> _downloadInvoicePdf() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final receiptNum = _getReceiptNumber();
      final invNum = _getInvoiceNumber();
      final studentName = _getStudentName();
      final instName = _getInstitutionName();
      final instAddress = _getInstitutionAddress();
      final classInfo = _getClassInfo();
      final rollNum = _getRollNumber();
      final admNo = _getAdmissionNo();
      final paidDate = _getPaidDate();
      final payMethod = _getPaymentMethod();
      final paidAmount = _getPaidAmount();
      final totalAmount = _getTotalAmount();
      final dueAmount = _getDueAmount();
      final feeType =
          widget.invoice?.feeType ?? widget.payment?.feeType ?? 'Tuition Fee';
      final items = widget.invoice?.items ?? [];

      final doc = pw.Document();

      const brandColor = PdfColor.fromInt(0xFF1B4332);
      const darkTextColor = PdfColor.fromInt(0xFF0F172A);
      const mutedTextColor = PdfColor.fromInt(0xFF64748B);
      const lightBg = PdfColor.fromInt(0xFFF8FAFC);
      const borderColor = PdfColor.fromInt(0xFFE2E8F0);

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(36),
          build: (pw.Context pwContext) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(28),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor, width: 1.5),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // Header Top Row
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              instName.toUpperCase(),
                              style: pw.TextStyle(
                                color: brandColor,
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            if (instAddress.isNotEmpty)
                              pw.Text(
                                instAddress,
                                style: const pw.TextStyle(
                                  color: mutedTextColor,
                                  fontSize: 9.5,
                                ),
                              ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Email: contact@${instName.replaceAll(' ', '').toLowerCase()}.edu.np',
                              style: const pw.TextStyle(
                                color: mutedTextColor,
                                fontSize: 8.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            'FEE INVOICE',
                            style: pw.TextStyle(
                              color: brandColor,
                              fontSize: 20,
                              fontWeight: pw.FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3.5,
                            ),
                            decoration: pw.BoxDecoration(
                              color: const PdfColor.fromInt(0xFFECFDF5),
                              borderRadius: const pw.BorderRadius.all(
                                pw.Radius.circular(4),
                              ),
                              border: pw.Border.all(
                                color: const PdfColor.fromInt(0xFFA7F3D0),
                              ),
                            ),
                            child: pw.Text(
                              'PAID & SETTLED',
                              style: pw.TextStyle(
                                color: const PdfColor.fromInt(0xFF059669),
                                fontSize: 9.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 20),
                  pw.Divider(color: borderColor, thickness: 1),
                  pw.SizedBox(height: 14),

                  // 2-Column: Bill To & Invoice Info
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Left: Bill To
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: const pw.BoxDecoration(
                            color: lightBg,
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(6),
                            ),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'BILLED TO',
                                style: pw.TextStyle(
                                  color: brandColor,
                                  fontSize: 8.5,
                                  fontWeight: pw.FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.Text(
                                studentName,
                                style: pw.TextStyle(
                                  color: darkTextColor,
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                'Class & Sec: $classInfo',
                                style: const pw.TextStyle(
                                  fontSize: 9,
                                  color: mutedTextColor,
                                ),
                              ),
                              pw.Text(
                                'Roll Number: $rollNum',
                                style: const pw.TextStyle(
                                  fontSize: 9,
                                  color: mutedTextColor,
                                ),
                              ),
                              pw.Text(
                                'Admission No: $admNo',
                                style: const pw.TextStyle(
                                  fontSize: 9,
                                  color: mutedTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 16),
                      // Right: Invoice Info
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: const pw.BoxDecoration(
                            color: lightBg,
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(6),
                            ),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'INVOICE DETAILS',
                                style: pw.TextStyle(
                                  color: brandColor,
                                  fontSize: 8.5,
                                  fontWeight: pw.FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              _buildPdfMetaRow('Invoice No', invNum),
                              _buildPdfMetaRow('Receipt No', receiptNum),
                              _buildPdfMetaRow('Issue Date', paidDate),
                              _buildPdfMetaRow('Payment Method', payMethod),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 20),

                  // Items Table
                  pw.Table(
                    border: pw.TableBorder.all(color: borderColor, width: 0.8),
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: lightBg),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: pw.Text(
                              'S.N.',
                              style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: pw.Text(
                              'Fee Head / Particulars',
                              style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: pw.Align(
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                'Amount (NPR)',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (items.isNotEmpty)
                        ...items.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final it = entry.value;
                          return pw.TableRow(
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: pw.Text(
                                  '$idx',
                                  style: const pw.TextStyle(fontSize: 9),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: pw.Text(
                                  it.headName,
                                  style: const pw.TextStyle(fontSize: 9),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: pw.Align(
                                  alignment: pw.Alignment.centerRight,
                                  child: pw.Text(
                                    _formatCurrency(it.amount),
                                    style: const pw.TextStyle(fontSize: 9),
                                  ),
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
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                '1',
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: pw.Text(
                                feeType,
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: pw.Align(
                                alignment: pw.Alignment.centerRight,
                                child: pw.Text(
                                  _formatCurrency(totalAmount),
                                  style: const pw.TextStyle(fontSize: 9),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),

                  pw.SizedBox(height: 16),

                  // Financial Totals
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.SizedBox(
                      width: 240,
                      child: pw.Column(
                        children: [
                          if (widget.invoice != null &&
                              widget.invoice!.subtotal > 0 &&
                              widget.invoice!.subtotal != totalAmount)
                            _buildPdfSummaryRow(
                              'Subtotal',
                              _formatCurrency(widget.invoice!.subtotal),
                            ),
                          if (widget.invoice != null &&
                              (widget.invoice!.scholarshipAmount > 0 ||
                                  widget.invoice!.concessionAmount > 0))
                            _buildPdfSummaryRow(
                              'Scholarship / Discount',
                              '- ${_formatCurrency(widget.invoice!.scholarshipAmount + widget.invoice!.concessionAmount)}',
                              color: const PdfColor.fromInt(0xFF059669),
                            ),
                          _buildPdfSummaryRow(
                            'Total Invoiced',
                            _formatCurrency(totalAmount),
                            isBold: true,
                          ),
                          pw.Divider(color: borderColor, thickness: 0.8),
                          _buildPdfSummaryRow(
                            'Amount Paid',
                            _formatCurrency(paidAmount),
                            isBold: true,
                            color: brandColor,
                            fontSize: 11,
                          ),
                          _buildPdfSummaryRow(
                            'Balance Outstanding',
                            dueAmount <= 0
                                ? 'Rs. 0.00 (Cleared)'
                                : _formatCurrency(dueAmount),
                            color: dueAmount <= 0
                                ? const PdfColor.fromInt(0xFF059669)
                                : const PdfColor.fromInt(0xFFDC2626),
                          ),
                        ],
                      ),
                    ),
                  ),

                  pw.Spacer(),

                  // Bottom Stamp & Disclaimers
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: const pw.BoxDecoration(
                      color: lightBg,
                      borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'TERMS & VERIFICATION:',
                                style: pw.TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: pw.FontWeight.bold,
                                  color: mutedTextColor,
                                ),
                              ),
                              pw.Text(
                                'This is an authentic computer-generated official student fee invoice and receipt.\nPayments once settled are non-refundable. Valid for official academic submissions.',
                                style: const pw.TextStyle(
                                  fontSize: 7.5,
                                  color: mutedTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: brandColor,
                              width: 1.2,
                            ),
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                          ),
                          child: pw.Text(
                            'AUTHENTICATED',
                            style: pw.TextStyle(
                              color: brandColor,
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final pdfBytes = await doc.save();
      final fileName = 'Fee_Invoice_${receiptNum.replaceAll(' ', '_')}.pdf';

      if (kIsWeb) {
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
        if (mounted) {
          AppSnackbar.showSuccess(
            context,
            'Invoice PDF downloaded successfully',
          );
        }
        return;
      }

      // Save directly to device public Downloads folder
      try {
        await PublicFileSaver().save(
          bytes: pdfBytes,
          fileName: fileName,
          mimeType: 'application/pdf',
        );

        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/$fileName');
        await tempFile.writeAsBytes(pdfBytes);

        if (mounted) {
          AppSnackbar.show(
            context,
            message: 'Invoice downloaded to Downloads ($fileName)',
            type: AppSnackbarType.success,
            action: SnackBarAction(
              label: 'OPEN',
              textColor: Colors.amberAccent,
              onPressed: () {
                OpenFile.open(tempFile.path);
              },
            ),
          );

          try {
            await OpenFile.open(tempFile.path);
          } catch (_) {}
        }
      } catch (_) {
        // Fallback for devices where PublicFileSaver permissions are restricted
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
        if (mounted) {
          AppSnackbar.showSuccess(context, 'Invoice saved successfully');
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Download failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  pw.Widget _buildPdfMetaRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: 8.5,
                color: PdfColor.fromInt(0xFF64748B),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? color,
    double fontSize = 9,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: const PdfColor.fromInt(0xFF64748B),
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color ?? const PdfColor.fromInt(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final receiptNum = _getReceiptNumber();
    final invNum = _getInvoiceNumber();
    final studentName = _getStudentName();
    final instName = _getInstitutionName();
    final instAddress = _getInstitutionAddress();
    final classInfo = _getClassInfo();
    final rollNum = _getRollNumber();
    final admNo = _getAdmissionNo();
    final paidDate = _getPaidDate();
    final payMethod = _getPaymentMethod();
    final paidAmount = _getPaidAmount();
    final totalAmount = _getTotalAmount();
    final dueAmount = _getDueAmount();
    final feeType =
        widget.invoice?.feeType ?? widget.payment?.feeType ?? 'Tuition Fee';
    final items = widget.invoice?.items ?? [];

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Invoice Top Header (Institution & Invoice Title)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            instName.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppColors.deepForest,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            instAddress,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Affiliation: Official Examination Board',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textMuted.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'INVOICE',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepForest,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 11,
                                color: Color(0xFF059669),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'PAID & SETTLED',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF059669),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(height: 1, thickness: 1, color: AppColors.border),
                const SizedBox(height: 14),

                // 2. Invoice Meta 2-Column Grid (Billed To vs Invoice Details)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: Student Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'BILLED TO',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              studentName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            _buildMetaField('Class / Section', classInfo),
                            _buildMetaField('Roll Number', rollNum),
                            _buildMetaField('Admission No', admNo),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Right: Invoice Metadata
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'INVOICE INFO',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _buildMetaField('Invoice No', invNum, isBold: true),
                            _buildMetaField(
                              'Receipt No',
                              receiptNum,
                              isBold: true,
                            ),
                            _buildMetaField('Issue Date', paidDate),
                            _buildMetaField('Payment Mode', payMethod),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 3. Invoice Itemized Table Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(6),
                    ),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          'S.N.',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'PARTICULARS / FEE HEAD',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                      Text(
                        'AMOUNT (NPR)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),

                // Invoice Table Rows
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(6),
                      bottomRight: Radius.circular(6),
                    ),
                  ),
                  child: Column(
                    children: items.isNotEmpty
                        ? items.asMap().entries.map((entry) {
                            final idx = entry.key + 1;
                            final it = entry.value;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: idx.isEven
                                    ? const Color(0xFFFAFAFA)
                                    : Colors.white,
                                border: entry.key < items.length - 1
                                    ? const Border(
                                        bottom: BorderSide(
                                          color: AppColors.border,
                                          width: 0.5,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 28,
                                    child: Text(
                                      '$idx',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      it.headName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(it.amount),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList()
                        : [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 28,
                                    child: Text(
                                      '1',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      feeType,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(totalAmount),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. Financial Totals Section
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: 240,
                    child: Column(
                      children: [
                        if (widget.invoice != null &&
                            widget.invoice!.subtotal > 0 &&
                            widget.invoice!.subtotal != totalAmount) ...[
                          _buildSummaryRow(
                            'Subtotal',
                            _formatCurrency(widget.invoice!.subtotal),
                          ),
                          const SizedBox(height: 3),
                        ],
                        if (widget.invoice != null &&
                            (widget.invoice!.scholarshipAmount > 0 ||
                                widget.invoice!.concessionAmount > 0)) ...[
                          _buildSummaryRow(
                            'Discounts / Concessions',
                            '- ${_formatCurrency(widget.invoice!.scholarshipAmount + widget.invoice!.concessionAmount)}',
                            color: const Color(0xFF059669),
                          ),
                          const SizedBox(height: 3),
                        ],
                        _buildSummaryRow(
                          'Total Invoiced',
                          _formatCurrency(totalAmount),
                          isBold: true,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                        ),
                        _buildSummaryRow(
                          'Amount Paid',
                          _formatCurrency(paidAmount),
                          isBold: true,
                          color: AppColors.deepForest,
                          fontSize: 13,
                        ),
                        const SizedBox(height: 3),
                        _buildSummaryRow(
                          'Balance Due',
                          dueAmount <= 0
                              ? 'Rs. 0.00 (Cleared)'
                              : _formatCurrency(dueAmount),
                          color: dueAmount <= 0
                              ? const Color(0xFF059669)
                              : const Color(0xFFDC2626),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // 5. Official Stamp & Computer-Generated Disclaimer
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 14,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Authenticated computer-generated invoice receipt. Valid without signature.',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.deepForest,
                            width: 0.8,
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Text(
                          'VERIFIED',
                          style: TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 7.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 6. Action Buttons: Copy, Close, Download PDF
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Copy Invoice Text',
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      onPressed: _copyReceiptToClipboard,
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepForest,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        icon: _isDownloading
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.download_rounded, size: 17),
                        label: Text(
                          _isDownloading
                              ? 'Downloading...'
                              : 'Download Invoice',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                        onPressed: _isDownloading ? null : _downloadInvoicePdf,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetaField(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
    double fontSize = 11,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
            color: color ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
