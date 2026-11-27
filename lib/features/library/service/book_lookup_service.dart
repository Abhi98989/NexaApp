import 'dart:convert';
import 'package:http/http.dart' as http;

class BookLookupResult {
  final String title;
  final String? author;
  final String? publisher;
  final String? category;
  final String? language;
  final String? description;
  final String? coverImageUrl;
  final String? isbn;
  final String? barcode;

  const BookLookupResult({
    required this.title,
    this.author,
    this.publisher,
    this.category,
    this.language,
    this.description,
    this.coverImageUrl,
    this.isbn,
    this.barcode,
  });
}

class BookLookupService {
  static final http.Client _client = http.Client();

  /// Look up book details by ISBN or Barcode using OpenLibrary and Google Books.
  static Future<BookLookupResult?> lookupByIsbn(String rawCode) async {
    final cleanCode = rawCode.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
    if (cleanCode.isEmpty) return null;

    // 1. Try OpenLibrary Books API
    try {
      final olUri = Uri.parse(
        'https://openlibrary.org/api/books?bibkeys=ISBN:$cleanCode&format=json&jscmd=data',
      );
      final olRes = await _client.get(olUri).timeout(const Duration(seconds: 4));

      if (olRes.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(olRes.body);
        final key = 'ISBN:$cleanCode';
        if (data.containsKey(key) && data[key] is Map<String, dynamic>) {
          final item = data[key] as Map<String, dynamic>;
          final title = item['title']?.toString() ?? '';

          if (title.isNotEmpty) {
            String? author;
            if (item['authors'] is List && (item['authors'] as List).isNotEmpty) {
              author = (item['authors'] as List)
                  .map((a) => a['name']?.toString() ?? '')
                  .where((s) => s.isNotEmpty)
                  .join(', ');
            }

            String? publisher;
            if (item['publishers'] is List &&
                (item['publishers'] as List).isNotEmpty) {
              publisher = (item['publishers'] as List)
                  .map((p) => p['name']?.toString() ?? '')
                  .where((s) => s.isNotEmpty)
                  .join(', ');
            }

            String? category;
            if (item['subjects'] is List &&
                (item['subjects'] as List).isNotEmpty) {
              category = (item['subjects'] as List)
                  .map((s) => s['name']?.toString() ?? '')
                  .where((s) => s.isNotEmpty)
                  .take(2)
                  .join(' / ');
            }

            String? coverUrl;
            if (item['cover'] is Map<String, dynamic>) {
              coverUrl = item['cover']['medium']?.toString() ??
                  item['cover']['large']?.toString() ??
                  item['cover']['small']?.toString();
            }

            final notes = item['notes']?.toString();

            return BookLookupResult(
              title: title,
              author: author,
              publisher: publisher,
              category: category,
              description: notes,
              coverImageUrl: coverUrl,
              isbn: cleanCode,
              barcode: rawCode,
            );
          }
        }
      }
    } catch (_) {
      // Fallback to Google Books
    }

    // 2. Fallback to Google Books API
    try {
      final gbUri = Uri.parse(
        'https://www.googleapis.com/books/v1/volumes?q=isbn:$cleanCode',
      );
      final gbRes = await _client.get(gbUri).timeout(const Duration(seconds: 4));

      if (gbRes.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(gbRes.body);
        if (data['totalItems'] != null &&
            (data['totalItems'] as int) > 0 &&
            data['items'] is List) {
          final firstItem = (data['items'] as List).first as Map<String, dynamic>;
          final vol = firstItem['volumeInfo'] as Map<String, dynamic>?;

          if (vol != null) {
            final title = vol['title']?.toString() ?? '';
            if (title.isNotEmpty) {
              String? author;
              if (vol['authors'] is List) {
                author = (vol['authors'] as List)
                    .map((e) => e.toString())
                    .join(', ');
              }

              String? category;
              if (vol['categories'] is List &&
                  (vol['categories'] as List).isNotEmpty) {
                category = (vol['categories'] as List).first.toString();
              }

              final publisher = vol['publisher']?.toString();
              final description = vol['description']?.toString();
              final language = vol['language']?.toString();

              String? coverUrl;
              if (vol['imageLinks'] is Map<String, dynamic>) {
                coverUrl = vol['imageLinks']['thumbnail']?.toString() ??
                    vol['imageLinks']['smallThumbnail']?.toString();
                if (coverUrl != null && coverUrl.startsWith('http://')) {
                  coverUrl = coverUrl.replaceFirst('http://', 'https://');
                }
              }

              return BookLookupResult(
                title: title,
                author: author,
                publisher: publisher,
                category: category,
                language: language != null
                    ? (language == 'en'
                        ? 'English'
                        : (language == 'ne' ? 'Nepali' : language))
                    : null,
                description: description,
                coverImageUrl: coverUrl,
                isbn: cleanCode,
                barcode: rawCode,
              );
            }
          }
        }
      }
    } catch (_) {
      // No result
    }

    return null;
  }
}
