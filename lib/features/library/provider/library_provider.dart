import 'package:flutter/foundation.dart';
import '../model/library_analytics_model.dart';
import '../model/library_book_copy_model.dart';
import '../model/library_book_model.dart';
import '../model/library_member_model.dart';
import '../model/library_purchase_order_model.dart';
import '../model/library_reservation_model.dart';
import '../model/library_settings_model.dart';
import '../model/library_supplier_model.dart';
import '../model/library_transaction_model.dart';
import '../repo/library_repo.dart';
import '../repo/library_repo_impl.dart';

class LibraryProvider extends ChangeNotifier {
  final LibraryRepo _repo;

  LibraryProvider({LibraryRepo? repo}) : _repo = repo ?? LibraryRepoImpl();

  // ---------------------------------------------------------------------------
  // CATALOG STATE
  // ---------------------------------------------------------------------------
  List<LibraryBookModel> _catalog = [];
  List<LibraryBookModel> get catalog => _catalog;

  List<String> _categories = [];
  List<String> get categories => _categories;

  String _selectedCategory = 'ALL';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool _loadingCatalog = false;
  bool get loadingCatalog => _loadingCatalog;

  bool _savingBook = false;
  bool get savingBook => _savingBook;

  // ---------------------------------------------------------------------------
  // PHYSICAL BOOK COPIES STATE
  // ---------------------------------------------------------------------------
  List<LibraryBookCopyModel> _selectedBookCopies = [];
  List<LibraryBookCopyModel> get selectedBookCopies => _selectedBookCopies;

  bool _loadingCopies = false;
  bool get loadingCopies => _loadingCopies;

  bool _savingCopy = false;
  bool get savingCopy => _savingCopy;

  // ---------------------------------------------------------------------------
  // RESERVATIONS & PRIORITY HOLDS STATE
  // ---------------------------------------------------------------------------
  List<LibraryReservationModel> _reservations = [];
  List<LibraryReservationModel> get reservations => _reservations;

  List<LibraryReservationModel> _myReservations = [];
  List<LibraryReservationModel> get myReservations => _myReservations;

  String _reservationStatusFilter = 'ALL';
  String get reservationStatusFilter => _reservationStatusFilter;

  bool _loadingReservations = false;
  bool get loadingReservations => _loadingReservations;

  bool _savingReservation = false;
  bool get savingReservation => _savingReservation;

  List<LibraryReservationModel> get filteredReservations {
    return _reservations.where((r) {
      if (_reservationStatusFilter == 'ALL') return true;
      return r.status == _reservationStatusFilter;
    }).toList();
  }

  void setReservationStatusFilter(String status) {
    _reservationStatusFilter = status;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // PHASE 3: SUPPLIERS, ACQUISITIONS & ANALYTICS STATE
  // ---------------------------------------------------------------------------
  List<LibrarySupplierModel> _suppliers = [];
  List<LibrarySupplierModel> get suppliers => _suppliers;

  bool _loadingSuppliers = false;
  bool get loadingSuppliers => _loadingSuppliers;

  List<LibraryPurchaseOrderModel> _purchaseOrders = [];
  List<LibraryPurchaseOrderModel> get purchaseOrders => _purchaseOrders;

  String _poStatusFilter = 'ALL';
  String get poStatusFilter => _poStatusFilter;

  bool _loadingPOs = false;
  bool get loadingPOs => _loadingPOs;

  LibraryAnalyticsOverviewModel? _analytics;
  LibraryAnalyticsOverviewModel? get analytics => _analytics;

  bool _loadingAnalytics = false;
  bool get loadingAnalytics => _loadingAnalytics;

  List<LibraryPurchaseOrderModel> get filteredPurchaseOrders {
    return _purchaseOrders.where((po) {
      if (_poStatusFilter == 'ALL') return true;
      return po.status == _poStatusFilter;
    }).toList();
  }

  void setPoStatusFilter(String status) {
    _poStatusFilter = status;
    notifyListeners();
  }

  // Filtered Catalog
  List<LibraryBookModel> get filteredCatalog {
    return _catalog.where((book) {
      final matchesCategory = _selectedCategory == 'ALL' ||
          (book.category?.toLowerCase() == _selectedCategory.toLowerCase());
      final matchesSearch = _searchQuery.isEmpty ||
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (book.author?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false) ||
          (book.rackNumber
                  ?.toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ??
              false) ||
          (book.isbn?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false) ||
          (book.barcode?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void setSelectedCategory(String cat) {
    if (_selectedCategory == cat) return;
    _selectedCategory = cat;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // BORROWER LOANS (Student / Teacher View)
  // ---------------------------------------------------------------------------
  List<LibraryTransactionModel> _activeLoans = [];
  List<LibraryTransactionModel> get activeLoans => _activeLoans;

  List<LibraryTransactionModel> _pastLoans = [];
  List<LibraryTransactionModel> get pastLoans => _pastLoans;

  LibrarySummaryModel _summary = const LibrarySummaryModel();
  LibrarySummaryModel get summary => _summary;

  bool _loadingLoans = false;
  bool get loadingLoans => _loadingLoans;

  // ---------------------------------------------------------------------------
  // ADMIN / LIBRARIAN TRANSACTIONS & CIRCULATION STATE
  // ---------------------------------------------------------------------------
  List<LibraryTransactionModel> _adminTransactions = [];
  List<LibraryTransactionModel> get adminTransactions => _adminTransactions;

  String _transactionStatusFilter = 'ALL';
  String get transactionStatusFilter => _transactionStatusFilter;

  String _transactionSearchQuery = '';
  String get transactionSearchQuery => _transactionSearchQuery;

  bool _loadingAdmin = false;
  bool get loadingAdmin => _loadingAdmin;

  bool _actionInProgress = false;
  bool get actionInProgress => _actionInProgress;

  List<LibraryTransactionModel> get filteredAdminTransactions {
    return _adminTransactions.where((t) {
      final matchesStatus = _transactionStatusFilter == 'ALL' ||
          t.status == _transactionStatusFilter ||
          (_transactionStatusFilter == 'OVERDUE' && t.isOverdue && t.status == 'ISSUED');

      final q = _transactionSearchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          t.bookTitle.toLowerCase().contains(q) ||
          (t.borrowerName?.toLowerCase().contains(q) ?? false) ||
          (t.bookBarcode?.toLowerCase().contains(q) ?? false) ||
          (t.bookIsbn?.toLowerCase().contains(q) ?? false) ||
          (t.rackNumber?.toLowerCase().contains(q) ?? false);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  int get totalAdminActiveLoans =>
      _adminTransactions.where((t) => t.status == 'ISSUED').length;

  int get totalAdminOverdueLoans =>
      _adminTransactions.where((t) => t.isOverdue && t.status == 'ISSUED').length;

  double get totalAdminUnpaidFines => _adminTransactions.fold(
      0.0,
      (sum, t) =>
          sum +
          (t.fineStatus == 'UNPAID'
              ? (t.fineAmount > 0 ? t.fineAmount : t.computedFine)
              : 0.0));

  void setTransactionStatusFilter(String status) {
    _transactionStatusFilter = status;
    notifyListeners();
  }

  void setTransactionSearchQuery(String query) {
    _transactionSearchQuery = query;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // MEMBERS / BORROWERS DIRECTORY
  // ---------------------------------------------------------------------------
  List<LibraryMemberModel> _members = [];
  List<LibraryMemberModel> get members => _members;

  bool _loadingMembers = false;
  bool get loadingMembers => _loadingMembers;

  String _memberRoleFilter = 'ALL'; // ALL, STUDENT, STAFF
  String get memberRoleFilter => _memberRoleFilter;

  List<LibraryMemberModel> get filteredMembers {
    if (_memberRoleFilter == 'STUDENT') {
      return _members.where((m) => !m.isStaff).toList();
    }
    if (_memberRoleFilter == 'STAFF') {
      return _members.where((m) => m.isStaff).toList();
    }
    return _members;
  }

  void setMemberRoleFilter(String role) {
    _memberRoleFilter = role;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // SETTINGS & FINES STATE
  // ---------------------------------------------------------------------------
  LibrarySettingsModel _settings = const LibrarySettingsModel();
  LibrarySettingsModel get settings => _settings;

  bool _loadingSettings = false;
  bool get loadingSettings => _loadingSettings;

  bool _savingSettings = false;
  bool get savingSettings => _savingSettings;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  // ---------------------------------------------------------------------------
  // ASYNC ACTIONS
  // ---------------------------------------------------------------------------

  /// Load Catalog
  Future<void> fetchCatalog({bool availableOnly = false, bool silent = false}) async {
    final hasData = _catalog.isNotEmpty;
    if (!silent || !hasData) {
      _loadingCatalog = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final res = await _repo.getCatalog(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory != 'ALL' ? _selectedCategory : null,
        availableOnly: availableOnly,
      );

      _catalog = (res['books'] as List<LibraryBookModel>?) ?? [];
      _categories = (res['categories'] as List<String>?) ?? [];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _catalog = [];
    } finally {
      if (!silent || !hasData) {
        _loadingCatalog = false;
      }
      notifyListeners();
    }
  }

  /// Create Book or Batch of Books
  Future<bool> createBook(Map<String, dynamic> data) async {
    _savingBook = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.createBook(data);
      await fetchCatalog();
      _successMessage = res['message'] as String? ?? 'Book(s) added successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingBook = false;
      notifyListeners();
    }
  }

  /// Update Book
  Future<bool> updateBook(String id, Map<String, dynamic> data) async {
    _savingBook = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.updateBook(id, data);
      await fetchCatalog();
      _successMessage = 'Book updated successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingBook = false;
      notifyListeners();
    }
  }

  /// Delete Book
  Future<bool> deleteBook(String id) async {
    _savingBook = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.deleteBook(id);
      await fetchCatalog();
      _successMessage = 'Book deleted successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingBook = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // PHYSICAL BOOK COPIES ACTIONS
  // ---------------------------------------------------------------------------

  /// Load all physical copies for a book
  Future<void> fetchBookCopies(String bookId) async {
    _loadingCopies = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedBookCopies = await _repo.getBookCopies(bookId);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _selectedBookCopies = [];
    } finally {
      _loadingCopies = false;
      notifyListeners();
    }
  }

  /// Add more physical copies to a book
  Future<bool> addBookCopies(
    String bookId, {
    int count = 1,
    String? rackNumber,
    String? shelfLocation,
    String? condition,
    double? price,
    String? supplierName,
    String? remarks,
  }) async {
    _savingCopy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.addBookCopies(
        bookId,
        count: count,
        rackNumber: rackNumber,
        shelfLocation: shelfLocation,
        condition: condition,
        price: price,
        supplierName: supplierName,
        remarks: remarks,
      );
      await fetchBookCopies(bookId);
      await fetchCatalog();
      _successMessage = res['message'] as String? ?? 'Physical copy/copies added successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingCopy = false;
      notifyListeners();
    }
  }

  /// Update condition or status of a physical copy
  Future<bool> updateCopyCondition(
    String copyId,
    String bookId, {
    required String condition,
    String? status,
    String? rackNumber,
    String? shelfLocation,
    String? remarks,
  }) async {
    _savingCopy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.updateCopy(copyId, {
        'condition': condition,
        'status': ?status,
        'rack_number': ?rackNumber,
        'shelf_location': ?shelfLocation,
        'remarks': ?remarks,
      });
      await fetchBookCopies(bookId);
      await fetchCatalog();
      _successMessage = res['message'] as String? ?? 'Physical copy updated!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingCopy = false;
      notifyListeners();
    }
  }

  /// Delete / withdraw a physical copy
  Future<bool> deleteCopy(String copyId, String bookId) async {
    _savingCopy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.deleteCopy(copyId);
      await fetchBookCopies(bookId);
      await fetchCatalog();
      _successMessage = 'Physical copy withdrawn successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingCopy = false;
      notifyListeners();
    }
  }

  /// Load My Borrowed Books (Student & Teacher)
  Future<void> fetchMyBooks() async {
    _loadingLoans = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getMyBooks();
      _activeLoans =
          (res['activeLoans'] as List<LibraryTransactionModel>?) ?? [];
      _pastLoans = (res['pastLoans'] as List<LibraryTransactionModel>?) ?? [];
      _summary = (res['summary'] as LibrarySummaryModel?) ??
          const LibrarySummaryModel();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _activeLoans = [];
      _pastLoans = [];
    } finally {
      _loadingLoans = false;
      notifyListeners();
    }
  }

  /// Load All Transactions (Librarian / Admin)
  Future<void> fetchAdminTransactions({String? search, String? status}) async {
    _loadingAdmin = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getTransactions(search: search, status: status);
      _adminTransactions =
          (res['transactions'] as List<LibraryTransactionModel>?) ?? [];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _adminTransactions = [];
    } finally {
      _loadingAdmin = false;
      notifyListeners();
    }
  }

  /// Search Members / Borrowers
  Future<void> searchMembers(String query, {String? role}) async {
    _loadingMembers = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _members = await _repo.searchMembers(query, role: role);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _members = [];
    } finally {
      _loadingMembers = false;
      notifyListeners();
    }
  }

  /// Issue Book or Batch of Books (Librarian)
  Future<bool> issueBook({
    String? bookId,
    List<String>? bookIds,
    String? barcode,
    List<String>? barcodes,
    required String membershipId,
    String? customDueDate,
    String? remarks,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.issueBook(
        bookId: bookId,
        bookIds: bookIds,
        barcode: barcode,
        barcodes: barcodes,
        membershipId: membershipId,
        customDueDate: customDueDate,
        remarks: remarks,
      );
      await fetchCatalog();
      await fetchAdminTransactions();
      final count = (bookIds?.length ?? (bookId != null ? 1 : (barcodes?.length ?? 1)));
      _successMessage = res['message'] as String? ??
          (count > 1 ? '$count books issued successfully!' : 'Book issued successfully!');
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Return Book (Librarian)
  Future<bool> returnBook({
    required String transactionId,
    String returnCondition = 'GOOD',
    bool collectFineNow = false,
    bool waiveFine = false,
    String? waiveReason,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.returnBook(
        transactionId: transactionId,
        returnCondition: returnCondition,
        collectFineNow: collectFineNow,
        waiveFine: waiveFine,
        waiveReason: waiveReason,
      );
      await fetchCatalog();
      await fetchAdminTransactions();
      _successMessage = 'Book returned successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Renew Book (Librarian)
  Future<bool> renewBook(
    String transactionId, {
    String? customDueDate,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.renewBook(transactionId, customDueDate: customDueDate);
      await fetchAdminTransactions();
      _successMessage = 'Book loan renewed successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Mark Book as Lost
  Future<bool> markBookLost(
    String transactionId, {
    double? fineAmount,
    String? remarks,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.markBookLost(
        transactionId,
        fineAmount: fineAmount,
        remarks: remarks,
      );
      await fetchCatalog();
      await fetchAdminTransactions();
      _successMessage = 'Book marked as lost.';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Collect Fine
  Future<bool> collectFine(
    String transactionId, {
    required double amount,
    String? remarks,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.collectFine(
        transactionId,
        amount: amount,
        remarks: remarks,
      );
      await fetchAdminTransactions();
      _successMessage = 'Fine collected successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Waive Fine
  Future<bool> waiveFine(
    String transactionId, {
    required String reason,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.waiveFine(transactionId, reason: reason);
      await fetchAdminTransactions();
      _successMessage = 'Fine waived successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  /// Fetch Settings
  Future<void> fetchSettings() async {
    _loadingSettings = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _repo.getSettings();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingSettings = false;
      notifyListeners();
    }
  }

  /// Update Settings
  Future<bool> updateSettings(Map<String, dynamic> newSettings) async {
    _savingSettings = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.updateSettings(newSettings);
      await fetchSettings();
      _successMessage = 'Library settings saved!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingSettings = false;
      notifyListeners();
    }
  }

  /// Send Overdue Reminders
  Future<bool> sendReminders({
    String? transactionId,
    bool sendToAllOverdue = false,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.sendReminders(
        transactionId: transactionId,
        sendToAllOverdue: sendToAllOverdue,
      );
      _successMessage = 'Reminder notifications sent successfully!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // RESERVATIONS ACTIONS
  // ---------------------------------------------------------------------------

  /// Fetch all reservations (Admin / Librarian)
  Future<void> fetchReservations({String? status, String? bookId}) async {
    _loadingReservations = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reservations = await _repo.getReservations(
        status: status ?? _reservationStatusFilter,
        bookId: bookId,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _reservations = [];
    } finally {
      _loadingReservations = false;
      notifyListeners();
    }
  }

  /// Fetch borrower's own reservations
  Future<void> fetchMyReservations() async {
    _loadingReservations = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myReservations = await _repo.getReservations(myOnly: true);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _myReservations = [];
    } finally {
      _loadingReservations = false;
      notifyListeners();
    }
  }

  /// Place reservation hold
  Future<bool> reserveBook(String bookId, {String? membershipId, String? notes}) async {
    _savingReservation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.createReservation(
        bookId: bookId,
        membershipId: membershipId,
        notes: notes,
      );
      _successMessage = res['message'] as String? ?? 'Reservation placed!';
      await fetchCatalog();
      await fetchReservations();
      await fetchMyReservations();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingReservation = false;
      notifyListeners();
    }
  }

  /// Fulfill reservation into issued loan
  Future<bool> fulfillReservation(String reservationId) async {
    _savingReservation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.updateReservation(
        reservationId,
        action: 'FULFILL',
      );
      _successMessage = res['message'] as String? ?? 'Book issued to reserved member!';
      await fetchReservations();
      await fetchAdminTransactions();
      await fetchCatalog();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingReservation = false;
      notifyListeners();
    }
  }

  /// Cancel reservation hold
  Future<bool> cancelReservation(String reservationId, {String? reason}) async {
    _savingReservation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.updateReservation(
        reservationId,
        action: 'CANCEL',
        reason: reason,
      );
      _successMessage = res['message'] as String? ?? 'Reservation cancelled.';
      await fetchReservations();
      await fetchMyReservations();
      await fetchCatalog();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _savingReservation = false;
      notifyListeners();
    }
  }

  /// Record fine payment and generate official receipt
  Future<Map<String, dynamic>?> recordFinePayment(
    String transactionId, {
    required double amount,
    String paymentMethod = 'CASH',
    String? remarks,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.recordFinePayment(
        transactionId: transactionId,
        amount: amount,
        paymentMethod: paymentMethod,
        remarks: remarks,
      );
      _successMessage = res['message'] as String? ?? 'Payment recorded successfully!';
      await fetchAdminTransactions();
      return res['receipt'] as Map<String, dynamic>?;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // PHASE 3: SUPPLIERS ACTIONS
  // ---------------------------------------------------------------------------
  Future<void> fetchSuppliers({String? search, String? status}) async {
    _loadingSuppliers = true;
    notifyListeners();

    try {
      _suppliers = await _repo.getSuppliers(search: search, status: status);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingSuppliers = false;
      notifyListeners();
    }
  }

  Future<bool> createSupplier(Map<String, dynamic> data) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.createSupplier(data);
      _successMessage = res['message'] as String? ?? 'Supplier created successfully';
      await fetchSuppliers();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> updateSupplier(String id, Map<String, dynamic> data) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.updateSupplier(id, data);
      _successMessage = res['message'] as String? ?? 'Supplier updated successfully';
      await fetchSuppliers();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSupplier(String id) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ok = await _repo.deleteSupplier(id);
      if (ok) {
        _successMessage = 'Supplier deleted';
        await fetchSuppliers();
      }
      return ok;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // PHASE 3: ACQUISITIONS & PURCHASE ORDERS ACTIONS
  // ---------------------------------------------------------------------------
  Future<void> fetchPurchaseOrders({
    String? status,
    String? supplierId,
    String? search,
  }) async {
    _loadingPOs = true;
    notifyListeners();

    try {
      _purchaseOrders = await _repo.getPurchaseOrders(
        status: status,
        supplierId: supplierId,
        search: search,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingPOs = false;
      notifyListeners();
    }
  }

  Future<bool> createPurchaseOrder(Map<String, dynamic> data) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.createPurchaseOrder(data);
      _successMessage = res['message'] as String? ?? 'Purchase order created successfully';
      await fetchPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> updatePurchaseOrder(String id, Map<String, dynamic> data) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.updatePurchaseOrder(id, data);
      _successMessage = res['message'] as String? ?? 'Purchase order updated';
      await fetchPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> receivePurchaseOrder(
    String poId, {
    String? receivedDate,
    String? invoiceNumber,
  }) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.receivePurchaseOrder(
        poId,
        receivedDate: receivedDate,
        invoiceNumber: invoiceNumber,
      );
      _successMessage = res['message'] as String? ?? 'Purchase order received & auto-accessioned!';
      await fetchPurchaseOrders();
      await fetchCatalog();
      await fetchReservations();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> deletePurchaseOrder(String poId) async {
    _actionInProgress = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ok = await _repo.deletePurchaseOrder(poId);
      if (ok) {
        _successMessage = 'Purchase order deleted';
        await fetchPurchaseOrders();
      }
      return ok;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _actionInProgress = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // PHASE 3: ANALYTICS & DEEP INTELLIGENCE ACTIONS
  // ---------------------------------------------------------------------------
  Future<void> fetchAnalyticsOverview() async {
    _loadingAnalytics = true;
    notifyListeners();

    try {
      _analytics = await _repo.getAnalyticsOverview();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingAnalytics = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
