import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';

class FineReceiptDialog extends StatelessWidget {
  final Map<String, dynamic> receipt;

  const FineReceiptDialog({super.key, required this.receipt});

  static void show(BuildContext context, Map<String, dynamic> receipt) {
    showDialog(
      context: context,
      builder: (_) => FineReceiptDialog(receipt: receipt),
    );
  }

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
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year} $hour:$min $ampm';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final receiptNum = receipt['receipt_number']?.toString() ?? 'REC-LIB';
    final institution =
        receipt['institution_name']?.toString() ?? 'NexaEdu Library';
    final borrower = receipt['borrower_name']?.toString() ?? 'Member';
    final borrowerType = receipt['borrower_type']?.toString() ?? 'Student';
    final className = receipt['class_name']?.toString();
    final sectionName = receipt['section_name']?.toString();
    final rollNum = receipt['roll_number']?.toString();
    final admNum = receipt['admission_number']?.toString();
    final empCode = receipt['employee_code']?.toString();
    final bookTitle = receipt['book_title']?.toString() ?? 'Library Book';
    final bookAuthor = receipt['book_author']?.toString();
    final copyBarcode = receipt['copy_barcode']?.toString();
    final amountPaid =
        double.tryParse(receipt['amount_paid']?.toString() ?? '0') ?? 0.0;
    final paymentMethod = receipt['payment_method']?.toString() ?? 'CASH';
    final collectedBy = receipt['collected_by']?.toString() ?? 'Librarian';
    final dateStr = _formatDate(receipt['date']?.toString());

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepForest.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      receiptNum,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'PAID & SETTLED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Center(
                child: Column(
                  children: [
                    Text(
                      institution,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Official Library Fine Receipt',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24, thickness: 1),

              // Borrower Details
              _buildRow('Member Name', borrower),
              _buildRow('Account Type', borrowerType),
              if (className != null && className.isNotEmpty)
                _buildRow(
                  'Class / Section',
                  '$className${sectionName != null ? ' - $sectionName' : ''}',
                ),
              if (rollNum != null && rollNum.isNotEmpty)
                _buildRow('Roll Number', rollNum),
              if (admNum != null && admNum.isNotEmpty)
                _buildRow('Admission No.', admNum),
              if (empCode != null && empCode.isNotEmpty)
                _buildRow('Employee Code', empCode),

              const Divider(height: 16, thickness: 0.8),

              // Book Details
              _buildRow('Book Title', bookTitle),
              if (bookAuthor != null && bookAuthor.isNotEmpty)
                _buildRow('Author', bookAuthor),
              if (copyBarcode != null && copyBarcode.isNotEmpty)
                _buildRow('Barcode / Copy', copyBarcode),

              const Divider(height: 16, thickness: 0.8),

              // Payment Details
              _buildRow('Payment Mode', paymentMethod),
              _buildRow('Collected By', collectedBy),
              _buildRow('Transaction Time', dateStr),

              const SizedBox(height: 12),

              // Total Paid Card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Fine Paid',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      'Rs. ${amountPaid.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForest,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.print_rounded, size: 16),
                      label: const Text('Print Receipt'),
                      onPressed: () {
                        AppSnackbar.showInfo(
                          context,
                          'Receipt $receiptNum sent to printer.',
                        );
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.deepForest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
