import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/features/library/model/library_analytics_model.dart';
import 'package:sikshya_nexa/features/library/model/library_book_copy_model.dart';
import 'package:sikshya_nexa/features/library/model/library_book_model.dart';
import 'package:sikshya_nexa/features/library/model/library_member_model.dart';
import 'package:sikshya_nexa/features/library/model/library_purchase_order_model.dart';
import 'package:sikshya_nexa/features/library/model/library_reservation_model.dart';
import 'package:sikshya_nexa/features/library/model/library_settings_model.dart';
import 'package:sikshya_nexa/features/library/model/library_supplier_model.dart';
import 'package:sikshya_nexa/features/library/model/library_transaction_model.dart';
import 'package:sikshya_nexa/features/library/provider/library_provider.dart';
import 'package:sikshya_nexa/features/library/repo/library_repo.dart';

class MockLibraryRepo implements LibraryRepo {
  List<LibraryBookModel> mockBooks = [
    const LibraryBookModel(
      id: 'book_1',
      title: 'Clean Architecture',
      author: 'Robert C. Martin',
      isbn: '9780134494166',
      barcode: 'LIB-001',
      category: 'Computer Science',
      rackNumber: 'Rack A-1',
      totalCopies: 5,
      availableCopies: 3,
    ),
    const LibraryBookModel(
      id: 'book_2',
      title: 'Introduction to Algorithms',
      author: 'Thomas H. Cormen',
      isbn: '9780262033848',
      barcode: 'LIB-002',
      category: 'Mathematics',
      rackNumber: 'Rack M-2',
      totalCopies: 3,
      availableCopies: 0,
    ),
  ];

  List<LibraryTransactionModel> mockActiveLoans = [
    const LibraryTransactionModel(
      id: 'loan_1',
      bookId: 'book_1',
      bookTitle: 'Clean Architecture',
      bookAuthor: 'Robert C. Martin',
      issueDate: '2026-08-10',
      dueDate: '2026-08-24',
      status: 'ISSUED',
      daysRemaining: 1,
      isOverdue: false,
    ),
    const LibraryTransactionModel(
      id: 'loan_2',
      bookId: 'book_2',
      bookTitle: 'Introduction to Algorithms',
      bookAuthor: 'Thomas H. Cormen',
      issueDate: '2026-08-01',
      dueDate: '2026-08-15',
      status: 'ISSUED',
      isOverdue: true,
      daysOverdue: 8,
      computedFine: 40.0,
    ),
  ];

  List<LibraryTransactionModel> mockPastLoans = [
    const LibraryTransactionModel(
      id: 'loan_past_1',
      bookId: 'book_3',
      bookTitle: 'Flutter for Beginners',
      issueDate: '2026-07-01',
      dueDate: '2026-07-15',
      returnedDate: '2026-07-14',
      status: 'RETURNED',
    ),
  ];

  @override
  Future<Map<String, dynamic>> getCatalog({
    String? search,
    String? category,
    bool availableOnly = false,
  }) async {
    var list = mockBooks;
    if (availableOnly) {
      list = list.where((b) => b.isInStock).toList();
    }
    return {
      'books': list,
      'categories': ['Computer Science', 'Mathematics'],
    };
  }

  @override
  Future<Map<String, dynamic>> getMyBooks() async {
    return {
      'activeLoans': mockActiveLoans,
      'pastLoans': mockPastLoans,
      'summary': const LibrarySummaryModel(
        activeCount: 2,
        pastCount: 1,
        overdueCount: 1,
        totalUnpaidFine: 40.0,
        fineRatePerDay: 5.0,
        isStaff: false,
      ),
    };
  }

  @override
  Future<Map<String, dynamic>> getTransactions({
    String? search,
    String? status,
  }) async {
    return {
      'transactions': [...mockActiveLoans, ...mockPastLoans],
      'summary': {'total_issued': 2, 'total_overdue': 1},
    };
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
    final count = bookIds?.length ?? (bookId != null ? 1 : 1);
    return {'success': true, 'message': '$count book(s) issued'};
  }

  @override
  Future<Map<String, dynamic>> returnBook({
    required String transactionId,
    String returnCondition = 'GOOD',
    bool collectFineNow = false,
    bool waiveFine = false,
    String? waiveReason,
  }) async {
    return {'success': true, 'message': 'Book returned'};
  }

  @override
  Future<Map<String, dynamic>> createBook(Map<String, dynamic> data) async {
    return {'success': true};
  }

  @override
  Future<Map<String, dynamic>> updateBook(
      String id, Map<String, dynamic> data) async {
    return {'success': true};
  }

  @override
  Future<bool> deleteBook(String id) async {
    return true;
  }

  @override
  Future<Map<String, dynamic>> renewBook(String transactionId,
      {String? customDueDate}) async {
    return {'success': true};
  }

  @override
  Future<Map<String, dynamic>> markBookLost(String transactionId,
      {double? fineAmount, String? remarks}) async {
    return {'success': true};
  }

  @override
  Future<List<LibraryMemberModel>> searchMembers(String query,
      {String? role}) async {
    return [
      const LibraryMemberModel(
        membershipId: 'mem_1',
        userId: 'u_1',
        fullName: 'Aarav Sharma',
        roleCode: 'STUDENT',
        roleName: 'Student',
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> getFines({String? status}) async {
    return {'fines': [], 'summary': {}};
  }

  @override
  Future<bool> collectFine(String transactionId,
      {required double amount, String? remarks}) async {
    return true;
  }

  @override
  Future<bool> waiveFine(String transactionId,
      {required String reason}) async {
    return true;
  }

  @override
  Future<LibrarySettingsModel> getSettings() async {
    return const LibrarySettingsModel();
  }

  @override
  Future<bool> updateSettings(Map<String, dynamic> settings) async {
    return true;
  }

  @override
  Future<Map<String, dynamic>> sendReminders(
      {String? transactionId, bool sendToAllOverdue = false}) async {
    return {'success': true};
  }

  @override
  Future<List<LibraryBookCopyModel>> getBookCopies(String bookId) async {
    return [
      const LibraryBookCopyModel(
        id: 'copy_1',
        bookId: 'book_1',
        copyNumber: 1,
        accessionNumber: 'ACC-001-C01',
        barcode: 'LIB-001-C01',
        price: 500,
        condition: 'GOOD',
        status: 'AVAILABLE',
      ),
      const LibraryBookCopyModel(
        id: 'copy_2',
        bookId: 'book_1',
        copyNumber: 2,
        accessionNumber: 'ACC-001-C02',
        barcode: 'LIB-001-C02',
        price: 500,
        condition: 'GOOD',
        status: 'ISSUED',
        borrowerName: 'Manish Sharma',
      ),
    ];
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
    return {'success': true, 'message': 'Added $count copies'};
  }

  @override
  Future<Map<String, dynamic>> updateCopy(
    String copyId,
    Map<String, dynamic> data,
  ) async {
    return {'success': true, 'message': 'Copy updated'};
  }

  @override
  Future<bool> deleteCopy(String copyId) async {
    return true;
  }

  @override
  Future<List<LibraryReservationModel>> getReservations({
    String? status,
    String? bookId,
    bool myOnly = false,
  }) async {
    return [
      const LibraryReservationModel(
        id: 'res_1',
        bookId: 'book_2',
        membershipId: 'mem_1',
        priorityOrder: 1,
        reservationDate: '2026-08-25',
        status: 'AVAILABLE_FOR_PICKUP',
        holdExpiresAt: '2026-08-27T12:00:00Z',
        bookTitle: 'Introduction to Algorithms',
        borrowerName: 'Suman Shrestha',
        className: '10',
        sectionName: 'A',
      ),
      const LibraryReservationModel(
        id: 'res_2',
        bookId: 'book_2',
        membershipId: 'mem_2',
        priorityOrder: 2,
        reservationDate: '2026-08-26',
        status: 'PENDING',
        bookTitle: 'Introduction to Algorithms',
        borrowerName: 'Pooja Thapa',
        className: '10',
        sectionName: 'B',
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> createReservation({
    required String bookId,
    String? membershipId,
    String? notes,
  }) async {
    return {
      'success': true,
      'message': 'Reservation placed successfully! You are #1 in the queue.',
    };
  }

  @override
  Future<Map<String, dynamic>> updateReservation(
    String reservationId, {
    required String action,
    String? reason,
  }) async {
    return {'success': true, 'message': 'Reservation $action successful'};
  }

  @override
  Future<bool> deleteReservation(String reservationId) async {
    return true;
  }

  @override
  Future<Map<String, dynamic>> recordFinePayment({
    required String transactionId,
    required double amount,
    String paymentMethod = 'CASH',
    String? remarks,
  }) async {
    return {
      'success': true,
      'message': 'Fine payment recorded!',
      'receipt': {
        'receipt_number': 'REC-LIB-2026-0001',
        'institution_name': 'NexaEdu Academy',
        'borrower_name': 'Suman Shrestha',
        'borrower_type': 'Student',
        'book_title': 'Introduction to Algorithms',
        'amount_paid': amount,
        'payment_method': paymentMethod,
        'date': '2026-08-26T12:00:00Z',
      },
    };
  }

  // Phase 3 Mock Implementations
  @override
  Future<List<LibrarySupplierModel>> getSuppliers({String? search, String? status}) async {
    return [
      const LibrarySupplierModel(
        id: 'sup_1',
        name: 'Himalayan Book Distributors',
        contactPerson: 'Ramesh Sharma',
        phone: '9841234567',
        email: 'info@himalayanbooks.com',
        totalOrders: 3,
        totalSpend: 15400.0,
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> data) async {
    return {'success': true, 'message': 'Supplier created successfully'};
  }

  @override
  Future<Map<String, dynamic>> updateSupplier(String id, Map<String, dynamic> data) async {
    return {'success': true, 'message': 'Supplier updated successfully'};
  }

  @override
  Future<bool> deleteSupplier(String id) async {
    return true;
  }

  @override
  Future<List<LibraryPurchaseOrderModel>> getPurchaseOrders({
    String? status,
    String? supplierId,
    String? search,
  }) async {
    return [
      const LibraryPurchaseOrderModel(
        id: 'po_1',
        poNumber: 'PO-LIB-2026-0001',
        supplierId: 'sup_1',
        supplierName: 'Himalayan Book Distributors',
        orderDate: '2026-08-26',
        status: 'ORDERED',
        totalAmount: 2500.0,
        totalTitlesCount: 1,
        totalBooksOrdered: 5,
        totalBooksReceived: 0,
        items: [
          LibraryPOItemModel(
            id: 'poi_1',
            poId: 'po_1',
            title: 'Clean Architecture',
            quantityOrdered: 5,
            unitPrice: 500.0,
            totalPrice: 2500.0,
          ),
        ],
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> createPurchaseOrder(Map<String, dynamic> data) async {
    return {'success': true, 'message': 'Purchase order created successfully'};
  }

  @override
  Future<Map<String, dynamic>> updatePurchaseOrder(String id, Map<String, dynamic> data) async {
    return {'success': true, 'message': 'Purchase order updated'};
  }

  @override
  Future<Map<String, dynamic>> receivePurchaseOrder(
    String poId, {
    String? receivedDate,
    String? invoiceNumber,
  }) async {
    return {
      'success': true,
      'message': 'Purchase Order #PO-LIB-2026-0001 received & 5 physical copies auto-accessioned!',
    };
  }

  @override
  Future<bool> deletePurchaseOrder(String poId) async {
    return true;
  }

  @override
  Future<LibraryAnalyticsOverviewModel> getAnalyticsOverview() async {
    return const LibraryAnalyticsOverviewModel(
      inventory: LibraryInventoryAnalyticsModel(
        totalTitles: 120,
        totalPhysicalCopies: 450,
        totalInventoryValuation: 225000.0,
        availableCopies: 380,
        issuedCopies: 65,
        reservedCopies: 5,
      ),
      circulation: LibraryCirculationAnalyticsModel(
        activeLoansCount: 65,
        overdueLoansCount: 8,
        returnedLoansCount: 310,
        totalFinesCollected: 1250.0,
        totalFinesUnpaid: 420.0,
      ),
      topBooks: [
        LibraryTopBookModel(
          id: 'b_1',
          title: 'Clean Architecture',
          timesBorrowed: 42,
        ),
      ],
      topBorrowers: [
        LibraryTopBorrowerModel(
          userId: 'u_1',
          fullName: 'Suman Shrestha',
          roleName: 'STUDENT',
          totalBooksBorrowed: 15,
          currentActiveLoans: 2,
        ),
      ],
    );
  }
}

void main() {
  group('Library Model Tests', () {
    test('LibraryBookModel parses from JSON correctly', () {
      final json = {
        'id': 'b_123',
        'title': 'Design Patterns',
        'author': 'Gang of Four',
        'isbn': '9780201633610',
        'barcode': 'BC-999',
        'category': 'Software Engineering',
        'rack_number': 'Rack S-4',
        'total_copies': 4,
        'available_copies': 2,
        'price': 450.0,
      };

      final book = LibraryBookModel.fromJson(json);
      expect(book.id, 'b_123');
      expect(book.title, 'Design Patterns');
      expect(book.author, 'Gang of Four');
      expect(book.isInStock, true);
      expect(book.rackNumber, 'Rack S-4');
      expect(book.totalCopies, 4);
      expect(book.availableCopies, 2);
    });

    test('LibraryTransactionModel and LibrarySummaryModel parse correctly', () {
      final transJson = {
        'id': 'tr_1',
        'book_id': 'b_123',
        'book_title': 'Design Patterns',
        'issue_date': '2026-08-01',
        'due_date': '2026-08-15',
        'status': 'ISSUED',
        'is_overdue': true,
        'days_overdue': 8,
        'computed_fine': 40.0,
        'fine_status': 'UNPAID',
      };

      final transaction = LibraryTransactionModel.fromJson(transJson);
      expect(transaction.id, 'tr_1');
      expect(transaction.isOverdue, true);
      expect(transaction.daysOverdue, 8);
      expect(transaction.computedFine, 40.0);
      expect(transaction.fineStatus, 'UNPAID');

      final summaryJson = {
        'activeCount': 3,
        'pastCount': 10,
        'overdueCount': 1,
        'totalUnpaidFine': 40.0,
        'fineRatePerDay': 5.0,
        'isStaff': true,
      };

      final summary = LibrarySummaryModel.fromJson(summaryJson);
      expect(summary.activeCount, 3);
      expect(summary.overdueCount, 1);
      expect(summary.totalUnpaidFine, 40.0);
      expect(summary.isStaff, true);
    });
  });

  group('LibraryProvider State & Logic Tests', () {
    late MockLibraryRepo mockRepo;
    late LibraryProvider provider;

    setUp(() {
      mockRepo = MockLibraryRepo();
      provider = LibraryProvider(repo: mockRepo);
    });

    test('fetchCatalog loads books and categories, filteredCatalog filters properly', () async {
      await provider.fetchCatalog();
      expect(provider.catalog.length, 2);
      expect(provider.categories.length, 2);

      // Filter by category
      provider.setSelectedCategory('Computer Science');
      expect(provider.filteredCatalog.length, 1);
      expect(provider.filteredCatalog.first.title, 'Clean Architecture');

      // Filter by search query
      provider.setSelectedCategory('ALL');
      provider.setSearchQuery('Algorithms');
      expect(provider.filteredCatalog.length, 1);
      expect(provider.filteredCatalog.first.title, 'Introduction to Algorithms');

      // Search by rack number
      provider.setSearchQuery('Rack A-1');
      expect(provider.filteredCatalog.length, 1);
      expect(provider.filteredCatalog.first.title, 'Clean Architecture');
    });

    test('fetchMyBooks populates active and past loans', () async {
      await provider.fetchMyBooks();
      expect(provider.activeLoans.length, 2);
      expect(provider.pastLoans.length, 1);
      expect(provider.summary.overdueCount, 1);
      expect(provider.summary.totalUnpaidFine, 40.0);
    });

    test('issueBook and returnBook execute without error and refresh data', () async {
      final issueSuccess = await provider.issueBook(
        bookId: 'book_1',
        membershipId: 'mem_1',
      );
      expect(issueSuccess, true);

      // Test batch multi-book issue (e.g. 3 books at once)
      final batchIssueSuccess = await provider.issueBook(
        bookIds: ['book_1', 'book_2', 'book_3'],
        membershipId: 'mem_1',
      );
      expect(batchIssueSuccess, true);

      final returnSuccess = await provider.returnBook(
        transactionId: 'loan_1',
      );
      expect(returnSuccess, true);
    });

    test('fetchBookCopies, addBookCopies, updateCopyCondition, deleteCopy work properly', () async {
      await provider.fetchBookCopies('book_1');
      expect(provider.selectedBookCopies.length, 2);
      expect(provider.selectedBookCopies.first.copyNumber, 1);
      expect(provider.selectedBookCopies.first.isAvailable, true);
      expect(provider.selectedBookCopies[1].isIssued, true);
      expect(provider.selectedBookCopies[1].borrowerName, 'Manish Sharma');

      final addSuccess = await provider.addBookCopies('book_1', count: 2);
      expect(addSuccess, true);

      final updateSuccess = await provider.updateCopyCondition(
        'copy_1',
        'book_1',
        condition: 'DAMAGED',
      );
      expect(updateSuccess, true);

      final deleteSuccess = await provider.deleteCopy('copy_1', 'book_1');
      expect(deleteSuccess, true);
    });

    test('Reservations, Controlled Renewals, and Fine Receipts work seamlessly in Phase 2', () async {
      // 1. Fetch Reservations
      await provider.fetchReservations();
      expect(provider.reservations.length, 2);
      expect(provider.reservations.first.isReadyForPickup, true);
      expect(provider.reservations.first.borrowerName, 'Suman Shrestha');
      expect(provider.reservations[1].isPending, true);
      expect(provider.reservations[1].priorityOrder, 2);

      // 2. Place a reservation hold
      final reserveSuccess = await provider.reserveBook('book_2', notes: 'Need for exam preparation');
      expect(reserveSuccess, true);

      // 3. Fulfill reservation
      final fulfillSuccess = await provider.fulfillReservation('res_1');
      expect(fulfillSuccess, true);

      // 4. Cancel reservation
      final cancelSuccess = await provider.cancelReservation('res_2', reason: 'User requested');
      expect(cancelSuccess, true);

      // 5. Renew loan with anti-hoarding rules
      final renewSuccess = await provider.renewBook('loan_1');
      expect(renewSuccess, true);

      // 6. Record fine payment and generate official receipt
      final receipt = await provider.recordFinePayment(
        'loan_2',
        amount: 40.0,
        paymentMethod: 'CASH',
        remarks: 'Collected at counter',
      );
      expect(receipt, isNotNull);
      expect(receipt!['receipt_number'], 'REC-LIB-2026-0001');
      expect(receipt['amount_paid'], 40.0);
      expect(receipt['payment_method'], 'CASH');
    });

    test('Phase 3: Suppliers, Purchase Orders, 1-Click Auto-Accessioning, and Analytics Overview work seamlessly', () async {
      final mockRepo = MockLibraryRepo();
      final provider = LibraryProvider(repo: mockRepo);

      // 1. Fetch & Create Suppliers
      await provider.fetchSuppliers();
      expect(provider.suppliers.length, 1);
      expect(provider.suppliers.first.name, 'Himalayan Book Distributors');
      expect(provider.suppliers.first.totalSpend, 15400.0);

      final createSupSuccess = await provider.createSupplier({
        'name': 'Nepal Book Depot',
        'phone': '9801234567',
      });
      expect(createSupSuccess, true);

      // 2. Fetch & Create Purchase Orders
      await provider.fetchPurchaseOrders();
      expect(provider.purchaseOrders.length, 1);
      final po = provider.purchaseOrders.first;
      expect(po.poNumber, 'PO-LIB-2026-0001');
      expect(po.totalAmount, 2500.0);
      expect(po.items.length, 1);
      expect(po.items.first.title, 'Clean Architecture');
      expect(po.items.first.quantityOrdered, 5);

      final createPoSuccess = await provider.createPurchaseOrder({
        'supplier_id': 'sup_1',
        'items': [
          {'title': 'Refactoring', 'quantity_ordered': 3, 'unit_price': 600.0}
        ],
      });
      expect(createPoSuccess, true);

      // 3. 1-Click Receive & Auto-Accessioning
      final receiveSuccess = await provider.receivePurchaseOrder('po_1');
      expect(receiveSuccess, true);

      // 4. Analytics & Deep Intelligence
      await provider.fetchAnalyticsOverview();
      expect(provider.analytics, isNotNull);
      expect(provider.analytics!.inventory.totalInventoryValuation, 225000.0);
      expect(provider.analytics!.inventory.totalTitles, 120);
      expect(provider.analytics!.circulation.activeLoansCount, 65);
      expect(provider.analytics!.topBooks.length, 1);
      expect(provider.analytics!.topBooks.first.timesBorrowed, 42);
      expect(provider.analytics!.topBorrowers.length, 1);
      expect(provider.analytics!.topBorrowers.first.fullName, 'Suman Shrestha');
    });
  });
}
