import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/library_book_model.dart';
import '../../provider/library_provider.dart';
import '../../service/book_lookup_service.dart';
import 'barcode_scanner_modal.dart';

class BookFormSheet extends StatefulWidget {
  final LibraryBookModel? bookToEdit;

  const BookFormSheet({super.key, this.bookToEdit});

  static Future<void> show(BuildContext context, {LibraryBookModel? book}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookFormSheet(bookToEdit: book),
    );
  }

  @override
  State<BookFormSheet> createState() => _BookFormSheetState();
}

class _BookFormSheetState extends State<BookFormSheet> {
  final _formKey = GlobalKey<FormState>();

  int _modeIndex = 0; // 0: Single Book Form, 1: Batch Multi-Add

  // Single Book Controllers
  late TextEditingController _titleCtrl;
  late TextEditingController _authorCtrl;
  late TextEditingController _publisherCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _isbnCtrl;
  late TextEditingController _barcodeCtrl;
  late TextEditingController _accessionCtrl;
  late TextEditingController _rackCtrl;
  late TextEditingController _shelfCtrl;
  late TextEditingController _editionCtrl;
  late TextEditingController _languageCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _totalCopiesCtrl;
  late TextEditingController _descriptionCtrl;
  late TextEditingController _coverUrlCtrl;

  bool _isLookingUp = false;

  // Batch Multi-Add State
  final List<Map<String, dynamic>> _batchQueue = [];
  final TextEditingController _batchDefaultCategoryCtrl = TextEditingController(
    text: 'General',
  );
  final TextEditingController _batchDefaultRackCtrl = TextEditingController(
    text: 'Rack A-1',
  );
  bool _isBatchScanning = false;

  @override
  void initState() {
    super.initState();
    final b = widget.bookToEdit;
    _titleCtrl = TextEditingController(text: b?.title ?? '');
    _authorCtrl = TextEditingController(text: b?.author ?? '');
    _publisherCtrl = TextEditingController(text: b?.publisher ?? '');
    _categoryCtrl = TextEditingController(text: b?.category ?? 'General');
    _isbnCtrl = TextEditingController(text: b?.isbn ?? '');
    _barcodeCtrl = TextEditingController(text: b?.barcode ?? '');
    _accessionCtrl = TextEditingController(text: b?.accessionNumber ?? '');
    _rackCtrl = TextEditingController(text: b?.rackNumber ?? '');
    _shelfCtrl = TextEditingController(text: b?.shelfLocation ?? '');
    _editionCtrl = TextEditingController(text: b?.edition ?? '');
    _languageCtrl = TextEditingController(text: b?.language ?? 'English');
    _priceCtrl = TextEditingController(text: b != null ? '${b.price}' : '0');
    _totalCopiesCtrl = TextEditingController(
      text: b != null ? '${b.totalCopies}' : '1',
    );
    _descriptionCtrl = TextEditingController(text: b?.description ?? '');
    _coverUrlCtrl = TextEditingController(text: b?.coverImageUrl ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _publisherCtrl.dispose();
    _categoryCtrl.dispose();
    _isbnCtrl.dispose();
    _barcodeCtrl.dispose();
    _accessionCtrl.dispose();
    _rackCtrl.dispose();
    _shelfCtrl.dispose();
    _editionCtrl.dispose();
    _languageCtrl.dispose();
    _priceCtrl.dispose();
    _totalCopiesCtrl.dispose();
    _descriptionCtrl.dispose();
    _coverUrlCtrl.dispose();
    _batchDefaultCategoryCtrl.dispose();
    _batchDefaultRackCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitSingle() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<LibraryProvider>();
    final payload = {
      'title': _titleCtrl.text.trim(),
      'author': _authorCtrl.text.trim(),
      'publisher': _publisherCtrl.text.trim(),
      'category': _categoryCtrl.text.trim(),
      'isbn': _isbnCtrl.text.trim(),
      'barcode': _barcodeCtrl.text.trim(),
      'accession_number': _accessionCtrl.text.trim(),
      'rack_number': _rackCtrl.text.trim(),
      'shelf_location': _shelfCtrl.text.trim(),
      'edition': _editionCtrl.text.trim(),
      'language': _languageCtrl.text.trim(),
      'price': double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      'total_copies': int.tryParse(_totalCopiesCtrl.text.trim()) ?? 1,
      'description': _descriptionCtrl.text.trim(),
      'cover_image_url': _coverUrlCtrl.text.trim(),
    };

    bool success;
    if (widget.bookToEdit != null) {
      success = await provider.updateBook(widget.bookToEdit!.id, payload);
    } else {
      success = await provider.createBook(payload);
    }

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(
          context,
          widget.bookToEdit != null
              ? 'Book updated successfully!'
              : 'Book added to catalog!',
        );
      } else {
        AppSnackbar.showError(
          context,
          provider.errorMessage ?? 'Operation failed',
        );
      }
    }
  }

  Future<void> _submitBatch() async {
    if (_batchQueue.isEmpty) {
      AppSnackbar.showError(
        context,
        'Please scan or add at least one book to the batch queue.',
      );
      return;
    }

    final provider = context.read<LibraryProvider>();
    final success = await provider.createBook({'books': _batchQueue});

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(
          context,
          'Successfully registered ${_batchQueue.length} books to library catalog!',
        );
      } else {
        AppSnackbar.showError(
          context,
          provider.errorMessage ?? 'Failed to add batch books',
        );
      }
    }
  }

  Future<void> _scanBarcodeSingle(TextEditingController targetCtrl) async {
    final code = await BarcodeScannerModal.scan(
      context,
      title: 'Scan Book Barcode / ISBN',
      subtitle: 'Align the book barcode in the camera view',
    );
    if (code == null || code.isEmpty) return;
    if (!mounted) return;

    setState(() {
      _isLookingUp = true;
      targetCtrl.text = code;
      _barcodeCtrl.text = code;
      final clean = code.replaceAll(RegExp(r'[^0-9]'), '');
      if (clean.length >= 10) {
        _isbnCtrl.text = code;
      }
    });

    final provider = context.read<LibraryProvider>();
    final trimmed = code.trim().toLowerCase();

    // 1. Check local catalog
    final match = provider.catalog.where((b) {
      return (b.barcode?.toLowerCase() == trimmed) ||
          (b.isbn?.toLowerCase() == trimmed) ||
          (b.accessionNumber?.toLowerCase() == trimmed) ||
          (b.id.toLowerCase() == trimmed);
    }).firstOrNull;

    if (match != null) {
      if (mounted) {
        setState(() {
          _titleCtrl.text = match.title;
          if (match.author != null && match.author!.isNotEmpty) {
            _authorCtrl.text = match.author!;
          }
          if (match.publisher != null && match.publisher!.isNotEmpty) {
            _publisherCtrl.text = match.publisher!;
          }
          if (match.category != null && match.category!.isNotEmpty) {
            _categoryCtrl.text = match.category!;
          }
          if (match.language != null && match.language!.isNotEmpty) {
            _languageCtrl.text = match.language!;
          }
          if (match.rackNumber != null && match.rackNumber!.isNotEmpty) {
            _rackCtrl.text = match.rackNumber!;
          }
          if (match.shelfLocation != null && match.shelfLocation!.isNotEmpty) {
            _shelfCtrl.text = match.shelfLocation!;
          }
          if (match.description != null && match.description!.isNotEmpty) {
            _descriptionCtrl.text = match.description!;
          }
          if (match.coverImageUrl != null && match.coverImageUrl!.isNotEmpty) {
            _coverUrlCtrl.text = match.coverImageUrl!;
          }
          _totalCopiesCtrl.text = '${match.totalCopies + 1}';
          _isLookingUp = false;
        });

        AppSnackbar.showSuccess(
          context,
          'Found existing book "${match.title}" in catalog! Incremented copy count to ${match.totalCopies + 1}.',
          duration: const Duration(seconds: 3),
        );
      }
      return;
    }

    // 2. Fetch online metadata via OpenLibrary & Google Books APIs
    try {
      final onlineResult = await BookLookupService.lookupByIsbn(code);
      if (mounted) {
        if (onlineResult != null) {
          setState(() {
            _titleCtrl.text = onlineResult.title;
            if (onlineResult.author != null &&
                onlineResult.author!.isNotEmpty) {
              _authorCtrl.text = onlineResult.author!;
            }
            if (onlineResult.publisher != null &&
                onlineResult.publisher!.isNotEmpty) {
              _publisherCtrl.text = onlineResult.publisher!;
            }
            if (onlineResult.category != null &&
                onlineResult.category!.isNotEmpty) {
              _categoryCtrl.text = onlineResult.category!;
            }
            if (onlineResult.language != null &&
                onlineResult.language!.isNotEmpty) {
              _languageCtrl.text = onlineResult.language!;
            }
            if (onlineResult.description != null &&
                onlineResult.description!.isNotEmpty) {
              _descriptionCtrl.text = onlineResult.description!;
            }
            if (onlineResult.coverImageUrl != null &&
                onlineResult.coverImageUrl!.isNotEmpty) {
              _coverUrlCtrl.text = onlineResult.coverImageUrl!;
            }
            if (onlineResult.isbn != null && onlineResult.isbn!.isNotEmpty) {
              _isbnCtrl.text = onlineResult.isbn!;
            }
          });

          AppSnackbar.showSuccess(
            context,
            'Found: "${onlineResult.title}"${onlineResult.author != null ? ' by ${onlineResult.author}' : ''}! Details auto-filled.',
            duration: const Duration(seconds: 3),
          );
        } else {
          AppSnackbar.showWarning(
            context,
            'Scanned code: $code (enter remaining details manually)',
            duration: const Duration(seconds: 2),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showInfo(
          context,
          'Scanned code: $code',
          duration: const Duration(seconds: 2),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLookingUp = false);
      }
    }
  }

  Future<void> _scanBarcodeForBatch() async {
    final code = await BarcodeScannerModal.scan(
      context,
      title: 'Scan Book Barcode (Batch Queue)',
      subtitle: 'Align the barcode to add book to batch registration queue',
    );
    if (code == null || code.isEmpty) return;
    if (!mounted) return;

    final trimmed = code.trim().toLowerCase();

    // 1. If this barcode is already in the current batch queue, increment copies (+1)
    final existingIdx = _batchQueue.indexWhere(
      (item) =>
          (item['barcode']?.toString().toLowerCase() == trimmed) ||
          (item['isbn'] != null &&
              item['isbn']?.toString().toLowerCase() == trimmed),
    );

    if (existingIdx != -1) {
      final currentCopies =
          _batchQueue[existingIdx]['total_copies'] as int? ?? 1;
      final newCopies = currentCopies + 1;
      setState(() {
        _batchQueue[existingIdx]['total_copies'] = newCopies;
      });

      AppSnackbar.showSuccess(
        context,
        'Duplicate scan: Incremented "${_batchQueue[existingIdx]['title']}" copies to $newCopies!',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    setState(() => _isBatchScanning = true);

    final provider = context.read<LibraryProvider>();

    String title = 'Book ($code)';
    String? author;
    String? publisher;
    String category = _batchDefaultCategoryCtrl.text.trim().isNotEmpty
        ? _batchDefaultCategoryCtrl.text.trim()
        : 'General';
    String rack = _batchDefaultRackCtrl.text.trim().isNotEmpty
        ? _batchDefaultRackCtrl.text.trim()
        : 'Rack A-1';
    String? coverUrl;

    // Check catalog
    final match = provider.catalog.where((b) {
      return (b.barcode?.toLowerCase() == trimmed) ||
          (b.isbn?.toLowerCase() == trimmed) ||
          (b.id.toLowerCase() == trimmed);
    }).firstOrNull;

    if (match != null) {
      title = match.title;
      author = match.author;
      publisher = match.publisher;
      if (match.category != null) category = match.category!;
      if (match.rackNumber != null) rack = match.rackNumber!;
      coverUrl = match.coverImageUrl;
    } else {
      try {
        final online = await BookLookupService.lookupByIsbn(code);
        if (online != null) {
          title = online.title;
          author = online.author;
          publisher = online.publisher;
          if (online.category != null) category = online.category!;
          coverUrl = online.coverImageUrl;
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _batchQueue.add({
          'title': title,
          'author': author,
          'publisher': publisher,
          'category': category,
          'isbn': code.length >= 10 ? code : null,
          'barcode': code,
          'rack_number': rack,
          'total_copies': 1,
          'cover_image_url': coverUrl,
        });
        _isBatchScanning = false;
      });

      AppSnackbar.showSuccess(
        context,
        'Added "$title" to batch queue (${_batchQueue.length} books ready)',
        duration: const Duration(seconds: 2),
      );
    }
  }

  void _showManualAddDialog() {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final copiesCtrl = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Add Book to Batch Queue',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.deepForest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Book Title *',
                hintText: 'e.g. Science Grade 10',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: authorCtrl,
              decoration: const InputDecoration(
                labelText: 'Author',
                hintText: 'e.g. Dr. H. Sharma',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: copiesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Copies',
                hintText: '1',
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
            onPressed: () {
              final t = titleCtrl.text.trim();
              if (t.isEmpty) return;
              final copies = int.tryParse(copiesCtrl.text.trim()) ?? 1;

              setState(() {
                _batchQueue.add({
                  'title': t,
                  'author': authorCtrl.text.trim().isNotEmpty
                      ? authorCtrl.text.trim()
                      : null,
                  'category': _batchDefaultCategoryCtrl.text.trim(),
                  'rack_number': _batchDefaultRackCtrl.text.trim(),
                  'total_copies': copies,
                });
              });
              Navigator.pop(ctx);
            },
            child: const Text('Add to Queue'),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { titleCtrl.dispose(); authorCtrl.dispose(); copiesCtrl.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.bookToEdit != null;
    final saving = context.watch<LibraryProvider>().savingBook;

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
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle Bar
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
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isEditing
                      ? Icons.edit_note_rounded
                      : Icons.library_add_rounded,
                  color: AppColors.deepForest,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing
                          ? 'Edit Book Details'
                          : (_modeIndex == 0
                                ? 'Add Book'
                                : 'Batch Multi-Book Registration'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      isEditing
                          ? 'Update catalogue item and copies'
                          : (_modeIndex == 0
                                ? 'Scan barcode to auto-fill or enter manually'
                                : 'Scan multiple book barcodes into registration queue'),
                      style: const TextStyle(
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

          if (!isEditing) ...[
            const SizedBox(height: 10),
            // Mode Switcher Pill (Single vs Batch Multi-Add)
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
                      onTap: () => setState(() => _modeIndex = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: _modeIndex == 0
                              ? AppColors.deepForest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 15,
                                color: _modeIndex == 0
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Single Book',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _modeIndex == 0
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
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _modeIndex = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: _modeIndex == 1
                              ? AppColors.deepForest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 15,
                                color: _modeIndex == 1
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Batch Multi-Add (${_batchQueue.length})',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _modeIndex == 1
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
          ],

          const Divider(height: 16),

          // Main Body
          Expanded(
            child: _modeIndex == 0
                ? _buildSingleForm(saving)
                : _buildBatchForm(),
          ),

          const SizedBox(height: 12),

          // Submit Action Button
          ElevatedButton(
            onPressed: saving
                ? null
                : (_modeIndex == 0 ? _submitSingle : _submitBatch),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    isEditing
                        ? 'Update Book'
                        : (_modeIndex == 0
                              ? 'Add to Catalogue'
                              : (_batchQueue.isEmpty
                                    ? 'Scan Books to Add'
                                    : 'Register ${_batchQueue.length} Books to Catalog')),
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

  Widget _buildSingleForm(bool saving) {
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          // Scan Barcode Quick Banner
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 20,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan Barcode / ISBN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepForest,
                        ),
                      ),
                      Text(
                        'Auto-fills title, author & metadata',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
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
                  icon: _isLookingUp
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt_outlined, size: 14),
                  label: Text(
                    _isLookingUp ? 'Searching...' : 'Scan',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: _isLookingUp
                      ? null
                      : () => _scanBarcodeSingle(_barcodeCtrl),
                ),
              ],
            ),
          ),

          _buildTextField(
            controller: _titleCtrl,
            label: 'Book Title *',
            hint: 'e.g. Fundamental Mathematics Grade 10',
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Title is required' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _authorCtrl,
                  label: 'Author',
                  hint: 'e.g. Dr. H.K. Sharma',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _publisherCtrl,
                  label: 'Publisher',
                  hint: 'e.g. Oxford Press',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _categoryCtrl,
                  label: 'Category / Genre *',
                  hint: 'e.g. Science, Fiction, Math',
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Category required'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _languageCtrl,
                  label: 'Language',
                  hint: 'English / Nepali',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _isbnCtrl,
                  label: 'ISBN',
                  hint: '978-3-16-148410-0',
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 18,
                      color: AppColors.deepForest,
                    ),
                    tooltip: 'Scan ISBN',
                    onPressed: () => _scanBarcodeSingle(_isbnCtrl),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _barcodeCtrl,
                  label: 'Barcode',
                  hint: 'e.g. BK-2026-001',
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 18,
                      color: AppColors.deepForest,
                    ),
                    tooltip: 'Scan Barcode',
                    onPressed: () => _scanBarcodeSingle(_barcodeCtrl),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _rackCtrl,
                  label: 'Rack Number',
                  hint: 'Rack B-4',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _shelfCtrl,
                  label: 'Shelf Location',
                  hint: 'Shelf 2',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _totalCopiesCtrl,
                  label: 'Total Copies *',
                  hint: '1',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n < 1) return 'Min 1 copy';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _priceCtrl,
                  label: 'Price (Rs.)',
                  hint: '500',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _descriptionCtrl,
            label: 'Description / Notes',
            hint: 'Brief overview or syllabus topic coverage',
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildBatchForm() {
    return ListView(
      children: [
        // Action Hub for Batch Add
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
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
                      icon: _isBatchScanning
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      label: Text(
                        _isBatchScanning ? 'Scanning...' : 'Scan Book Barcode',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _isBatchScanning ? null : _scanBarcodeForBatch,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepForest,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text(
                      'Add Custom',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _showManualAddDialog,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Default settings for batch
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _batchDefaultCategoryCtrl,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Default Category',
                        labelStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _batchDefaultRackCtrl,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Default Rack',
                        labelStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Queue Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Books in Registration Queue (${_batchQueue.length})',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForest,
              ),
            ),
            if (_batchQueue.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _batchQueue.clear()),
                child: const Text(
                  'Clear Queue',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        if (_batchQueue.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 32,
                  color: AppColors.textMuted,
                ),
                SizedBox(height: 8),
                Text(
                  'No books in queue yet',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Tap "Scan Book Barcode" to rapidly add books to catalog',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ..._batchQueue.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final copies = item['total_copies'] as int? ?? 1;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.deepForest.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${idx + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? 'Untitled',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.deepForest,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${item['author'] ?? 'Unknown'} · ${item['category']} · ${item['rack_number']}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Copies Stepper
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                        onPressed: copies > 1
                            ? () => setState(
                                () => _batchQueue[idx]['total_copies'] =
                                    copies - 1,
                              )
                            : null,
                      ),
                      Text(
                        '$copies',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        onPressed: () => setState(
                          () => _batchQueue[idx]['total_copies'] = copies + 1,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => setState(() => _batchQueue.removeAt(idx)),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.deepForest,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 13, color: AppColors.deepForest),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            suffixIcon: suffixIcon,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.deepForest),
            ),
          ),
        ),
      ],
    );
  }
}
