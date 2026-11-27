import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import '../../provider/library_provider.dart';

class CreatePurchaseOrderSheet extends StatefulWidget {
  const CreatePurchaseOrderSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreatePurchaseOrderSheet(),
    );
  }

  @override
  State<CreatePurchaseOrderSheet> createState() =>
      _CreatePurchaseOrderSheetState();
}

class _POItemRow {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController isbnController = TextEditingController();
  final TextEditingController categoryController = TextEditingController(
    text: 'General',
  );
  final TextEditingController qtyController = TextEditingController(text: '5');
  final TextEditingController priceController = TextEditingController(
    text: '250.00',
  );
  final TextEditingController rackController = TextEditingController();
  final TextEditingController shelfController = TextEditingController();

  void dispose() {
    titleController.dispose();
    authorController.dispose();
    isbnController.dispose();
    categoryController.dispose();
    qtyController.dispose();
    priceController.dispose();
    rackController.dispose();
    shelfController.dispose();
  }
}

class _CreatePurchaseOrderSheetState extends State<CreatePurchaseOrderSheet> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedSupplierId;
  final _invoiceNumberController = TextEditingController();
  final _remarksController = TextEditingController();

  final List<_POItemRow> _itemRows = [_POItemRow()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().fetchSuppliers();
    });
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _remarksController.dispose();
    for (final row in _itemRows) {
      row.dispose();
    }
    super.dispose();
  }

  double get _totalEstimatedAmount {
    double sum = 0;
    for (final row in _itemRows) {
      final qty = int.tryParse(row.qtyController.text.trim()) ?? 0;
      final price = double.tryParse(row.priceController.text.trim()) ?? 0.0;
      sum += (qty * price);
    }
    return sum;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<LibraryProvider>();

    final items = _itemRows.map((row) {
      return {
        'title': row.titleController.text.trim(),
        'author': row.authorController.text.trim(),
        'isbn': row.isbnController.text.trim(),
        'category': row.categoryController.text.trim(),
        'quantity_ordered': int.tryParse(row.qtyController.text.trim()) ?? 1,
        'unit_price': double.tryParse(row.priceController.text.trim()) ?? 0.0,
        'rack_number': row.rackController.text.trim(),
        'shelf_location': row.shelfController.text.trim(),
      };
    }).toList();

    final data = {
      'supplier_id': _selectedSupplierId,
      'invoice_number': _invoiceNumberController.text.trim(),
      'remarks': _remarksController.text.trim(),
      'items': items,
    };

    final ok = await provider.createPurchaseOrder(data);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(
          context,
          'Purchase Order created successfully!',
        );
      } else if (provider.errorMessage != null) {
        AppSnackbar.showError(context, provider.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final suppliers = context.watch<LibraryProvider>().suppliers;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: bottomInset + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Create Purchase Order',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Supplier Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedSupplierId,
                decoration: const InputDecoration(
                  labelText: 'Select Supplier / Publisher',
                  prefixIcon: Icon(Icons.storefront_rounded, size: 20),
                  border: OutlineInputBorder(),
                ),
                items: suppliers.map((s) {
                  return DropdownMenuItem(
                    value: s.id,
                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedSupplierId = val),
              ),
              const SizedBox(height: 12),

              // Invoice Number (optional)
              TextFormField(
                controller: _invoiceNumberController,
                decoration: const InputDecoration(
                  labelText: 'Invoice / Quotation Number (Optional)',
                  prefixIcon: Icon(Icons.receipt_outlined, size: 20),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),

              // Books Line Items Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Book Titles to Acquire',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _itemRows.add(_POItemRow());
                      });
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Title'),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _itemRows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final row = _itemRows[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.deepForest.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Book Details',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            if (_itemRows.length > 1)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  setState(() {
                                    final r = _itemRows.removeAt(index);
                                    r.dispose();
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Title
                        TextFormField(
                          controller: row.titleController,
                          decoration: const InputDecoration(
                            labelText: 'Book Title *',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) =>
                              (val == null || val.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 8),

                        // Author & Category
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: row.authorController,
                                decoration: const InputDecoration(
                                  labelText: 'Author',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: row.categoryController,
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Quantity & Price
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: row.qtyController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Qty *',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (val) =>
                                    (int.tryParse(val ?? '') == null ||
                                        int.parse(val!) <= 0)
                                    ? 'Invalid'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: row.priceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Unit Price (Rs.)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 14),

              // Total Estimate Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepForest.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Estimated PO Total:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      'Rs. ${_totalEstimatedAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Consumer<LibraryProvider>(
                builder: (context, provider, _) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForest,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: provider.actionInProgress ? null : _submit,
                      icon: provider.actionInProgress
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.post_add_rounded, size: 20),
                      label: const Text(
                        'Place Purchase Order',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
