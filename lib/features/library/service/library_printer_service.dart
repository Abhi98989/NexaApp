import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../model/library_book_model.dart';

enum LabelSheetFormat {
  sheetA4(
    name: 'A4 Sticker Sheet (24-up)',
    description: '3 columns × 8 rows on standard A4 peel-and-stick paper',
  ),
  thermalRoll(
    name: 'Thermal Label Roll (50×30mm)',
    description: 'Single continuous label roll for barcode & thermal printers',
  );

  final String name;
  final String description;
  const LabelSheetFormat({required this.name, required this.description});
}

class NetworkPrinterTestResult {
  final bool isSuccess;
  final int latencyMs;
  final String message;

  const NetworkPrinterTestResult({
    required this.isSuccess,
    required this.latencyMs,
    required this.message,
  });
}

class SavedPrinterInfo {
  final String url;
  final String name;
  final String? model;
  final String? location;

  const SavedPrinterInfo({
    required this.url,
    required this.name,
    this.model,
    this.location,
  });

  Printer toPrinter() => Printer(
    url: url,
    name: name,
    model: model,
    location: location,
    isAvailable: true,
  );
}

class LibraryPrinterService {
  static const String _prefKeyUrl = 'library_pref_printer_url';
  static const String _prefKeyName = 'library_pref_printer_name';
  static const String _prefKeyModel = 'library_pref_printer_model';
  static const String _prefKeyLocation = 'library_pref_printer_location';

  // ---------------------------------------------------------------------------
  // Printer Discovery & Persistence
  // ---------------------------------------------------------------------------

  /// Discovers all available system, network (mDNS/AirPrint/IPP), and paired printers.
  static Future<List<Printer>> discoverPrinters() async {
    try {
      return await Printing.listPrinters();
    } catch (e) {
      debugPrint('[LibraryPrinterService] Error listing printers: $e');
      return [];
    }
  }

  /// Loads the saved default printer info from SharedPreferences.
  static Future<SavedPrinterInfo?> getSavedPrinter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final url = prefs.getString(_prefKeyUrl);
      final name = prefs.getString(_prefKeyName);
      if (url == null || name == null) return null;
      return SavedPrinterInfo(
        url: url,
        name: name,
        model: prefs.getString(_prefKeyModel),
        location: prefs.getString(_prefKeyLocation),
      );
    } catch (e) {
      debugPrint('[LibraryPrinterService] Error reading saved printer: $e');
      return null;
    }
  }

  /// Saves the chosen printer as default.
  static Future<void> saveDefaultPrinter(Printer printer) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyUrl, printer.url);
      await prefs.setString(_prefKeyName, printer.name);
      if (printer.model != null) {
        await prefs.setString(_prefKeyModel, printer.model!);
      } else {
        await prefs.remove(_prefKeyModel);
      }
      if (printer.location != null) {
        await prefs.setString(_prefKeyLocation, printer.location!);
      } else {
        await prefs.remove(_prefKeyLocation);
      }
    } catch (e) {
      debugPrint('[LibraryPrinterService] Error saving printer: $e');
    }
  }

  /// Clears saved printer.
  static Future<void> clearDefaultPrinter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKeyUrl);
      await prefs.remove(_prefKeyName);
      await prefs.remove(_prefKeyModel);
      await prefs.remove(_prefKeyLocation);
    } catch (e) {
      debugPrint('[LibraryPrinterService] Error clearing printer: $e');
    }
  }

  /// Tests TCP socket connection to a network printer IP and port (e.g. 9100 RAW, 631 IPP, 515 LPR).
  static Future<NetworkPrinterTestResult> testNetworkSocket(
    String host, {
    int port = 9100,
    Duration timeout = const Duration(milliseconds: 3000),
  }) async {
    // Sanitize host (replace dashes with dots if copied from printer receipt e.g. 192-168-1-100)
    final cleanHost = host.replaceAll('-', '.').trim();
    if (cleanHost.isEmpty) {
      return const NetworkPrinterTestResult(
        isSuccess: false,
        latencyMs: 0,
        message: 'IP address or hostname cannot be empty',
      );
    }

    final stopwatch = Stopwatch()..start();
    try {
      final socket = await Socket.connect(cleanHost, port, timeout: timeout);
      socket.destroy();
      stopwatch.stop();
      return NetworkPrinterTestResult(
        isSuccess: true,
        latencyMs: stopwatch.elapsedMilliseconds,
        message:
            'Connected to $cleanHost:$port in ${stopwatch.elapsedMilliseconds}ms',
      );
    } catch (e) {
      stopwatch.stop();
      String hint = '';
      if (port == 631) {
        hint =
            '\n\nTip: Thermal POS printers (ESC/POS) use Port 9100 RAW, not 631 IPP. Please select "9100 RAW" port.';
      } else if (e.toString().contains('timed out') ||
          e.toString().contains('110')) {
        hint =
            '\n\nTip: Ensure this phone is connected to the same Wi-Fi router (192.168.1.x) as the printer Ethernet cable.';
      }
      return NetworkPrinterTestResult(
        isSuccess: false,
        latencyMs: stopwatch.elapsedMilliseconds,
        message: 'Cannot reach $cleanHost:$port$hint',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Barcode Document Generation
  // ---------------------------------------------------------------------------

  /// Resolves the barcode text for a given book.
  static String resolveBarcode(LibraryBookModel book) {
    if (book.barcode != null && book.barcode!.trim().isNotEmpty) {
      return book.barcode!.trim();
    }
    if (book.accessionNumber != null &&
        book.accessionNumber!.trim().isNotEmpty) {
      return book.accessionNumber!.trim();
    }
    final shortId = book.id.length >= 6 ? book.id.substring(0, 6) : book.id;
    return 'BC$shortId'.toUpperCase();
  }

  /// Builds a single sticker widget for PDF document.
  static pw.Widget _buildPdfBarcodeLabel({
    required LibraryBookModel book,
    required String institutionName,
    required double width,
    required double height,
    bool showBorder = true,
  }) {
    final barcodeText = resolveBarcode(book);
    final schoolUpper = institutionName.toUpperCase();

    return pw.Container(
      width: width,
      height: height,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: showBorder
          ? pw.BoxDecoration(
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
            )
          : null,
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          // Institution Header
          pw.Text(
            schoolUpper,
            style: pw.TextStyle(
              fontSize: 6,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromInt(0xFF1B4332),
            ),
            maxLines: 1,
            overflow: pw.TextOverflow.clip,
          ),

          // Book Title
          pw.Text(
            book.title,
            style: pw.TextStyle(
              fontSize: 6.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
            maxLines: 1,
            overflow: pw.TextOverflow.clip,
            textAlign: pw.TextAlign.center,
          ),

          // Vector Code-128 Barcode
          pw.Container(
            height: 22,
            width: width - 8,
            alignment: pw.Alignment.center,
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.code128(),
              data: barcodeText,
              drawText: false,
              color: PdfColors.black,
            ),
          ),

          // Barcode Text Below
          pw.Text(
            '* $barcodeText *',
            style: pw.TextStyle(
              fontSize: 6.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),

          // Location / Accession info
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                book.category?.isNotEmpty == true ? book.category! : 'General',
                style: const pw.TextStyle(
                  fontSize: 5,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Text(
                book.rackNumber?.isNotEmpty == true
                    ? 'Rack: ${book.rackNumber}'
                    : (book.shelfLocation?.isNotEmpty == true
                          ? 'Shelf: ${book.shelfLocation}'
                          : (book.accessionNumber?.isNotEmpty == true
                                ? 'Acc: ${book.accessionNumber}'
                                : 'Library')),
                style: pw.TextStyle(
                  fontSize: 5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFF1B4332),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Generates the complete PDF bytes for printing or saving.
  static Future<Uint8List> generateLabelsPdf({
    required List<LibraryBookModel> books,
    required String institutionName,
    LabelSheetFormat format = LabelSheetFormat.sheetA4,
  }) async {
    final pdf = pw.Document(
      title: 'Library Barcode Labels',
      author: institutionName,
    );

    if (books.isEmpty) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Center(
            child: pw.Text('No books selected for barcode printing.'),
          ),
        ),
      );
      return pdf.save();
    }

    if (format == LabelSheetFormat.thermalRoll) {
      // 50mm x 30mm continuous label
      final rollFormat = PdfPageFormat(
        50 * PdfPageFormat.mm,
        30 * PdfPageFormat.mm,
        marginAll: 2 * PdfPageFormat.mm,
      );

      for (final book in books) {
        pdf.addPage(
          pw.Page(
            pageFormat: rollFormat,
            build: (context) => _buildPdfBarcodeLabel(
              book: book,
              institutionName: institutionName,
              width: 46 * PdfPageFormat.mm,
              height: 26 * PdfPageFormat.mm,
              showBorder: false,
            ),
          ),
        );
      }
    } else {
      // A4 Sheet: 3 columns x 8 rows = 24 labels per page
      const int cols = 3;
      const int rows = 8;
      const int labelsPerPage = cols * rows;

      // A4 dimensions: 210mm x 297mm
      // Margins: left/right 7mm, top/bottom 10mm
      // Label size: approx 64mm width x 33.5mm height with 2mm gap
      const double labelWidth = 63 * PdfPageFormat.mm;
      const double labelHeight = 33 * PdfPageFormat.mm;

      final chunks = <List<LibraryBookModel>>[];
      for (var i = 0; i < books.length; i += labelsPerPage) {
        final end = (i + labelsPerPage < books.length)
            ? i + labelsPerPage
            : books.length;
        chunks.add(books.sublist(i, end));
      }

      for (final pageBooks in chunks) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.symmetric(
              horizontal: 7 * PdfPageFormat.mm,
              vertical: 8 * PdfPageFormat.mm,
            ),
            build: (context) {
              final rowsWidgets = <pw.Widget>[];
              for (var r = 0; r < rows; r++) {
                final rowChildren = <pw.Widget>[];
                for (var c = 0; c < cols; c++) {
                  final idx = r * cols + c;
                  if (idx < pageBooks.length) {
                    rowChildren.add(
                      _buildPdfBarcodeLabel(
                        book: pageBooks[idx],
                        institutionName: institutionName,
                        width: labelWidth,
                        height: labelHeight,
                        showBorder: true,
                      ),
                    );
                  } else {
                    // Empty placeholder to preserve grid
                    rowChildren.add(
                      pw.SizedBox(width: labelWidth, height: labelHeight),
                    );
                  }
                }
                rowsWidgets.add(
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: rowChildren,
                  ),
                );
                if (r < rows - 1) {
                  rowsWidgets.add(pw.SizedBox(height: 1.8 * PdfPageFormat.mm));
                }
              }

              return pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.start,
                children: rowsWidgets,
              );
            },
          ),
        );
      }
    }

    return pdf.save();
  }

  // ---------------------------------------------------------------------------
  // Printing Execution
  // ---------------------------------------------------------------------------

  /// Generates ESC/POS byte sequence for thermal barcode receipt/label printers.
  static List<int> generateEscPosBarcodeLabel({
    required LibraryBookModel book,
    required String institutionName,
  }) {
    final bytes = <int>[];

    // Initialize printer (ESC @)
    bytes.addAll([0x1B, 0x40]);

    // Align Center (ESC a 1)
    bytes.addAll([0x1B, 0x61, 0x01]);

    // Institution Name (Bold)
    bytes.addAll([0x1B, 0x45, 0x01]); // Bold ON
    bytes.addAll('${institutionName.toUpperCase()}\n'.codeUnits);
    bytes.addAll([0x1B, 0x45, 0x00]); // Bold OFF

    // Book Title
    bytes.addAll('${book.title}\n'.codeUnits);
    if (book.author != null && book.author!.isNotEmpty) {
      bytes.addAll('by ${book.author}\n'.codeUnits);
    }

    // Line Feed
    bytes.addAll([0x0A]);

    // Barcode Configuration:
    // GS h 64 (height = 64 dots)
    bytes.addAll([0x1D, 0x68, 64]);
    // GS w 2 (width = 2 dots)
    bytes.addAll([0x1D, 0x77, 0x02]);
    // GS H 2 (print text below barcode)
    bytes.addAll([0x1D, 0x48, 0x02]);
    // GS f 0 (Font A)
    bytes.addAll([0x1D, 0x66, 0x00]);

    // Print Code-128 Barcode (GS k 73 <length> {B <data>)
    final barcodeText = resolveBarcode(book);
    final codeData = <int>[
      0x7B, 0x42, // '{B' selects Code 128 subset B
      ...barcodeText.codeUnits,
    ];
    bytes.addAll([0x1D, 0x6B, 73, codeData.length, ...codeData]);

    // Feed
    bytes.addAll([0x0A]);

    // Accession, Rack, Category
    final details = <String>[];
    if (book.accessionNumber != null && book.accessionNumber!.isNotEmpty) {
      details.add('Acc: ${book.accessionNumber}');
    }
    if (book.rackNumber != null && book.rackNumber!.isNotEmpty) {
      details.add('Rack: ${book.rackNumber}');
    } else if (book.shelfLocation != null && book.shelfLocation!.isNotEmpty) {
      details.add('Shelf: ${book.shelfLocation}');
    }
    if (book.category != null && book.category!.isNotEmpty) {
      details.add(book.category!);
    }
    if (details.isNotEmpty) {
      bytes.addAll('${details.join(" | ")}\n'.codeUnits);
    }

    // Feed lines & cut (GS V 66 0)
    bytes.addAll([0x0A, 0x0A, 0x0A]);
    bytes.addAll([0x1D, 0x56, 0x42, 0x00]);

    return bytes;
  }

  /// Sends raw ESC/POS bytes directly to a network printer over a TCP socket.
  static Future<bool> printDirectSocket({
    required String host,
    required int port,
    required List<int> bytes,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final cleanHost = host.replaceAll('-', '.').trim();
    Socket? socket;
    try {
      socket = await Socket.connect(cleanHost, port, timeout: timeout);
      socket.add(bytes);
      await socket.flush();
      await Future.delayed(const Duration(milliseconds: 250));
      socket.destroy();
      return true;
    } catch (e) {
      debugPrint('[LibraryPrinterService] Socket print error: $e');
      socket?.destroy();
      return false;
    }
  }

  /// Parses host and port from URL or location string for direct socket printing.
  static (String host, int port)? parseSocketAddress(
    String? url, {
    String? location,
  }) {
    if (url != null && url.trim().isNotEmpty) {
      String raw = url.trim();
      if (raw.startsWith('tcp://') ||
          raw.startsWith('raw://') ||
          raw.startsWith('socket://')) {
        raw = raw.replaceFirst(RegExp(r'^(tcp|raw|socket)://'), '');
      }
      final parts = raw.split(':');
      final host = parts[0].replaceAll('-', '.').trim();
      final isIp = RegExp(
        r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$',
      ).hasMatch(host);
      if (isIp) {
        int port = 9100;
        if (parts.length > 1) {
          port = int.tryParse(parts[1].split('/')[0]) ?? 9100;
        }
        return (host, port);
      }
    }

    if (location != null && location.contains(':')) {
      final locRaw = location.replaceAll('IP:', '').trim();
      final locParts = locRaw.split(':');
      final locHost = locParts[0].replaceAll('-', '.').trim();
      if (RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$').hasMatch(locHost)) {
        final locPort = locParts.length > 1
            ? (int.tryParse(locParts[1]) ?? 9100)
            : 9100;
        return (locHost, locPort);
      }
    }

    return null;
  }

  /// Prints barcode labels using direct TCP socket (for thermal printers) or system dialog fallback.
  static Future<bool> printLabels({
    required BuildContext context,
    required List<LibraryBookModel> books,
    required String institutionName,
    LabelSheetFormat format = LabelSheetFormat.sheetA4,
    Printer? targetPrinter,
  }) async {
    if (books.isEmpty) {
      AppSnackbar.showWarning(context, 'No books available to print.');
      return false;
    }

    try {
      // 1. Resolve printer if null by checking saved preferences
      Printer? printer = targetPrinter;
      if (printer == null) {
        final saved = await getSavedPrinter();
        if (saved != null) {
          printer = saved.toPrinter();
        }
      }

      // 2. Check if this is a direct TCP network printer (Port 9100 ESC/POS)
      final socketTarget = parseSocketAddress(
        printer?.url,
        location: printer?.location,
      );
      if (socketTarget != null) {
        final (host, port) = socketTarget;
        final allBytes = <int>[];
        for (final book in books) {
          allBytes.addAll(
            generateEscPosBarcodeLabel(
              book: book,
              institutionName: institutionName,
            ),
          );
        }

        final success = await printDirectSocket(
          host: host,
          port: port,
          bytes: allBytes,
        );

        if (context.mounted) {
          if (success) {
            AppSnackbar.showSuccess(
              context,
              'Directly printed ${books.length} barcode sticker(s) to ${printer?.name ?? host}!',
            );
          } else {
            AppSnackbar.showError(
              context,
              'Failed to reach printer at $host:$port. Ensure laptop portproxy is running & phone is on Wi-Fi.',
            );
          }
        }
        return success;
      }

      final docName =
          'library_barcodes_${DateTime.now().millisecondsSinceEpoch}';

      if (printer != null) {
        final success = await Printing.directPrintPdf(
          printer: printer,
          name: docName,
          onLayout: (pdfFormat) => generateLabelsPdf(
            books: books,
            institutionName: institutionName,
            format: format,
          ),
        );
        if (context.mounted) {
          if (success) {
            AppSnackbar.showSuccess(
              context,
              'Sent ${books.length} barcode label(s) to ${printer.name}',
            );
          } else {
            AppSnackbar.showWarning(
              context,
              'Printing to ${printer.name} did not complete. Check printer status.',
            );
          }
        }
        return success;
      } else {
        // Fallback to system layout print preview
        final success = await Printing.layoutPdf(
          name: docName,
          onLayout: (pdfFormat) => generateLabelsPdf(
            books: books,
            institutionName: institutionName,
            format: format,
          ),
        );
        return success;
      }
    } catch (e) {
      debugPrint('[LibraryPrinterService] Print error: $e');
      if (context.mounted) {
        AppSnackbar.showError(context, 'Print error: $e');
      }
      return false;
    }
  }

  /// Prints a single test calibration label with institution branding.
  static Future<bool> printTestLabel({
    required BuildContext context,
    required String institutionName,
    Printer? targetPrinter,
  }) async {
    final testBook = LibraryBookModel(
      id: 'TEST-001',
      title: 'TEST BARCODE CALIBRATION',
      author: 'Library System',
      category: 'TEST',
      barcode: 'SN-TEST-880011',
      accessionNumber: 'ACC-0001',
      shelfLocation: 'Stack A1',
      rackNumber: 'R-01',
      totalCopies: 1,
      availableCopies: 1,
    );

    return printLabels(
      context: context,
      books: [testBook],
      institutionName: institutionName,
      format: LabelSheetFormat.thermalRoll,
      targetPrinter: targetPrinter,
    );
  }

  /// Shares or saves the generated barcode labels PDF.
  static Future<void> shareOrSavePdf({
    required BuildContext context,
    required List<LibraryBookModel> books,
    required String institutionName,
    LabelSheetFormat format = LabelSheetFormat.sheetA4,
  }) async {
    try {
      final bytes = await generateLabelsPdf(
        books: books,
        institutionName: institutionName,
        format: format,
      );

      final filename =
          'library_barcodes_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (e) {
      debugPrint('[LibraryPrinterService] Share PDF error: $e');
      if (context.mounted) {
        AppSnackbar.showError(context, 'Failed to export PDF: $e');
      }
    }
  }
}
