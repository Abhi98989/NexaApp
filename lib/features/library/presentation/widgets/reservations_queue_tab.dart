import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/library_reservation_model.dart';
import '../../provider/library_provider.dart';

class ReservationsQueueTab extends StatefulWidget {
  const ReservationsQueueTab({super.key});

  @override
  State<ReservationsQueueTab> createState() => _ReservationsQueueTabState();
}

class _ReservationsQueueTabState extends State<ReservationsQueueTab> {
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

  void _showCancelDialog(BuildContext context, LibraryReservationModel res) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Cancel Reservation Hold',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.deepForest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to cancel the hold for "${res.bookTitle}" by ${res.borrowerName ?? 'Member'}? If a physical copy is currently held, it will be offered to the next student in queue.',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Reason for Cancellation (Optional)',
                hintText: 'e.g. Member requested cancellation',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Hold'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final libProvider = context.read<LibraryProvider>();
              Navigator.pop(ctx);

              final success = await libProvider.cancelReservation(
                res.id,
                reason: reasonCtrl.text.trim().isNotEmpty
                    ? reasonCtrl.text.trim()
                    : null,
              );

              if (success && context.mounted) {
                AppSnackbar.showSuccess(
                  context,
                  libProvider.successMessage ?? 'Reservation cancelled.',
                );
              }
            },
            child: const Text('Cancel Hold'),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { reasonCtrl.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final reservations = provider.filteredReservations;
    final loading = provider.loadingReservations;

    return Column(
      children: [
        // Status Filter Bar
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('ALL', 'All Holds', provider),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'AVAILABLE_FOR_PICKUP',
                  'Ready for Pickup',
                  provider,
                ),
                const SizedBox(width: 8),
                _buildFilterChip('PENDING', 'Pending Queue', provider),
                const SizedBox(width: 8),
                _buildFilterChip('FULFILLED', 'Fulfilled', provider),
                const SizedBox(width: 8),
                _buildFilterChip('CANCELLED', 'Cancelled', provider),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.border),

        // List
        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : reservations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 48,
                        color: AppColors.textMuted.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No book reservations in this filter.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: () => provider.fetchReservations(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: reservations.length,
                    itemBuilder: (context, idx) {
                      final r = reservations[idx];
                      return _buildReservationCard(context, r, provider);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    String status,
    String label,
    LibraryProvider provider,
  ) {
    final isSelected = provider.reservationStatusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.deepForest,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.deepForest : AppColors.border,
        ),
      ),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        color: isSelected ? AppColors.white : AppColors.deepForest,
      ),
      onSelected: (_) => provider.setReservationStatusFilter(status),
    );
  }

  Widget _buildReservationCard(
    BuildContext context,
    LibraryReservationModel r,
    LibraryProvider provider,
  ) {
    Color statusBg = Colors.blue.withValues(alpha: 0.12);
    Color statusColor = Colors.blue.shade800;
    String statusText = r.status;

    if (r.isReadyForPickup) {
      statusBg = Colors.green.withValues(alpha: 0.15);
      statusColor = Colors.green.shade800;
      statusText = 'READY FOR PICKUP';
    } else if (r.isPending) {
      statusBg = Colors.amber.withValues(alpha: 0.15);
      statusColor = Colors.amber.shade900;
      statusText = 'QUEUE POSITION #${r.priorityOrder}';
    } else if (r.isCancelled) {
      statusBg = Colors.red.withValues(alpha: 0.12);
      statusColor = Colors.red.shade800;
      statusText = 'CANCELLED';
    } else if (r.isFulfilled) {
      statusBg = AppColors.deepForest.withValues(alpha: 0.12);
      statusColor = AppColors.deepForest;
      statusText = 'ISSUED / FULFILLED';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: r.isReadyForPickup ? Colors.green.shade300 : AppColors.border,
          width: r.isReadyForPickup ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.bookmark_added_rounded,
                    color: AppColors.deepForest,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.bookTitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepForest,
                        ),
                      ),
                      if (r.bookAuthor != null) ...[
                        Text(
                          'by ${r.bookAuthor}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        'Reserved by: ${r.borrowerName ?? 'Member'} · ${r.borrowerSubtitle}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            // Pickup Banner if Ready
            if (r.isReadyForPickup) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.alarm_on_rounded,
                      size: 16,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Copy held at circulation desk. Hold expires: ${_formatDate(r.holdExpiresAt)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 16),

            // Footer / Timestamps
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Placed: ${_formatDate(r.reservationDate)}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
                if (r.isReadyForPickup || r.isPending) ...[
                  Row(
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _showCancelDialog(context, r),
                        child: const Text(
                          'Cancel Hold',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 14,
                        ),
                        label: const Text(
                          'Issue Book',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () async {
                          final success = await provider.fulfillReservation(
                            r.id,
                          );
                          if (context.mounted && success) {
                            AppSnackbar.showSuccess(
                              context,
                              provider.successMessage ??
                                  'Book checked out to member!',
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
