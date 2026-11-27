import '../model/library_analytics_model.dart';
import '../model/library_book_copy_model.dart';
import '../model/library_member_model.dart';
import '../model/library_purchase_order_model.dart';
import '../model/library_reservation_model.dart';
import '../model/library_settings_model.dart';
import '../model/library_supplier_model.dart';

abstract class LibraryRepo {
  Future<Map<String, dynamic>> getCatalog({
    String? search,
    String? category,
    bool availableOnly = false,
  });

  Future<Map<String, dynamic>> createBook(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateBook(String id, Map<String, dynamic> data);

  Future<bool> deleteBook(String id);

  Future<Map<String, dynamic>> getMyBooks();

  Future<Map<String, dynamic>> getTransactions({
    String? search,
    String? status,
  });

  Future<Map<String, dynamic>> issueBook({
    String? bookId,
    List<String>? bookIds,
    String? barcode,
    List<String>? barcodes,
    required String membershipId,
    String? customDueDate,
    String? remarks,
  });

  Future<Map<String, dynamic>> returnBook({
    required String transactionId,
    String returnCondition = 'GOOD',
    bool collectFineNow = false,
    bool waiveFine = false,
    String? waiveReason,
  });

  Future<Map<String, dynamic>> renewBook(
    String transactionId, {
    String? customDueDate,
  });

  Future<Map<String, dynamic>> markBookLost(
    String transactionId, {
    double? fineAmount,
    String? remarks,
  });

  Future<List<LibraryMemberModel>> searchMembers(String query, {String? role});

  Future<Map<String, dynamic>> getFines({String? status});

  Future<bool> collectFine(
    String transactionId, {
    required double amount,
    String? remarks,
  });

  Future<bool> waiveFine(
    String transactionId, {
    required String reason,
  });

  Future<LibrarySettingsModel> getSettings();

  Future<bool> updateSettings(Map<String, dynamic> settings);

  Future<Map<String, dynamic>> sendReminders({
    String? transactionId,
    bool sendToAllOverdue = false,
  });

  Future<List<LibraryBookCopyModel>> getBookCopies(String bookId);

  Future<Map<String, dynamic>> addBookCopies(
    String bookId, {
    int count = 1,
    String? rackNumber,
    String? shelfLocation,
    String? condition,
    double? price,
    String? supplierName,
    String? remarks,
  });

  Future<Map<String, dynamic>> updateCopy(
    String copyId,
    Map<String, dynamic> data,
  );

  Future<bool> deleteCopy(String copyId);

  Future<List<LibraryReservationModel>> getReservations({
    String? status,
    String? bookId,
    bool myOnly = false,
  });

  Future<Map<String, dynamic>> createReservation({
    required String bookId,
    String? membershipId,
    String? notes,
  });

  Future<Map<String, dynamic>> updateReservation(
    String reservationId, {
    required String action,
    String? reason,
  });

  Future<bool> deleteReservation(String reservationId);

  Future<Map<String, dynamic>> recordFinePayment({
    required String transactionId,
    required double amount,
    String paymentMethod = 'CASH',
    String? remarks,
  });

  // Phase 3: Suppliers & Vendors
  Future<List<LibrarySupplierModel>> getSuppliers({String? search, String? status});
  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateSupplier(String id, Map<String, dynamic> data);
  Future<bool> deleteSupplier(String id);

  // Phase 3: Acquisitions / Purchase Orders
  Future<List<LibraryPurchaseOrderModel>> getPurchaseOrders({
    String? status,
    String? supplierId,
    String? search,
  });
  Future<Map<String, dynamic>> createPurchaseOrder(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updatePurchaseOrder(String id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> receivePurchaseOrder(
    String poId, {
    String? receivedDate,
    String? invoiceNumber,
  });
  Future<bool> deletePurchaseOrder(String poId);

  // Phase 3: Analytics & Deep Intelligence
  Future<LibraryAnalyticsOverviewModel> getAnalyticsOverview();
}
