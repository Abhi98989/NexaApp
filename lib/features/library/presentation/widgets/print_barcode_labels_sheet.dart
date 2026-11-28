import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/library_book_model.dart';
import '../../provider/library_provider.dart';
import '../../service/library_printer_service.dart';
import 'printer_connection_dialog.dart';

// Code 128 (Subset B) Standard Patterns
const List<String> code128Patterns = [
  '212222',
  '222122',
  '222221',
  '121223',
  '121322',
  '131222',
  '122213',
  '122312',
  '132212',
  '221213',
  '221312',
  '231212',
  '112232',
  '122132',
  '122231',
  '113222',
  '123122',
  '123221',
  '223211',
  '221132',
  '221231',
  '213212',
  '223112',
  '312131',
  '311222',
  '321122',
  '321221',
  '312212',
  '322112',
  '322211',
  '212123',
  '212321',
  '232121',
  '111323',
  '131123',
  '131321',
  '112313',
  '132113',
  '132311',
  '211313',
  '231113',
  '231311',
  '112133',
  '112331',
  '132131',
  '113123',
  '113321',
  '133121',
  '313121',
  '211331',
  '231131',
  '213113',
  '213311',
  '213131',
  '311123',
  '311321',
  '331121',
  '312113',
  '312311',
  '332111',
  '314111',
  '221411',
  '431111',
  '111224',
  '111422',
  '121124',
  '121421',
  '141122',
  '141221',
  '112214',
  '112412',
  '122114',
  '122411',
  '142112',
  '142211',
  '241211',
  '221114',
  '413111',
  '241112',
  '134111',
  '111242',
  '121142',
  '121241',
  '114212',
  '124112',
  '124211',
  '411212',
  '421112',
  '421211',
  '212141',
  '214121',
  '412121',
  '111143',
  '111341',
  '131141',
  '114113',
  '114311',
  '411113',
  '411311',
  '113141',
  '114131',
  '311141',
  '411131',
  '211412',
  '211214',
  '211232',
  '2331112',
];

class Code128Painter extends CustomPainter {
  final String text;
  final Color barColor;

  Code128Painter({required this.text, this.barColor = const Color(0xFF0F172A)});

  @override
  void paint(Canvas canvas, Size size) {
    if (text.trim().isEmpty) return;

    final clean = text.trim();
    int checksum = 104;
    final List<int> patternIndices = [104];

    for (int i = 0; i < clean.length; i++) {
      final code = clean.codeUnitAt(i) - 32;
      final val = (code >= 0 && code <= 94) ? code : 0;
      patternIndices.add(val);
      checksum += val * (i + 1);
    }

    patternIndices.add(checksum % 103);
    patternIndices.add(106); // Stop code

    // Calculate total modules
    int totalModules = 20; // Quiet zones
    for (final idx in patternIndices) {
      final pattern = code128Patterns[idx];
      for (int j = 0; j < pattern.length; j++) {
        totalModules += int.parse(pattern[j]);
      }
    }

    final moduleWidth = size.width / totalModules;
    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    double currentX = 10 * moduleWidth;

    for (final idx in patternIndices) {
      final pattern = code128Patterns[idx];
      for (int j = 0; j < pattern.length; j++) {
        final w = int.parse(pattern[j]) * moduleWidth;
        final isBar = (j % 2 == 0);
        if (isBar) {
          canvas.drawRect(
            Rect.fromLTWH(currentX, 2, w, size.height - 4),
            paint,
          );
        }
        currentX += w;
      }
    }
  }

  @override
  bool shouldRepaint(covariant Code128Painter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.barColor != barColor;
}

class PrintBarcodeLabelsSheet extends StatefulWidget {
  final LibraryBookModel? initialBook;
  const PrintBarcodeLabelsSheet({super.key, this.initialBook});

  static Future<void> show(
    BuildContext context, {
    LibraryBookModel? initialBook,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PrintBarcodeLabelsSheet(initialBook: initialBook),
    );
  }

  @override
  State<PrintBarcodeLabelsSheet> createState() =>
      _PrintBarcodeLabelsSheetState();
}

class _PrintBarcodeLabelsSheetState extends State<PrintBarcodeLabelsSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'ALL';

  Printer? _selectedPrinter;
  SavedPrinterInfo? _savedPrinter;
  LabelSheetFormat _sheetFormat = LabelSheetFormat.sheetA4;
  bool _isPrinting = false;
  String? _printingBookId;

  @override
  void initState() {
    super.initState();
    if (widget.initialBook != null) {
      _searchCtrl.text = widget.initialBook!.title;
      if (widget.initialBook!.category != null) {
        _selectedCategory = widget.initialBook!.category!;
      }
    }
    _loadSavedPrinter();
  }

  Future<void> _loadSavedPrinter() async {
    final saved = await LibraryPrinterService.getSavedPrinter();
    if (saved != null && mounted) {
      final isSocket =
          LibraryPrinterService.parseSocketAddress(
            saved.url,
            location: saved.location,
          ) !=
          null;
      setState(() {
        _savedPrinter = saved;
        _selectedPrinter = saved.toPrinter();
        if (isSocket) {
          _sheetFormat = LabelSheetFormat.thermalRoll;
        }
      });
      final list = await LibraryPrinterService.discoverPrinters();
      final match = list.where((p) => p.url == saved.url).firstOrNull;
      if (mounted && match != null) {
        setState(() {
          _selectedPrinter = match;
        });
      }
    }
  }

  Future<void> _openPrinterSetup(String schoolName) async {
    final chosen = await PrinterConnectionDialog.show(
      context,
      institutionName: schoolName,
      currentPrinter: _selectedPrinter,
    );
    if (mounted) {
      final saved = await LibraryPrinterService.getSavedPrinter();
      setState(() {
        _savedPrinter = saved;
        if (chosen != null) {
          _selectedPrinter = chosen;
          final isSocket =
              LibraryPrinterService.parseSocketAddress(
                chosen.url,
                location: chosen.location,
              ) !=
              null;
          if (isSocket) {
            _sheetFormat = LabelSheetFormat.thermalRoll;
          }
        } else if (saved != null) {
          _selectedPrinter = saved.toPrinter();
        }
      });
    }
  }

  Future<void> _printAll(
    List<LibraryBookModel> books,
    String schoolName,
  ) async {
    if (books.isEmpty) {
      AppSnackbar.showWarning(context, 'No books available to print.');
      return;
    }
    setState(() => _isPrinting = true);
    try {
      await LibraryPrinterService.printLabels(
        context: context,
        books: books,
        institutionName: schoolName,
        format: _sheetFormat,
        targetPrinter: _selectedPrinter,
      );
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  Future<void> _printSingleBook(
    LibraryBookModel book,
    String schoolName,
  ) async {
    if (_printingBookId != null) return;
    setState(() => _printingBookId = book.id);
    try {
      await LibraryPrinterService.printLabels(
        context: context,
        books: [book],
        institutionName: schoolName,
        format: _sheetFormat,
        targetPrinter: _selectedPrinter,
      );
    } finally {
      if (mounted) {
        setState(() => _printingBookId = null);
      }
    }
  }

  Future<void> _sharePdf(
    List<LibraryBookModel> books,
    String schoolName,
  ) async {
    if (books.isEmpty) {
      AppSnackbar.showWarning(context, 'No books selected to export.');
      return;
    }
    await LibraryPrinterService.shareOrSavePdf(
      context: context,
      books: books,
      institutionName: schoolName,
      format: _sheetFormat,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final auth = context.watch<AuthProvider>();
    final String schoolName =
        auth.institutionName ??
        auth.currentUser?.institution?.institutionName ??
        'Library';

    final catalog = provider.catalog;
    final categories = ['ALL', ...provider.categories];

    // Filter books based on search & category
    final filtered = catalog.where((b) {
      final matchesCat =
          _selectedCategory == 'ALL' || b.category == _selectedCategory;
      final q = _searchCtrl.text.trim().toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          (b.author?.toLowerCase().contains(q) ?? false) ||
          (b.barcode?.toLowerCase().contains(q) ?? false) ||
          (b.accessionNumber?.toLowerCase().contains(q) ?? false);
      return matchesCat && matchesSearch;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.90,
      minChildSize: 0.50,
      maxChildSize: 0.96,
      builder: (context, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Top drag pill
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.deepForest.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        color: AppColors.deepForest,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Print Barcode Labels (${filtered.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Scannable Code-128 sticker labels for book spines',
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
                        Icons.print_outlined,
                        color: AppColors.deepForest,
                        size: 22,
                      ),
                      tooltip: 'Printer Connection Setup',
                      onPressed: () => _openPrinterSetup(schoolName),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textMuted,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Active Printer & Format Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_ethernet_rounded,
                      size: 16,
                      color: _selectedPrinter != null
                          ? Colors.green.shade800
                          : AppColors.deepForest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => _openPrinterSetup(schoolName),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _selectedPrinter != null
                                        ? _selectedPrinter!.name
                                        : 'No printer connected',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepForest,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_savedPrinter != null &&
                                    _selectedPrinter?.url ==
                                        _savedPrinter!.url) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.deepForest.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'DEFAULT',
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 4),
                                const Text(
                                  '• Setup',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              _selectedPrinter != null
                                  ? (_selectedPrinter!.model ??
                                        _selectedPrinter!.url)
                                  : 'Tap to scan network or connect printer',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Format Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<LabelSheetFormat>(
                          value: _sheetFormat,
                          isDense: true,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForest,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: LabelSheetFormat.sheetA4,
                              child: Text('A4 Sheet (24-up)'),
                            ),
                            DropdownMenuItem(
                              value: LabelSheetFormat.thermalRoll,
                              child: Text('Thermal Roll (50×30)'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _sheetFormat = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Search & Filter Toolbar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search title, author, barcode, accession...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.deepForest,
                          size: 20,
                        ),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: Colors.white,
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
                    const SizedBox(height: 10),
                    // Categories horizontal chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          final isSel = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSel
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSel
                                      ? AppColors.white
                                      : AppColors.deepForest,
                                ),
                              ),
                              selected: isSel,
                              selectedColor: AppColors.deepForest,
                              backgroundColor: Colors.white,
                              checkmarkColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isSel
                                      ? AppColors.deepForest
                                      : AppColors.border,
                                ),
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Labels Grid / List
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 48,
                                color: AppColors.textMuted,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No book barcodes found matching filter',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final book = filtered[index];
                          return _buildBarcodeStickerCard(book, schoolName);
                        },
                      ),
              ),

              // Bottom Action Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    // Connect Printer button
                    OutlinedButton.icon(
                      icon: const Icon(
                        Icons.settings_ethernet_rounded,
                        size: 16,
                      ),
                      label: const Text(
                        'Printer',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _openPrinterSetup(schoolName),
                    ),
                    const SizedBox(width: 8),
                    // Export/Share PDF button
                    OutlinedButton.icon(
                      icon: const Icon(Icons.share_outlined, size: 16),
                      label: const Text(
                        'PDF',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _sharePdf(filtered, schoolName),
                    ),
                    const SizedBox(width: 8),
                    // Primary Print All button
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: _isPrinting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Icon(Icons.print_rounded, size: 18),
                        label: Text(
                          _isPrinting
                              ? 'Printing...'
                              : 'Print All (${filtered.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isPrinting
                            ? null
                            : () => _printAll(filtered, schoolName),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBarcodeStickerCard(LibraryBookModel book, String schoolName) {
    final shortId = book.id.length > 6 ? book.id.substring(0, 6) : book.id;
    final barcodeText = book.barcode?.isNotEmpty == true
        ? book.barcode!
        : (book.accessionNumber?.isNotEmpty == true
              ? book.accessionNumber!
              : 'BC$shortId');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Institution Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  schoolName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    color: AppColors.deepForest,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${book.availableCopies}/${book.totalCopies} Available',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Book Title & Author
          Text(
            book.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            'by ${book.author?.isNotEmpty == true ? book.author : "Unknown Author"}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Real Code-128 Barcode Vector Lines
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: Code128Painter(text: barcodeText),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '* $barcodeText *',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (book.accessionNumber?.isNotEmpty == true) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Acc: ${book.accessionNumber}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Bottom Category & Shelf Location
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.deepForest.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  book.category?.isNotEmpty == true
                      ? book.category!
                      : 'General',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.shelves,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    book.rackNumber?.isNotEmpty == true
                        ? 'Rack: ${book.rackNumber}'
                        : (book.shelfLocation?.isNotEmpty == true
                              ? 'Shelf: ${book.shelfLocation}'
                              : 'Main Stack'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),

          // Individual Sticker Print Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Barcode: $barcodeText',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              OutlinedButton.icon(
                icon: _printingBookId == book.id
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: AppColors.deepForest,
                        ),
                      )
                    : const Icon(Icons.print_outlined, size: 13),
                label: Text(
                  _printingBookId == book.id ? 'Printing...' : 'Print Sticker',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: _printingBookId != null
                    ? null
                    : () => _printSingleBook(book, schoolName),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
