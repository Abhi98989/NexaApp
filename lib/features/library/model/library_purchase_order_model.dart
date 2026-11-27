class LibraryPOItemModel {
  final String id;
  final String poId;
  final String? bookId;
  final String title;
  final String? author;
  final String? isbn;
  final String? category;
  final String? edition;
  final String? publisher;
  final int quantityOrdered;
  final int quantityReceived;
  final double unitPrice;
  final double totalPrice;
  final String? rackNumber;
  final String? shelfLocation;
  final String status;

  const LibraryPOItemModel({
    required this.id,
    required this.poId,
    this.bookId,
    required this.title,
    this.author,
    this.isbn,
    this.category,
    this.edition,
    this.publisher,
    required this.quantityOrdered,
    this.quantityReceived = 0,
    required this.unitPrice,
    required this.totalPrice,
    this.rackNumber,
    this.shelfLocation,
    this.status = 'PENDING',
  });

  bool get isReceived => status.toUpperCase() == 'RECEIVED' || quantityReceived >= quantityOrdered;

  factory LibraryPOItemModel.fromJson(Map<String, dynamic> json) {
    return LibraryPOItemModel(
      id: json['id'] as String? ?? '',
      poId: json['po_id'] as String? ?? '',
      bookId: json['book_id'] as String?,
      title: json['title'] as String? ?? '',
      author: json['author'] as String?,
      isbn: json['isbn'] as String?,
      category: json['category'] as String?,
      edition: json['edition'] as String?,
      publisher: json['publisher'] as String?,
      quantityOrdered: (json['quantity_ordered'] as num?)?.toInt() ?? 1,
      quantityReceived: (json['quantity_received'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      rackNumber: json['rack_number'] as String?,
      shelfLocation: json['shelf_location'] as String?,
      status: json['status'] as String? ?? 'PENDING',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'edition': edition,
      'publisher': publisher,
      'quantity_ordered': quantityOrdered,
      'quantity_received': quantityReceived,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'rack_number': rackNumber,
      'shelf_location': shelfLocation,
      'status': status,
    };
  }
}

class LibraryPurchaseOrderModel {
  final String id;
  final String institutionId;
  final String poNumber;
  final String? supplierId;
  final String? supplierName;
  final String? supplierPhone;
  final String? supplierEmail;
  final String orderDate;
  final String? expectedDeliveryDate;
  final String? receivedDate;
  final String status;
  final double totalAmount;
  final String? invoiceNumber;
  final String? invoiceFileUrl;
  final String paymentStatus;
  final String? remarks;
  final int totalTitlesCount;
  final int totalBooksOrdered;
  final int totalBooksReceived;
  final List<LibraryPOItemModel> items;
  final String? createdAt;

  const LibraryPurchaseOrderModel({
    required this.id,
    this.institutionId = '',
    required this.poNumber,
    this.supplierId,
    this.supplierName,
    this.supplierPhone,
    this.supplierEmail,
    required this.orderDate,
    this.expectedDeliveryDate,
    this.receivedDate,
    this.status = 'ORDERED',
    this.totalAmount = 0.0,
    this.invoiceNumber,
    this.invoiceFileUrl,
    this.paymentStatus = 'UNPAID',
    this.remarks,
    this.totalTitlesCount = 0,
    this.totalBooksOrdered = 0,
    this.totalBooksReceived = 0,
    this.items = const [],
    this.createdAt,
  });

  bool get isReceived => status.toUpperCase() == 'RECEIVED';
  bool get isOrdered => status.toUpperCase() == 'ORDERED';
  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isPartiallyReceived => status.toUpperCase() == 'PARTIALLY_RECEIVED';

  double get fulfillmentRatio =>
      totalBooksOrdered > 0 ? (totalBooksReceived / totalBooksOrdered).clamp(0.0, 1.0) : 0.0;

  factory LibraryPurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List?) ?? [];
    return LibraryPurchaseOrderModel(
      id: json['id'] as String? ?? '',
      institutionId: json['institution_id'] as String? ?? '',
      poNumber: json['po_number'] as String? ?? '',
      supplierId: json['supplier_id'] as String?,
      supplierName: json['supplier_name'] as String?,
      supplierPhone: json['supplier_phone'] as String?,
      supplierEmail: json['supplier_email'] as String?,
      orderDate: json['order_date'] as String? ?? '',
      expectedDeliveryDate: json['expected_delivery_date'] as String?,
      receivedDate: json['received_date'] as String?,
      status: json['status'] as String? ?? 'PENDING',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      invoiceNumber: json['invoice_number'] as String?,
      invoiceFileUrl: json['invoice_file_url'] as String?,
      paymentStatus: json['payment_status'] as String? ?? 'UNPAID',
      remarks: json['remarks'] as String?,
      totalTitlesCount: (json['total_titles_count'] as num?)?.toInt() ?? itemsList.length,
      totalBooksOrdered: (json['total_books_ordered'] as num?)?.toInt() ?? 0,
      totalBooksReceived: (json['total_books_received'] as num?)?.toInt() ?? 0,
      items: itemsList
          .map((item) => LibraryPOItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] as String?,
    );
  }
}
