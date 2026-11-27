import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/library_transaction_model.dart';
import '../../provider/library_provider.dart';
import 'fine_receipt_dialog.dart';

class FineActionSheet extends StatefulWidget {
  final LibraryTransactionModel transaction;

  const FineActionSheet({super.key, required this.transaction});

  static Future<void> show(
    BuildContext context, {
    required LibraryTransactionModel transaction,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FineActionSheet(transaction: transaction),
    );
  }

  @override
  State<FineActionSheet> createState() => _FineActionSheetState();
}

class _FineActionSheetState extends State<FineActionSheet> {
  bool _isWaiving = false;
  String _paymentMethod = 'CASH';
  late TextEditingController _amountCtrl;
  final TextEditingController _remarksCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    final amount = tx.fineAmount > 0 ? tx.fineAmount : tx.computedFine;
    _amountCtrl = TextEditingController(text: amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = context.read<LibraryProvider>();
    final tx = widget.transaction;

    if (_isWaiving) {
      if (_remarksCtrl.text.trim().isEmpty) {
        AppSnackbar.showError(
          context,
          'Please enter a reason for waiving the fine.',
        );
        return;
      }
      final success = await provider.waiveFine(
        tx.id,
        reason: _remarksCtrl.text.trim(),
      );
      if (mounted) {
        if (success) {
          Navigator.pop(context);
          AppSnackbar.showSuccess(context, 'Fine waived successfully!');
        } else {
          AppSnackbar.showError(
            context,
            provider.errorMessage ?? 'Operation failed',
          );
        }
      }
    } else {
      final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
      if (amount <= 0) {
        AppSnackbar.showError(context, 'Please enter a valid fine amount.');
        return;
      }

      final receipt = await provider.recordFinePayment(
        tx.id,
        amount: amount,
        paymentMethod: _paymentMethod,
        remarks: _remarksCtrl.text.trim().isNotEmpty
            ? _remarksCtrl.text.trim()
            : null,
      );

      if (mounted) {
        if (receipt != null) {
          Navigator.pop(context);
          FineReceiptDialog.show(context, receipt);
        } else {
          AppSnackbar.showError(
            context,
            provider.errorMessage ?? 'Payment failed',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = widget.transaction;
    final provider = context.watch<LibraryProvider>();
    final isLoading = provider.actionInProgress;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.deepForest.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.deepForest,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settle Outstanding Fine',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      'Collect payment or waive fine with authorization',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 20),

          // Borrower and Book Recap
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.bookTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Member: ${tx.borrowerName ?? 'Unknown'} (${tx.borrowerRoleName ?? (tx.isStaff ? 'Staff' : 'Student')})',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Mode Switcher
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment_rounded, size: 15),
                      SizedBox(width: 6),
                      Text('Collect Payment', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  selected: !_isWaiving,
                  selectedColor: AppColors.deepForest,
                  labelStyle: TextStyle(
                    color: !_isWaiving ? AppColors.white : AppColors.deepForest,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) => setState(() => _isWaiving = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.money_off_rounded, size: 15),
                      SizedBox(width: 6),
                      Text('Waive Fine', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  selected: _isWaiving,
                  selectedColor: Colors.amber.shade700,
                  labelStyle: TextStyle(
                    color: _isWaiving ? AppColors.white : Colors.amber.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) => setState(() => _isWaiving = true),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (!_isWaiving) ...[
            // Payment Mode Selector
            const Text(
              'Payment Mode',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: ['CASH', 'ONLINE', 'QR', 'CARD'].map((m) {
                final isSel = _paymentMethod == m;
                return ChoiceChip(
                  label: Text(m),
                  selected: isSel,
                  selectedColor: AppColors.deepForest,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    color: isSel ? AppColors.white : AppColors.deepForest,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _paymentMethod = m);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: 'Amount to Collect (Rs)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _remarksCtrl,
              style: const TextStyle(fontSize: 12.5),
              decoration: InputDecoration(
                labelText: 'Payment Remarks (Optional)',
                hintText: 'e.g. Paid at reception',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ] else ...[
            TextField(
              controller: _remarksCtrl,
              maxLines: 2,
              style: const TextStyle(fontSize: 12.5),
              decoration: InputDecoration(
                labelText: 'Waiver Reason (Required)',
                hintText: 'e.g. Approved by Principal / Medical exemption',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isWaiving
                  ? Colors.amber.shade800
                  : AppColors.deepForest,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    _isWaiving
                        ? 'Confirm Fine Waiver'
                        : 'Collect Fine & Generate Receipt',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
