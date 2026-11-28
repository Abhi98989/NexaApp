import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/library_book_model.dart';
import '../../model/library_member_model.dart';
import '../../provider/library_provider.dart';
import 'barcode_scanner_modal.dart';

class IssueBookSheet extends StatefulWidget {
  final LibraryBookModel? preselectedBook;
  final LibraryMemberModel? preselectedMember;

  const IssueBookSheet({
    super.key,
    this.preselectedBook,
    this.preselectedMember,
  });

  static Future<void> show(
    BuildContext context, {
    LibraryBookModel? book,
    LibraryMemberModel? member,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          IssueBookSheet(preselectedBook: book, preselectedMember: member),
    );
  }

  @override
  State<IssueBookSheet> createState() => _IssueBookSheetState();
}

class _IssueBookSheetState extends State<IssueBookSheet> {
  final List<LibraryBookModel> _selectedBooks = [];
  LibraryMemberModel? _selectedMember;

  DateTime _dueDate = DateTime.now().add(const Duration(days: 14));
  final TextEditingController _remarksCtrl = TextEditingController();
  final TextEditingController _bookSearchCtrl = TextEditingController();
  final TextEditingController _memberSearchCtrl = TextEditingController();

  int get _loanDays {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(_dueDate.year, _dueDate.month, _dueDate.day);
    final diff = end.difference(start).inDays;
    return diff > 0 ? diff : 0;
  }

  @override
  void initState() {
    super.initState();
    if (widget.preselectedBook != null) {
      _selectedBooks.add(widget.preselectedBook!);
    }
    _selectedMember = widget.preselectedMember;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LibraryProvider>();
      if (provider.catalog.isEmpty) {
        provider.fetchCatalog();
      }
      provider.searchMembers('');
      provider.fetchSettings().then((_) {
        if (mounted) {
          final settings = provider.settings;
          final isStaff = _selectedMember?.isStaff ?? false;
          final days = isStaff
              ? settings.staffLoanPeriodDays
              : settings.studentLoanPeriodDays;
          setState(() {
            _dueDate = DateTime.now().add(Duration(days: days > 0 ? days : 14));
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _remarksCtrl.dispose();
    _bookSearchCtrl.dispose();
    _memberSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate.isBefore(now) ? now : _dueDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepForest,
              onPrimary: AppColors.white,
              surface: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _setLoanDays(int days) {
    setState(() {
      _dueDate = DateTime.now().add(Duration(days: days));
    });
  }

  Future<void> _scanBarcodeToAddBook() async {
    final code = await BarcodeScannerModal.scan(
      context,
      title: 'Scan Book Barcode / ISBN',
      subtitle: 'Align the book barcode to add it to checkout basket',
    );

    if (code == null || code.isEmpty) return;
    if (!mounted) return;

    final provider = context.read<LibraryProvider>();
    final trimmed = code.trim().toLowerCase();
    final cleanMaster = trimmed.replaceAll(
      RegExp(r'-c\d+$', caseSensitive: false),
      '',
    );

    // Match in catalog
    final match = provider.catalog.firstWhere(
      (b) =>
          b.barcode?.toLowerCase() == trimmed ||
          b.barcode?.toLowerCase() == cleanMaster ||
          b.isbn?.toLowerCase() == trimmed ||
          b.isbn?.toLowerCase() == cleanMaster ||
          b.accessionNumber?.toLowerCase() == trimmed ||
          b.accessionNumber?.toLowerCase() == cleanMaster ||
          b.id.toLowerCase() == trimmed,
      orElse: () => const LibraryBookModel(
        id: '',
        title: '',
        totalCopies: 0,
        availableCopies: 0,
      ),
    );

    if (match.id.isEmpty) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'No book found matching barcode: "$code"',
        );
      }
      return;
    }

    _addBookToSelection(match);
  }

  void _addBookToSelection(LibraryBookModel book) {
    if (_selectedBooks.any((b) => b.id == book.id)) {
      AppSnackbar.showWarning(
        context,
        '"${book.title}" is already in your basket.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (book.availableCopies <= 0) {
      AppSnackbar.showError(
        context,
        'All copies of "${book.title}" are currently issued.',
      );
      return;
    }

    final provider = context.read<LibraryProvider>();
    final settings = provider.settings;
    final maxAllowed = _selectedMember == null
        ? 5
        : (_selectedMember!.isStaff
              ? settings.staffMaxBooks
              : settings.studentMaxBooks);

    if (_selectedBooks.length + 1 > maxAllowed) {
      AppSnackbar.showError(
        context,
        'Cannot add more books: Limit is $maxAllowed books for ${_selectedMember?.fullName ?? 'borrower'}.',
      );
      return;
    }

    setState(() {
      _selectedBooks.add(book);
      _bookSearchCtrl.clear();
    });

    AppSnackbar.showSuccess(
      context,
      'Added "${book.title}" to issue list (${_selectedBooks.length} selected).',
      duration: const Duration(seconds: 2),
    );
  }

  void _removeBookFromSelection(LibraryBookModel book) {
    setState(() {
      _selectedBooks.removeWhere((b) => b.id == book.id);
    });
  }

  void _onMemberSelected(LibraryMemberModel member) {
    setState(() {
      _selectedMember = member;
      _memberSearchCtrl.clear();
    });

    final provider = context.read<LibraryProvider>();
    final days = member.isStaff
        ? provider.settings.staffLoanPeriodDays
        : provider.settings.studentLoanPeriodDays;
    setState(() {
      _dueDate = DateTime.now().add(Duration(days: days > 0 ? days : 14));
    });
  }

  Future<void> _submitIssue() async {
    if (_selectedBooks.isEmpty) {
      AppSnackbar.showWarning(
        context,
        'Please select or scan at least one book to issue.',
      );
      return;
    }

    if (_selectedMember == null) {
      AppSnackbar.showWarning(
        context,
        'Please select a borrower member to continue.',
      );
      return;
    }

    final provider = context.read<LibraryProvider>();
    final formattedDueDate = DateFormat('yyyy-MM-dd').format(_dueDate);

    final success = await provider.issueBook(
      bookIds: _selectedBooks.map((b) => b.id).toList(),
      membershipId: _selectedMember!.membershipId.isNotEmpty
          ? _selectedMember!.membershipId
          : _selectedMember!.userId,
      customDueDate: formattedDueDate,
      remarks: _remarksCtrl.text.trim().isNotEmpty
          ? _remarksCtrl.text.trim()
          : null,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(
          context,
          _selectedBooks.length == 1
              ? 'Issued "${_selectedBooks.first.title}" to ${_selectedMember!.fullName}!'
              : 'Successfully issued ${_selectedBooks.length} books to ${_selectedMember!.fullName}!',
        );
      } else {
        AppSnackbar.showError(
          context,
          provider.errorMessage ?? 'Failed to issue books',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final isIssuing = provider.actionInProgress;

    final settings = provider.settings;
    final maxAllowed = _selectedMember == null
        ? 5
        : (_selectedMember!.isStaff
              ? settings.staffMaxBooks
              : settings.studentMaxBooks);

    final searchBookQuery = _bookSearchCtrl.text.trim().toLowerCase();
    final showBookList = searchBookQuery.isNotEmpty || _selectedBooks.isEmpty;

    final filteredBooks = provider.catalog.where((b) {
      if (searchBookQuery.isEmpty) return true;
      return b.title.toLowerCase().contains(searchBookQuery) ||
          (b.author?.toLowerCase().contains(searchBookQuery) ?? false) ||
          (b.barcode?.toLowerCase().contains(searchBookQuery) ?? false) ||
          (b.isbn?.toLowerCase().contains(searchBookQuery) ?? false) ||
          (b.accessionNumber?.toLowerCase().contains(searchBookQuery) ?? false);
    }).toList();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle pill
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Issue Books',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepForest,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Circulation Desk Checkout',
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
          ),

          const Divider(height: 1, color: AppColors.border),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                // -------------------------------------------------------------
                // SECTION 1: BOOKS TO ISSUE
                // -------------------------------------------------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          '1. BOOKS TO ISSUE',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AppColors.deepForest,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedBooks.isNotEmpty
                                ? AppColors.deepForest
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${_selectedBooks.length}/$maxAllowed',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _selectedBooks.isNotEmpty
                                  ? AppColors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.deepForest),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 14),
                      label: const Text(
                        'Scan Barcode',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _scanBarcodeToAddBook,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Selected Books Cards
                if (_selectedBooks.isNotEmpty) ...[
                  ..._selectedBooks.map((book) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.deepForest.withValues(alpha: 0.3),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.deepForest.withValues(
                                alpha: 0.08,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              size: 18,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepForest,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${book.author ?? 'Unknown'} · Avail: ${book.availableCopies} · ${book.barcode ?? book.accessionNumber ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            tooltip: 'Remove from basket',
                            onPressed: () => _removeBookFromSelection(book),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                ],

                // Search book input
                TextField(
                  controller: _bookSearchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: _selectedBooks.isEmpty
                        ? 'Search title, author, barcode or accession...'
                        : 'Search more books to add to basket...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.deepForest,
                    ),
                    suffixIcon: _bookSearchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16),
                            onPressed: () {
                              _bookSearchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),

                // Catalog Search Suggestions (only when searching or when basket is empty)
                if (showBookList) ...[
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 140),
                    child: Material(
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: filteredBooks.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'No matching books found',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filteredBooks.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, idx) {
                                final book = filteredBooks[idx];
                                final isSelected = _selectedBooks.any(
                                  (b) => b.id == book.id,
                                );
                                final canAdd = book.availableCopies > 0;

                                return ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                  title: Text(
                                    book.title,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.textMuted
                                          : AppColors.deepForest,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${book.author ?? 'Unknown'} · Avail: ${book.availableCopies}/${book.totalCopies} · ${book.barcode ?? book.accessionNumber ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: AppColors.deepForest,
                                        )
                                      : (canAdd
                                            ? const Icon(
                                                Icons
                                                    .add_circle_outline_rounded,
                                                size: 18,
                                                color: AppColors.deepForest,
                                              )
                                            : const Text(
                                                'Issued',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.redAccent,
                                                ),
                                              )),
                                  onTap: isSelected
                                      ? () => _removeBookFromSelection(book)
                                      : (canAdd
                                            ? () => _addBookToSelection(book)
                                            : null),
                                );
                              },
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // SECTION 2: BORROWER MEMBER
                // -------------------------------------------------------------
                const Text(
                  '2. BORROWER MEMBER',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 10),

                if (_selectedMember != null) ...[
                  // Connected Member Highlight Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.deepForest.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.deepForest,
                          child: Text(
                            _selectedMember!.fullName.isNotEmpty
                                ? _selectedMember!.fullName[0].toUpperCase()
                                : 'M',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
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
                                  Flexible(
                                    child: Text(
                                      _selectedMember!.fullName,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepForest,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.deepForest.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _selectedMember!.isStaff
                                          ? 'STAFF'
                                          : 'STUDENT',
                                      style: const TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _selectedMember!.subtitle,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Active loans: ${_selectedMember!.activeLoansCount} (Max $maxAllowed)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      _selectedMember!.activeLoansCount >=
                                          maxAllowed
                                      ? Colors.redAccent
                                      : AppColors.deepForest,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _selectedMember = null),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.deepForest,
                            side: const BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Change',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Member Search Input
                  TextField(
                    controller: _memberSearchCtrl,
                    onChanged: (v) => provider.searchMembers(v),
                    style: const TextStyle(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText:
                          'Search student or teacher by name, roll, ID...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.person_search_rounded,
                        size: 18,
                        color: AppColors.deepForest,
                      ),
                      suffixIcon: _memberSearchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                _memberSearchCtrl.clear();
                                provider.searchMembers('');
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Member Results List
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 140),
                    child: Material(
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: provider.loadingMembers
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            )
                          : provider.members.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'No members found',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: provider.members.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, idx) {
                                final member = provider.members[idx];
                                return ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                  leading: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.deepForest
                                        .withValues(alpha: 0.1),
                                    child: Icon(
                                      member.isStaff
                                          ? Icons.badge_outlined
                                          : Icons.person_outline,
                                      size: 15,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  title: Text(
                                    member.fullName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepForest,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    member.subtitle,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 18,
                                    color: AppColors.deepForest,
                                  ),
                                  onTap: () => _onMemberSelected(member),
                                );
                              },
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // SECTION 3: LOAN PERIOD & DUE DATE
                // -------------------------------------------------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '3. LOAN PERIOD & DUE DATE',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      '$_loanDays days loan',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Duration Preset Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        [7, 14, 21, 30].map((days) {
                          final isSelected = _loanDays == days;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                '$days Days',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.deepForest,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.deepForest,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.deepForest
                                      : AppColors.border,
                                ),
                              ),
                              onSelected: (_) => _setLoanDays(days),
                            ),
                          );
                        }).toList()..add(
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: const Icon(
                                Icons.edit_calendar_rounded,
                                size: 14,
                                color: AppColors.deepForest,
                              ),
                              label: const Text(
                                'Custom Date',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              onPressed: _pickDueDate,
                            ),
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: 10),

                // Due Date Display Banner
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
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
                        Row(
                          children: [
                            const Icon(
                              Icons.event_rounded,
                              size: 18,
                              color: AppColors.deepForest,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat(
                                    'EEEE, MMMM dd, yyyy',
                                  ).format(_dueDate),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                Text(
                                  'Return due in $_loanDays day(s)',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Remarks / Notes Field
                TextField(
                  controller: _remarksCtrl,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: InputDecoration(
                    labelText: 'Notes / Remarks (Optional)',
                    labelStyle: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                    hintText: 'e.g. Science project research / classroom issue',
                    hintStyle: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // -------------------------------------------------------------------
          // FIXED BOTTOM ACTION BAR
          // -------------------------------------------------------------------
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedBooks.isNotEmpty && _selectedMember != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedBooks.length} ${_selectedBooks.length == 1 ? 'Book' : 'Books'} · $_loanDays-day loan',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                      ),
                      Text(
                        'To: ${_selectedMember!.fullName}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isIssuing ? null : _submitIssue,
                    icon: isIssuing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                    label: Text(
                      isIssuing
                          ? 'Issuing Book(s)...'
                          : (_selectedBooks.isEmpty
                                ? 'Select Books to Issue'
                                : (_selectedMember == null
                                      ? 'Select Borrower to Continue'
                                      : (_selectedBooks.length == 1
                                            ? 'Issue 1 Book'
                                            : 'Issue ${_selectedBooks.length} Books'))),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.deepForest.withValues(
                        alpha: 0.35,
                      ),
                      disabledForegroundColor: AppColors.white.withValues(
                        alpha: 0.7,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
