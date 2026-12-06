import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/library_book_copy_model.dart';
import '../../model/library_book_model.dart';
import '../../provider/library_provider.dart';

class BookDetailsSheet extends StatefulWidget {
  final LibraryBookModel book;

  const BookDetailsSheet({super.key, required this.book});

  static void show(BuildContext context, LibraryBookModel book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BookDetailsSheet(book: book),
    );
  }

  @override
  State<BookDetailsSheet> createState() => _BookDetailsSheetState();
}

class _BookDetailsSheetState extends State<BookDetailsSheet> {
  int _activeTab = 0; // 0: Overview, 1: Physical Copies

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().fetchBookCopies(widget.book.id);
    });
  }

  void _showAddCopiesDialog() {
    final countCtrl = TextEditingController(text: '1');
    final rackCtrl = TextEditingController(text: widget.book.rackNumber ?? '');
    final shelfCtrl = TextEditingController(
      text: widget.book.shelfLocation ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Add Copies to "${widget.book.title}"',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.deepForest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Number of Copies to Add',
                hintText: '1',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rackCtrl,
              decoration: const InputDecoration(
                labelText: 'Rack Number',
                hintText: 'e.g. SC-01',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: shelfCtrl,
              decoration: const InputDecoration(
                labelText: 'Shelf Location',
                hintText: 'e.g. Shelf B-2',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final count = int.tryParse(countCtrl.text.trim()) ?? 1;
              final libProvider = context.read<LibraryProvider>();
              Navigator.pop(ctx);

              final success = await libProvider.addBookCopies(
                widget.book.id,
                count: count,
                rackNumber: rackCtrl.text.trim().isNotEmpty
                    ? rackCtrl.text.trim()
                    : null,
                shelfLocation: shelfCtrl.text.trim().isNotEmpty
                    ? shelfCtrl.text.trim()
                    : null,
              );

              if (success && mounted) {
                AppSnackbar.showSuccess(
                  context,
                  'Added $count physical copy/copies!',
                );
              }
            },
            child: const Text('Add Copies'),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { countCtrl.dispose(); rackCtrl.dispose(); shelfCtrl.dispose(); }));
  }

  void _showReservationDialog() {
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Reserve "${widget.book.title}"',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.deepForest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All copies of this book are currently checked out. Placing a reservation will add you to the priority hold queue. You will be notified the moment a copy is returned to the library.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'e.g. Needed for physics project',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final libProvider = context.read<LibraryProvider>();
              Navigator.pop(ctx);

              final success = await libProvider.reserveBook(
                widget.book.id,
                notes: notesCtrl.text.trim().isNotEmpty
                    ? notesCtrl.text.trim()
                    : null,
              );

              if (mounted) {
                if (success) {
                  AppSnackbar.showSuccess(
                    context,
                    libProvider.successMessage ?? 'Reservation hold placed!',
                  );
                } else if (libProvider.errorMessage != null) {
                  AppSnackbar.showError(context, libProvider.errorMessage!);
                }
              }
            },
            child: const Text('Confirm Reservation'),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { notesCtrl.dispose(); }));
  }

  void _showEditCopyDialog(LibraryBookCopyModel copy) {
    String selectedCondition = copy.condition;
    String selectedStatus = copy.status;
    final rackCtrl = TextEditingController(text: copy.rackNumber ?? '');
    final shelfCtrl = TextEditingController(text: copy.shelfLocation ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            'Physical Copy #${copy.copyNumber} Details',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.deepForest,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barcode: ${copy.barcode}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Accession: ${copy.accessionNumber}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (copy.isIssued) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Issued To: ${copy.borrowerName ?? 'Member'} (${copy.borrowerSubtitle})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        if (copy.dueDate != null)
                          Text(
                            'Due: ${copy.dueDate}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Physical Condition',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children:
                      [
                        'GOOD',
                        'MINOR_DAMAGE',
                        'DAMAGED',
                        'LOST',
                        'UNDER_REPAIR',
                      ].map((cond) {
                        final isSel = selectedCondition == cond;
                        return ChoiceChip(
                          label: Text(
                            cond.replaceAll('_', ' '),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isSel
                                  ? Colors.white
                                  : AppColors.deepForest,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          selected: isSel,
                          selectedColor: cond == 'DAMAGED' || cond == 'LOST'
                              ? Colors.redAccent
                              : AppColors.deepForest,
                          onSelected: (val) {
                            if (val) {
                              setDialogState(() {
                                selectedCondition = cond;
                                if (cond == 'LOST') selectedStatus = 'LOST';
                                if (cond == 'DAMAGED') {
                                  selectedStatus = 'DAMAGED';
                                }
                                if (cond == 'UNDER_REPAIR') {
                                  selectedStatus = 'UNDER_REPAIR';
                                }
                                if (cond == 'GOOD' && !copy.isIssued) {
                                  selectedStatus = 'AVAILABLE';
                                }
                              });
                            }
                          },
                        );
                      }).toList(),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: rackCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Rack Number',
                    hintText: 'e.g. SC-01',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: shelfCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Shelf Location',
                    hintText: 'e.g. Shelf B-2',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (!copy.isIssued)
              TextButton(
                onPressed: () async {
                  final libProvider = context.read<LibraryProvider>();
                  Navigator.pop(ctx);
                  final success = await libProvider.deleteCopy(
                    copy.id,
                    widget.book.id,
                  );
                  if (success && mounted) {
                    AppSnackbar.showWarning(
                      context,
                      'Physical copy withdrawn from catalog',
                    );
                  }
                },
                child: const Text(
                  'Withdraw Copy',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final libProvider = context.read<LibraryProvider>();
                Navigator.pop(ctx);
                final success = await libProvider.updateCopyCondition(
                  copy.id,
                  widget.book.id,
                  condition: selectedCondition,
                  status: selectedStatus,
                  rackNumber: rackCtrl.text.trim().isNotEmpty
                      ? rackCtrl.text.trim()
                      : null,
                  shelfLocation: shelfCtrl.text.trim().isNotEmpty
                      ? shelfCtrl.text.trim()
                      : null,
                );
                if (success && mounted) {
                  AppSnackbar.showSuccess(
                    context,
                    'Copy #${copy.copyNumber} updated!',
                  );
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { rackCtrl.dispose(); shelfCtrl.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLibrarianOrAdmin =
        auth.userRole == UserRole.librarian ||
        auth.userRole == UserRole.schoolAdmin ||
        auth.userRole == UserRole.superAdmin;
    final copies = context.watch<LibraryProvider>().selectedBookCopies;
    final loadingCopies = context.watch<LibraryProvider>().loadingCopies;
    final availableCount = copies.where((c) => c.isAvailable).length;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Category Pill & Stock Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tealDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.book.category ?? 'General',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.tealDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: (availableCount > 0 || widget.book.isInStock)
                      ? AppColors.successGreen.withValues(alpha: 0.1)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  copies.isNotEmpty
                      ? '$availableCount of ${copies.length} Copies Available'
                      : (widget.book.isInStock
                            ? '${widget.book.availableCopies} of ${widget.book.totalCopies} Available'
                            : 'Out of Stock'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: (availableCount > 0 || widget.book.isInStock)
                        ? AppColors.deepForest
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Title & Author
          Text(
            widget.book.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.deepForest,
              letterSpacing: -0.3,
            ),
          ),
          if (widget.book.author != null && widget.book.author!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'by ${widget.book.author}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Tab Switcher Pill (Overview vs Physical Copies) - Only for Librarian/Admin
          if (isLibrarianOrAdmin) ...[
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _activeTab == 0
                              ? AppColors.deepForest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Book Overview',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: _activeTab == 0
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _activeTab == 1
                              ? AppColors.deepForest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Physical Copies (${copies.length})',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: _activeTab == 1
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Tab Content
          Expanded(
            child: (!isLibrarianOrAdmin || _activeTab == 0)
                ? _buildOverviewTab()
                : _buildCopiesTab(copies, loadingCopies),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return ListView(
      children: [
        if (widget.book.description != null &&
            widget.book.description!.isNotEmpty) ...[
          Text(
            widget.book.description!,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              if (widget.book.publisher != null)
                _buildInfoRow('Publisher', widget.book.publisher!),
              if (widget.book.edition != null)
                _buildInfoRow('Edition', widget.book.edition!),
              if (widget.book.language != null)
                _buildInfoRow('Language', widget.book.language!),
              if (widget.book.isbn != null)
                _buildInfoRow('ISBN', widget.book.isbn!),
              if (widget.book.barcode != null)
                _buildInfoRow('Master Barcode', widget.book.barcode!),
              if (widget.book.accessionNumber != null)
                _buildInfoRow('Accession No.', widget.book.accessionNumber!),
              if (widget.book.rackNumber != null)
                _buildInfoRow('Rack Number', widget.book.rackNumber!),
              if (widget.book.shelfLocation != null)
                _buildInfoRow('Shelf Location', widget.book.shelfLocation!),
              _buildInfoRow(
                'Price',
                'Rs. ${widget.book.price.toStringAsFixed(0)}',
              ),
              _buildInfoRow(
                'Total Physical Copies',
                '${widget.book.totalCopies} copies',
              ),
              _buildInfoRow(
                'Available on Shelf',
                '${widget.book.availableCopies} copies',
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!widget.book.isInStock || widget.book.availableCopies <= 0)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.bookmark_add_rounded, size: 18),
            label: const Text(
              'Reserve this Book (Join Hold Queue)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            onPressed: _showReservationDialog,
          ),
      ],
    );
  }

  Widget _buildCopiesTab(
    List<LibraryBookCopyModel> copies,
    bool loadingCopies,
  ) {
    if (loadingCopies) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.deepForest,
        ),
      );
    }

    return Column(
      children: [
        // Action Bar for Copies
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Individual Physical Copies',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.deepForest,
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add_rounded, size: 14),
              label: const Text(
                'Add Copy',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              onPressed: _showAddCopiesDialog,
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (copies.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'No physical copies registered yet.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: copies.length,
              itemBuilder: (ctx, idx) {
                final copy = copies[idx];
                Color statusColor = AppColors.deepForest;
                if (copy.isIssued) statusColor = Colors.orange.shade800;
                if (copy.isDamaged || copy.isLost) {
                  statusColor = Colors.redAccent;
                }

                return GestureDetector(
                  onTap: () => _showEditCopyDialog(copy),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 38,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '#${copy.copyNumber}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    copy.barcode,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      copy.status,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              if (copy.isIssued)
                                Text(
                                  'Issued to: ${copy.borrowerName ?? 'Member'} (${copy.borrowerSubtitle}) · Due: ${copy.dueDate ?? 'N/A'}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange.shade800,
                                  ),
                                )
                              else
                                Text(
                                  '${copy.accessionNumber} · ${copy.rackNumber ?? widget.book.rackNumber ?? 'General Rack'} · Condition: ${copy.condition}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.edit_note_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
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
