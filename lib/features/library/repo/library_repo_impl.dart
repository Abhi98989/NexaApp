import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/library_analytics_model.dart';
import '../model/library_book_copy_model.dart';
import '../model/library_book_model.dart';
import '../model/library_member_model.dart';
import '../model/library_purchase_order_model.dart';
import '../model/library_reservation_model.dart';
import '../model/library_settings_model.dart';
import '../model/library_supplier_model.dart';
import '../model/library_transaction_model.dart';
import 'library_repo.dart';

class LibraryRepoImpl implements LibraryRepo {
  final THttpHelper _httpHelper;

  LibraryRepoImpl({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  @override
  Future<Map<String, dynamic>> getCatalog({
    String? search,
    String? category,
    bool availableOnly = false,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (category != null && category.isNotEmpty && category != 'ALL') {
      queryParams['category'] = category;
    }
    if (availableOnly) queryParams['availableOnly'] = 'true';

    final uri = Uri.parse(ApiEndpoints.libraryBooks)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();
    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final rawBooks = data['books'] is List ? (data['books'] as List) : [];
      final books = rawBooks
          .map((e) => LibraryBookModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final categories = (data['categories'] is List
              ? (data['categories'] as List)
              : [])
          .map((e) => e.toString())
          .toList();

      return {
        'books': books,
        'categories': categories,
      };
    } else {
      throw Exception(res.error ?? 'Failed to load library catalog');
    }
  }

  @override
  Future<Map<String, dynamic>> createBook(Map<String, dynamic> data) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryBooks,
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to add book');
    }
  }

  @override
  Future<Map<String, dynamic>> updateBook(
      String id, Map<String, dynamic> data) async {
    final res = await _httpHelper.put(
      ApiEndpoints.libraryBooks,
      data: {'id': id, ...data},
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to update book');
    }
  }

  @override
  Future<bool> deleteBook(String id) async {
    final uri = Uri.parse(ApiEndpoints.libraryBooks)
        .replace(queryParameters: {'id': id}).toString();
    final res = await _httpHelper.delete(uri);
    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to delete book');
    }
  }

  @override
  Future<Map<String, dynamic>> getMyBooks() async {
    final res = await _httpHelper.get(ApiEndpoints.libraryMyBooks);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final rawActive =
          data['activeLoans'] is List ? (data['activeLoans'] as List) : [];
      final rawPast =
          data['pastLoans'] is List ? (data['pastLoans'] as List) : [];

      final activeLoans = rawActive
          .map((e) =>
              LibraryTransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final pastLoans = rawPast
          .map((e) =>
              LibraryTransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final summary = LibrarySummaryModel.fromJson(
          data['summary'] as Map<String, dynamic>?);

      return {
        'activeLoans': activeLoans,
        'pastLoans': pastLoans,
        'summary': summary,
      };
    } else {
      throw Exception(res.error ?? 'Failed to load borrowed books');
    }
  }

  @override
  Future<Map<String, dynamic>> getTransactions({
    String? search,
    String? status,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (status != null && status.isNotEmpty && status != 'ALL') {
      queryParams['status'] = status;
    }

    final uri = Uri.parse(ApiEndpoints.libraryTransactions)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();
    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final rawTrans =
          data['transactions'] is List ? (data['transactions'] as List) : [];
      final transactions = rawTrans
          .map((e) =>
              LibraryTransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return {
        'transactions': transactions,
        'summary': data['summary'] ?? {},
      };
    } else {
      throw Exception(res.error ?? 'Failed to load library transactions');
    }
  }

  @override
  Future<Map<String, dynamic>> issueBook({
    String? bookId,
    List<String>? bookIds,
    String? barcode,
    List<String>? barcodes,
    required String membershipId,
    String? customDueDate,
    String? remarks,
  }) async {
    final effectiveBookIds = bookIds ?? (bookId != null ? [bookId] : <String>[]);
    final primaryBookId =
        bookId ?? (effectiveBookIds.isNotEmpty ? effectiveBookIds.first : null);
    final primaryBarcode = barcode ??
        (barcodes != null && barcodes.isNotEmpty ? barcodes.first : null);

    final payload = <String, dynamic>{
      'bookId': ?primaryBookId,
      'book_id': ?primaryBookId,
      if (effectiveBookIds.isNotEmpty) 'bookIds': effectiveBookIds,
      if (effectiveBookIds.isNotEmpty) 'book_ids': effectiveBookIds,
      'barcode': ?primaryBarcode,
      if (barcodes != null && barcodes.isNotEmpty) 'barcodes': barcodes,
      'membershipId': membershipId,
      'membership_id': membershipId,
      'member_id': membershipId,
      'memberId': membershipId,
      if (customDueDate != null && customDueDate.isNotEmpty) ...{
        'customDueDate': customDueDate,
        'custom_due_date': customDueDate,
        'dueDate': customDueDate,
        'due_date': customDueDate,
      },
      'remarks': ?(remarks?.isNotEmpty == true ? remarks : null),
    };

    if (effectiveBookIds.length > 1) {
      // First attempt batch endpoint
      final batchRes = await _httpHelper.post(
        ApiEndpoints.libraryIssue,
        data: payload,
      );

      if (batchRes.isSuccess) {
        return batchRes.data is Map<String, dynamic>
            ? batchRes.data as Map<String, dynamic>
            : {'success': true};
      }

      // If batch endpoint failed or is not yet deployed on server, issue sequentially
      final results = <Map<String, dynamic>>[];
      for (final singleId in effectiveBookIds) {
        final res = await _httpHelper.post(
          ApiEndpoints.libraryIssue,
          data: {
            'bookId': singleId,
            'book_id': singleId,
            'membershipId': membershipId,
            'membership_id': membershipId,
            'member_id': membershipId,
            'memberId': membershipId,
            if (customDueDate != null && customDueDate.isNotEmpty) ...{
              'customDueDate': customDueDate,
              'custom_due_date': customDueDate,
              'dueDate': customDueDate,
              'due_date': customDueDate,
            },
            if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
          },
        );
        if (!res.isSuccess) {
          throw Exception(res.error ?? 'Failed to issue book');
        }
        if (res.data is Map<String, dynamic>) {
          results.add(res.data as Map<String, dynamic>);
        }
      }
      return {
        'success': true,
        'count': results.length,
        'message': 'Successfully issued ${results.length} books!',
      };
    } else {
      final res = await _httpHelper.post(
        ApiEndpoints.libraryIssue,
        data: payload,
      );

      if (res.isSuccess) {
        return res.data is Map<String, dynamic>
            ? res.data as Map<String, dynamic>
            : {'success': true};
      } else {
        throw Exception(res.error ?? 'Failed to issue book');
      }
    }
  }

  @override
  Future<Map<String, dynamic>> returnBook({
    required String transactionId,
    String returnCondition = 'GOOD',
    bool collectFineNow = false,
    bool waiveFine = false,
    String? waiveReason,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryReturn,
      data: {
        'transactionId': transactionId,
        'returnCondition': returnCondition,
        'collectFineNow': collectFineNow,
        'waiveFine': waiveFine,
        if (waiveReason != null && waiveReason.isNotEmpty)
          'waiveReason': waiveReason,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to return book');
    }
  }

  @override
  Future<Map<String, dynamic>> renewBook(
    String transactionId, {
    String? customDueDate,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryReturn,
      data: {
        'transactionId': transactionId,
        'action': 'RENEW',
        if (customDueDate != null && customDueDate.isNotEmpty)
          'customDueDate': customDueDate,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to renew book');
    }
  }

  @override
  Future<Map<String, dynamic>> markBookLost(
    String transactionId, {
    double? fineAmount,
    String? remarks,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryReturn,
      data: {
        'transactionId': transactionId,
        'returnCondition': 'LOST',
        // ignore: use_null_aware_elements
        if (fineAmount != null) 'fineAmount': fineAmount,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to mark book as lost');
    }
  }

  @override
  Future<List<LibraryMemberModel>> searchMembers(String query,
      {String? role}) async {
    final queryParams = <String, String>{};
    if (query.isNotEmpty) queryParams['search'] = query;
    if (role != null && role.isNotEmpty && role != 'ALL') {
      queryParams['role'] = role;
    }

    final uri = Uri.parse(ApiEndpoints.libraryMembers)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();
    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final rawMembers =
          data['members'] is List ? (data['members'] as List) : [];
      return rawMembers
          .map((e) => LibraryMemberModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  @override
  Future<Map<String, dynamic>> getFines({String? status}) async {
    final queryParams = <String, String>{};
    if (status != null && status.isNotEmpty && status != 'ALL') {
      queryParams['status'] = status;
    }

    final uri = Uri.parse(ApiEndpoints.libraryFines)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();
    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final rawFines = data['fines'] is List ? (data['fines'] as List) : [];
      return {
        'fines': rawFines,
        'summary': data['summary'] ?? {},
      };
    } else {
      throw Exception(res.error ?? 'Failed to load library fines');
    }
  }

  @override
  Future<bool> collectFine(
    String transactionId, {
    required double amount,
    String? remarks,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryFines,
      data: {
        'action': 'COLLECT',
        'transactionId': transactionId,
        'amount': amount,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );

    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to collect fine');
    }
  }

  @override
  Future<bool> waiveFine(
    String transactionId, {
    required String reason,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryFines,
      data: {
        'action': 'WAIVE',
        'transactionId': transactionId,
        'reason': reason,
      },
    );

    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to waive fine');
    }
  }

  @override
  Future<LibrarySettingsModel> getSettings() async {
    final res = await _httpHelper.get(ApiEndpoints.librarySettings);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      return LibrarySettingsModel.fromJson(
          data['settings'] as Map<String, dynamic>?);
    } else {
      return const LibrarySettingsModel();
    }
  }

  @override
  Future<bool> updateSettings(Map<String, dynamic> settings) async {
    final res = await _httpHelper.put(
      ApiEndpoints.librarySettings,
      data: settings,
    );

    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to update library settings');
    }
  }

  @override
  Future<Map<String, dynamic>> sendReminders({
    String? transactionId,
    bool sendToAllOverdue = false,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryReminders,
      data: {
        // ignore: use_null_aware_elements
        if (transactionId != null) 'transactionId': transactionId,
        'sendToAllOverdue': sendToAllOverdue,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to send reminders');
    }
  }

  @override
  Future<List<LibraryBookCopyModel>> getBookCopies(String bookId) async {
    final res = await _httpHelper.get('/library/books/$bookId/copies');
    if (res.isSuccess) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final list = (data['copies'] as List?) ?? [];
      return list
          .map((c) => LibraryBookCopyModel.fromJson(c as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(res.error ?? 'Failed to fetch book copies');
    }
  }

  @override
  Future<Map<String, dynamic>> addBookCopies(
    String bookId, {
    int count = 1,
    String? rackNumber,
    String? shelfLocation,
    String? condition,
    double? price,
    String? supplierName,
    String? remarks,
  }) async {
    final res = await _httpHelper.post(
      '/library/books/$bookId/copies',
      data: {
        'count': count,
        'rack_number': ?rackNumber,
        'shelf_location': ?shelfLocation,
        'condition': ?condition,
        'price': ?price,
        'supplier_name': ?supplierName,
        'remarks': ?remarks,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to add copies');
    }
  }

  @override
  Future<Map<String, dynamic>> updateCopy(
    String copyId,
    Map<String, dynamic> data,
  ) async {
    final res = await _httpHelper.put(
      '/library/copies/$copyId',
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to update physical copy');
    }
  }

  @override
  Future<bool> deleteCopy(String copyId) async {
    final res = await _httpHelper.delete('/library/copies/$copyId');
    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to delete copy');
    }
  }

  @override
  Future<List<LibraryReservationModel>> getReservations({
    String? status,
    String? bookId,
    bool myOnly = false,
  }) async {
    final queryParams = <String, String>{};
    if (status != null && status != 'ALL') queryParams['status'] = status;
    if (bookId != null && bookId.isNotEmpty) queryParams['bookId'] = bookId;
    if (myOnly) queryParams['my'] = 'true';

    final uri = Uri.parse(ApiEndpoints.libraryReservations)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();

    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final list = (data['reservations'] as List?) ?? [];
      return list
          .map((r) => LibraryReservationModel.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(res.error ?? 'Failed to fetch reservations');
    }
  }

  @override
  Future<Map<String, dynamic>> createReservation({
    required String bookId,
    String? membershipId,
    String? notes,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryReservations,
      data: {
        'book_id': bookId,
        'membership_id': ?membershipId,
        'notes': ?notes,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to place reservation');
    }
  }

  @override
  Future<Map<String, dynamic>> updateReservation(
    String reservationId, {
    required String action,
    String? reason,
  }) async {
    final res = await _httpHelper.put(
      '${ApiEndpoints.libraryReservations}/$reservationId',
      data: {
        'action': action,
        'cancelled_reason': ?reason,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to update reservation');
    }
  }

  @override
  Future<bool> deleteReservation(String reservationId) async {
    final res = await _httpHelper.delete('${ApiEndpoints.libraryReservations}/$reservationId');
    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to delete reservation');
    }
  }

  @override
  Future<Map<String, dynamic>> recordFinePayment({
    required String transactionId,
    required double amount,
    String paymentMethod = 'CASH',
    String? remarks,
  }) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryFineCollect,
      data: {
        'transaction_id': transactionId,
        'amount_paid': amount,
        'payment_method': paymentMethod,
        'remarks': ?remarks,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to record fine payment');
    }
  }

  // Phase 3: Suppliers & Vendors
  @override
  Future<List<LibrarySupplierModel>> getSuppliers({String? search, String? status}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (status != null && status != 'ALL') queryParams['status'] = status;

    final uri = Uri.parse(ApiEndpoints.librarySuppliers)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();

    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final list = (data['suppliers'] as List?) ?? [];
      return list
          .map((s) => LibrarySupplierModel.fromJson(s as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(res.error ?? 'Failed to fetch suppliers');
    }
  }

  @override
  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> data) async {
    final res = await _httpHelper.post(
      ApiEndpoints.librarySuppliers,
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to create supplier');
    }
  }

  @override
  Future<Map<String, dynamic>> updateSupplier(String id, Map<String, dynamic> data) async {
    final res = await _httpHelper.put(
      '${ApiEndpoints.librarySuppliers}/$id',
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to update supplier');
    }
  }

  @override
  Future<bool> deleteSupplier(String id) async {
    final res = await _httpHelper.delete('${ApiEndpoints.librarySuppliers}/$id');
    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to delete supplier');
    }
  }

  // Phase 3: Acquisitions / Purchase Orders
  @override
  Future<List<LibraryPurchaseOrderModel>> getPurchaseOrders({
    String? status,
    String? supplierId,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    if (status != null && status != 'ALL') queryParams['status'] = status;
    if (supplierId != null && supplierId.isNotEmpty) queryParams['supplierId'] = supplierId;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final uri = Uri.parse(ApiEndpoints.libraryAcquisitions)
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams)
        .toString();

    final res = await _httpHelper.get(uri);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final list = (data['purchaseOrders'] as List?) ?? [];
      return list
          .map((po) => LibraryPurchaseOrderModel.fromJson(po as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(res.error ?? 'Failed to fetch purchase orders');
    }
  }

  @override
  Future<Map<String, dynamic>> createPurchaseOrder(Map<String, dynamic> data) async {
    final res = await _httpHelper.post(
      ApiEndpoints.libraryAcquisitions,
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to create purchase order');
    }
  }

  @override
  Future<Map<String, dynamic>> updatePurchaseOrder(String id, Map<String, dynamic> data) async {
    final res = await _httpHelper.put(
      '${ApiEndpoints.libraryAcquisitions}/$id',
      data: data,
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to update purchase order');
    }
  }

  @override
  Future<Map<String, dynamic>> receivePurchaseOrder(
    String poId, {
    String? receivedDate,
    String? invoiceNumber,
  }) async {
    final res = await _httpHelper.post(
      '${ApiEndpoints.libraryAcquisitions}/$poId/receive',
      data: {
        'received_date': ?receivedDate,
        'invoice_number': ?invoiceNumber,
      },
    );

    if (res.isSuccess) {
      return res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : {'success': true};
    } else {
      throw Exception(res.error ?? 'Failed to receive purchase order');
    }
  }

  @override
  Future<bool> deletePurchaseOrder(String poId) async {
    final res = await _httpHelper.delete('${ApiEndpoints.libraryAcquisitions}/$poId');
    if (res.isSuccess) {
      return true;
    } else {
      throw Exception(res.error ?? 'Failed to delete purchase order');
    }
  }

  // Phase 3: Analytics & Deep Intelligence
  @override
  Future<LibraryAnalyticsOverviewModel> getAnalyticsOverview() async {
    final res = await _httpHelper.get(ApiEndpoints.libraryAnalyticsOverview);

    if (res.isSuccess && res.data != null) {
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};
      final analyticsData = data['analytics'] as Map<String, dynamic>? ?? {};
      return LibraryAnalyticsOverviewModel.fromJson(analyticsData);
    } else {
      throw Exception(res.error ?? 'Failed to fetch library analytics');
    }
  }
}
