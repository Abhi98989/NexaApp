import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';

class DateFormatter {
  static String short(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class NepaliDateHelper {
  /// Converts an AD DateTime to Nepali DateTime (BS)
  static NepaliDateTime? toNepali(DateTime? date) {
    if (date == null) return null;
    try {
      return date.toNepaliDateTime();
    } catch (_) {
      return null;
    }
  }

  /// Formats BS date e.g. "12 Bhadra 2083 (BS)" or "12 Bhadra 2083"
  static String formatBs(DateTime? date, {bool includeYear = true, bool appendBs = true}) {
    if (date == null) return '';
    try {
      final nepali = date.toNepaliDateTime();
      final pattern = includeYear ? 'dd MMMM yyyy' : 'dd MMMM';
      final formatted = NepaliDateFormat(pattern, Language.english).format(nepali);
      return appendBs ? '$formatted (BS)' : formatted;
    } catch (_) {
      return '';
    }
  }

  /// Formats short BS date e.g. "12 Bha BS" or "12 Bhadra"
  static String formatBsShort(DateTime? date) {
    if (date == null) return '';
    try {
      final nepali = date.toNepaliDateTime();
      return '${NepaliDateFormat('dd MMM', Language.english).format(nepali)} BS';
    } catch (_) {
      return '';
    }
  }

  /// Formats AD date e.g. "28 Aug 2026 (AD)"
  static String formatAd(DateTime? date, {bool includeYear = true, bool appendAd = true}) {
    if (date == null) return '';
    final pattern = includeYear ? 'dd MMM yyyy' : 'dd MMM';
    final formatted = DateFormat(pattern).format(date);
    return appendAd ? '$formatted (AD)' : formatted;
  }

  /// Formats dual AD and BS date e.g. "28 Aug 2026 (AD) • 12 Bhadra 2083 (BS)"
  static String formatDual(DateTime? date) {
    if (date == null) return '';
    try {
      final adStr = DateFormat('dd MMM yyyy').format(date);
      final nepali = date.toNepaliDateTime();
      final bsStr = NepaliDateFormat('dd MMMM yyyy', Language.english).format(nepali);
      return '$adStr (AD) • $bsStr (BS)';
    } catch (_) {
      return DateFormat('dd MMM yyyy').format(date);
    }
  }

  /// Formats dual short e.g. "28 Aug (AD) • 12 Bha (BS)"
  static String formatDualShort(DateTime? date) {
    if (date == null) return '';
    try {
      final adStr = DateFormat('dd MMM').format(date);
      final nepali = date.toNepaliDateTime();
      final bsStr = NepaliDateFormat('dd MMM', Language.english).format(nepali);
      return '$adStr (AD) • $bsStr (BS)';
    } catch (_) {
      return DateFormat('dd MMM').format(date);
    }
  }
}

