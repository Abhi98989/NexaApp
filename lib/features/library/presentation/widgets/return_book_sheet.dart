import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/library_transaction_model.dart';
import '../../provider/library_provider.dart';

class ReturnBookSheet extends StatefulWidget {
  final LibraryTransactionModel transaction;

  const ReturnBookSheet({super.key, required this.transaction});

  static Future<void> show(
    BuildContext context, {
    required LibraryTransactionModel transaction,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReturnBookSheet(transaction: transaction),
    );
  }

  @override
  State<ReturnBookSheet> createState() => _ReturnBookSheetState();
}

class _ReturnBookSheetState extends State<ReturnBookSheet> {
  String _condition = 'GOOD'; // GOOD, DAMAGED, LOST
  bool _waiveFine = false;
  final TextEditingController _waiveReasonCtrl = TextEditingController();

  @override
  void dispose() {
    _waiveReasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReturn() async {
    final provider = context.read<LibraryProvider>();
    final tx = widget.transaction;

    if (_waiveFine && _waiveReasonCtrl.text.trim().isEmpty) {
      AppSnackbar.showError(
        context,
        'Please enter a reason for waiving the fine.',
      );
      return;
    }

    final success = await provider.returnBook(
      transactionId: tx.id,
      returnCondition: _condition,
      collectFineNow: !_waiveFine,
      waiveFine: _waiveFine,
      waiveReason: _waiveFine ? _waiveReasonCtrl.text.trim() : null,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(
          context,
          'Book "${tx.bookTitle}" returned successfully!',
        );
      } else {
        AppSnackbar.showError(
          context,
          provider.errorMessage ?? 'Failed to return book',
        );
      }
    }
  }

  Future<void> _renewLoan() async {
    final provider = context.read<LibraryProvider>();
    final tx = widget.transaction;

    final success = await provider.renewBook(tx.id);
    if (mounted) {
      if (success) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(context, 'Loan for "${tx.bookTitle}" renewed!');
      } else {
        AppSnackbar.showError(
          context,
          provider.errorMessage ?? 'Failed to renew book',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = widget.transaction;
    final provider = context.watch<LibraryProvider>();
    final isLoading = provider.actionInProgress;

    final fine = tx.computedFine > 0 ? tx.computedFine : tx.fineAmount;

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
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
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

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.deepForest.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_return_rounded,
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
                      'Process Book Return',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      'Verify book condition and settle overdue fines',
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

          // Body Scroll
          Expanded(
            child: ListView(
              children: [
                // Book & Borrower Information Card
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.deepForest.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.deepForest,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx.bookTitle,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                Text(
                                  'Borrower: ${tx.borrowerName ?? 'Unknown'} (${tx.borrowerRoleName ?? (tx.isStaff ? 'Staff' : 'Student')})',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      'Due: ${tx.dueDate}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: tx.isOverdue
                                            ? Colors.red.shade700
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                    if (tx.isOverdue) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withValues(
                                            alpha: 0.15,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          '${tx.daysOverdue} days overdue',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Fine Box if Overdue
                if (fine > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 20,
                              color: Colors.amber.shade900,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Overdue Fine: Rs ${fine.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade900,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Rate: Rs ${tx.fineRatePerDay}/day',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.amber.shade800,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.payment_rounded, size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'Collect Now',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                selected: !_waiveFine,
                                selectedColor: AppColors.deepForest,
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: !_waiveFine
                                        ? AppColors.deepForest
                                        : AppColors.border,
                                  ),
                                ),
                                labelStyle: TextStyle(
                                  color: !_waiveFine
                                      ? AppColors.white
                                      : AppColors.deepForest,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    setState(() => _waiveFine = false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.money_off_rounded, size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'Waive Fine',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                selected: _waiveFine,
                                selectedColor: Colors.amber.shade700,
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: _waiveFine
                                        ? Colors.amber.shade700
                                        : AppColors.border,
                                  ),
                                ),
                                labelStyle: TextStyle(
                                  color: _waiveFine
                                      ? AppColors.white
                                      : Colors.amber.shade900,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (_) =>
                                    setState(() => _waiveFine = true),
                              ),
                            ),
                          ],
                        ),
                        if (_waiveFine) ...[
                          const SizedBox(height: 6),
                          TextField(
                            controller: _waiveReasonCtrl,
                            style: const TextStyle(fontSize: 12),
                            decoration: InputDecoration(
                              hintText: 'Reason for waiving fine (required)',
                              filled: true,
                              fillColor: AppColors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Return Condition Selector
                const Text(
                  'Book Return Condition',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildConditionChip(
                      label: 'Good Condition',
                      value: 'GOOD',
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _buildConditionChip(
                      label: 'Damaged',
                      value: 'DAMAGED',
                      icon: Icons.error_outline_rounded,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    _buildConditionChip(
                      label: 'Lost Book',
                      value: 'LOST',
                      icon: Icons.block_rounded,
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Buttons
          Row(
            children: [
              // Renew Button
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  onPressed: isLoading ? null : _renewLoan,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepForest,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.autorenew_rounded, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Renew',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Confirm Return Button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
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
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Confirm Return',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConditionChip({
    required String label,
    required String value,
    required IconData icon,
    required MaterialColor color,
  }) {
    final isSelected = _condition == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _condition = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color.shade700 : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? color.shade800 : AppColors.textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? color.shade900 : AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
