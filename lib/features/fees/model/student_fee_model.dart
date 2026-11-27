class InvoiceItem {
  final String invoiceId;
  final String headName;
  final double amount;

  const InvoiceItem({
    required this.invoiceId,
    required this.headName,
    required this.amount,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      invoiceId: json['invoice_id']?.toString() ?? '',
      headName: json['head_name']?.toString() ?? 'Fee Item',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class FeeInvoice {
  final String id;
  final String invoiceNumber;
  final double subtotal;
  final double scholarshipAmount;
  final double concessionAmount;
  final double extraCharges;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String dueDate;
  final String status;
  final String createdAt;
  final String feeType;
  final List<InvoiceItem> items;

  const FeeInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.subtotal,
    required this.scholarshipAmount,
    required this.concessionAmount,
    required this.extraCharges,
    required this.taxAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
    required this.dueDate,
    required this.status,
    required this.createdAt,
    this.feeType = 'Tuition',
    this.items = const [],
  });

  bool get isPaid => status.toLowerCase() == 'paid';
  bool get isUnpaid => status.toLowerCase() == 'unpaid';
  bool get isPartial => status.toLowerCase().contains('partial');

  factory FeeInvoice.fromJson(
    Map<String, dynamic> json, [
    List<InvoiceItem> allItems = const [],
  ]) {
    final invoiceId = json['id']?.toString() ?? '';
    final matchedItems =
        allItems.where((it) => it.invoiceId == invoiceId).toList();

    return FeeInvoice(
      id: invoiceId,
      invoiceNumber: json['invoice_number']?.toString() ?? 'INV-UNKNOWN',
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
      scholarshipAmount:
          double.tryParse(json['scholarship_amount']?.toString() ?? '0') ?? 0.0,
      concessionAmount:
          double.tryParse(json['concession_amount']?.toString() ?? '0') ?? 0.0,
      extraCharges:
          double.tryParse(json['extra_charges']?.toString() ?? '0') ?? 0.0,
      taxAmount: double.tryParse(json['tax_amount']?.toString() ?? '0') ?? 0.0,
      totalAmount:
          double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      paidAmount:
          double.tryParse(json['paid_amount']?.toString() ?? '0') ?? 0.0,
      dueAmount: double.tryParse(json['due_amount']?.toString() ?? '0') ?? 0.0,
      dueDate: json['due_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Unpaid',
      createdAt: json['created_at']?.toString() ?? '',
      feeType: json['fee_type']?.toString() ?? 'Tuition',
      items: matchedItems,
    );
  }
}

class FeePayment {
  final String id;
  final String receiptNumber;
  final double amount;
  final String paymentMethod;
  final String paidAt;
  final String invoiceNumber;
  final String feeType;

  const FeePayment({
    required this.id,
    required this.receiptNumber,
    required this.amount,
    required this.paymentMethod,
    required this.paidAt,
    required this.invoiceNumber,
    this.feeType = 'Tuition',
  });

  factory FeePayment.fromJson(Map<String, dynamic> json) {
    return FeePayment(
      id: json['id']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString() ?? 'REC-UNKNOWN',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      paymentMethod: json['payment_method']?.toString() ?? 'Cash',
      paidAt: json['paid_at']?.toString() ?? '',
      invoiceNumber: json['invoice_number']?.toString() ?? 'General Payment',
      feeType: json['fee_type']?.toString() ?? 'Tuition',
    );
  }
}

class FeeSummary {
  final String feeStructureName;
  final double totalAmount;
  final String scholarshipName;
  final String scholarshipType;
  final double scholarshipValue;
  final double concessionPercentage;
  final double concessionAmount;
  final String concessionType;
  final double totalBilled;
  final double totalPaid;
  final double totalDiscount;
  final double balance;

  const FeeSummary({
    this.feeStructureName = '',
    this.totalAmount = 0.0,
    this.scholarshipName = '',
    this.scholarshipType = '',
    this.scholarshipValue = 0.0,
    this.concessionPercentage = 0.0,
    this.concessionAmount = 0.0,
    this.concessionType = '',
    this.totalBilled = 0.0,
    this.totalPaid = 0.0,
    this.totalDiscount = 0.0,
    this.balance = 0.0,
  });

  bool get hasScholarship =>
      scholarshipName.isNotEmpty || scholarshipValue > 0;
  bool get hasConcession =>
      concessionPercentage > 0 || concessionAmount > 0;

  factory FeeSummary.fromJson(Map<String, dynamic> json) {
    final structureAmount =
        double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0;
    final billed =
        double.tryParse(json['total_billed']?.toString() ?? '0') ?? 0.0;
    final paid =
        double.tryParse(json['total_paid']?.toString() ?? '0') ?? 0.0;
    final discount =
        double.tryParse(json['total_discount']?.toString() ?? '0') ?? 0.0;
    final bal =
        double.tryParse(json['balance']?.toString() ?? '0') ?? 0.0;

    final effectiveBilled = billed > 0 ? billed : structureAmount;
    final effectiveBalance = (billed > 0 || paid > 0) ? bal : (structureAmount - paid);

    return FeeSummary(
      feeStructureName: json['fee_structure_name']?.toString() ?? '',
      totalAmount: structureAmount,
      scholarshipName: json['scholarship_name']?.toString() ?? '',
      scholarshipType: json['scholarship_type']?.toString() ?? '',
      scholarshipValue:
          double.tryParse(json['scholarship_value']?.toString() ?? '0') ?? 0.0,
      concessionPercentage:
          double.tryParse(json['concession_percentage']?.toString() ?? '0') ??
              0.0,
      concessionAmount:
          double.tryParse(json['concession_amount']?.toString() ?? '0') ?? 0.0,
      concessionType: json['concession_type']?.toString() ?? '',
      totalBilled: effectiveBilled,
      totalPaid: paid,
      totalDiscount: discount,
      balance: effectiveBalance,
    );
  }
}

class StudentFeesResponse {
  final FeeSummary summary;
  final List<FeeInvoice> invoices;
  final List<FeePayment> payments;
  final List<InvoiceItem> invoiceItems;

  const StudentFeesResponse({
    required this.summary,
    required this.invoices,
    required this.payments,
    required this.invoiceItems,
  });

  factory StudentFeesResponse.fromJson(Map<String, dynamic> json) {
    final rawSummary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : <String, dynamic>{};
    final rawInvoices = json['invoices'] is List ? json['invoices'] as List : [];
    final rawPayments = json['payments'] is List ? json['payments'] as List : [];
    final rawItems = json['invoiceItems'] is List ? json['invoiceItems'] as List : [];

    final parsedItems = rawItems
        .whereType<Map>()
        .map((it) => InvoiceItem.fromJson(Map<String, dynamic>.from(it)))
        .toList();

    final parsedInvoices = rawInvoices
        .whereType<Map>()
        .map((inv) => FeeInvoice.fromJson(
              Map<String, dynamic>.from(inv),
              parsedItems,
            ))
        .toList();

    final parsedPayments = rawPayments
        .whereType<Map>()
        .map((pay) => FeePayment.fromJson(Map<String, dynamic>.from(pay)))
        .toList();

    return StudentFeesResponse(
      summary: FeeSummary.fromJson(rawSummary),
      invoices: parsedInvoices,
      payments: parsedPayments,
      invoiceItems: parsedItems,
    );
  }
}
