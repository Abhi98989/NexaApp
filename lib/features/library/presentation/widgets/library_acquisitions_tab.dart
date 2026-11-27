import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import '../../model/library_purchase_order_model.dart';
import '../../provider/library_provider.dart';
import 'create_purchase_order_sheet.dart';

class LibraryAcquisitionsTab extends StatefulWidget {
  const LibraryAcquisitionsTab({super.key});

  @override
  State<LibraryAcquisitionsTab> createState() => _LibraryAcquisitionsTabState();
}

class _LibraryAcquisitionsTabState extends State<LibraryAcquisitionsTab> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().fetchPurchaseOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryProvider>(
      builder: (context, provider, _) {
        final pos = provider.filteredPurchaseOrders;

        return Column(
          children: [
            // Top Controls: Status chips and Add Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('ALL', 'All POs', provider),
                          const SizedBox(width: 6),
                          _buildFilterChip('ORDERED', 'Ordered', provider),
                          const SizedBox(width: 6),
                          _buildFilterChip('RECEIVED', 'Received', provider),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => CreatePurchaseOrderSheet.show(context),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: const Text('New PO'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search PO number, supplier, invoice...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            provider.fetchPurchaseOrders();
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                onChanged: (val) {
                  provider.fetchPurchaseOrders(search: val.trim());
                },
              ),
            ),

            const SizedBox(height: 6),

            // Purchase Orders List
            Expanded(
              child: provider.loadingPOs && pos.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.deepForest,
                      ),
                    )
                  : pos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_rounded,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No purchase orders found',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () =>
                                CreatePurchaseOrderSheet.show(context),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Create First Purchase Order'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.deepForest,
                      onRefresh: () => provider.fetchPurchaseOrders(),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: pos.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final po = pos[index];
                          return _buildPOCard(context, po, provider);
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(
    String status,
    String label,
    LibraryProvider provider,
  ) {
    final isSelected = provider.poStatusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => provider.setPoStatusFilter(status),
      selectedColor: AppColors.deepForest,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      showCheckmark: false,
    );
  }

  Widget _buildPOCard(
    BuildContext context,
    LibraryPurchaseOrderModel po,
    LibraryProvider provider,
  ) {
    final isReceived = po.isReceived;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isReceived ? Colors.green.shade200 : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: PO Number & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isReceived
                            ? Colors.green.shade50
                            : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isReceived
                            ? Icons.check_circle_rounded
                            : Icons.local_shipping_rounded,
                        size: 18,
                        color: isReceived
                            ? Colors.green.shade700
                            : Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      po.poNumber,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(po.status),
              ],
            ),

            const SizedBox(height: 10),

            // Supplier Name & Order Date
            Row(
              children: [
                Expanded(
                  child: Text(
                    po.supplierName ?? 'Direct Purchase',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  po.orderDate,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Progress Bar: Fulfillment
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: isReceived ? 1.0 : po.fulfillmentRatio,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isReceived ? Colors.green.shade600 : Colors.blue.shade600,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 6),

            // Stats: Titles, Copies, Total Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${po.items.length} titles (${po.totalBooksOrdered} books)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Rs. ${po.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Actions Row
            Row(
              children: [
                // Expand / View Items Button
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.list_alt_rounded, size: 16),
                    label: const Text(
                      'View Items',
                      style: TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _showItemsDialog(context, po),
                  ),
                ),

                if (!isReceived) ...[
                  const SizedBox(width: 8),
                  // 1-Click Receive & Auto-Accession Button
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.inventory_2_rounded, size: 16),
                      label: const Text(
                        '1-Click Receive',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => _confirmReceive(context, po, provider),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    switch (status.toUpperCase()) {
      case 'RECEIVED':
        bg = Colors.green.shade50;
        text = Colors.green.shade800;
        break;
      case 'ORDERED':
        bg = Colors.blue.shade50;
        text = Colors.blue.shade800;
        break;
      case 'PARTIALLY_RECEIVED':
        bg = Colors.amber.shade50;
        text = Colors.amber.shade800;
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }

  void _showItemsDialog(BuildContext context, LibraryPurchaseOrderModel po) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Items in ${po.poNumber}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: po.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = po.items[index];
              return ListTile(
                dense: true,
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${item.quantityOrdered} copies @ Rs. ${item.unitPrice.toStringAsFixed(2)}',
                ),
                trailing: Text(
                  'Rs. ${item.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReceive(
    BuildContext context,
    LibraryPurchaseOrderModel po,
    LibraryProvider provider,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.inventory_2_rounded, color: Colors.green),
            SizedBox(width: 8),
            Text('Receive & Auto-Accession'),
          ],
        ),
        content: Text(
          'Mark PO #${po.poNumber} as RECEIVED?\n\nThis will automatically:\n• Increment catalog quantities\n• Generate sequential physical copies\n• Assign barcodes and accession tags\n• Fulfill pending member holds',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm Receive'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      final success = await provider.receivePurchaseOrder(po.id);
      if (context.mounted) {
        if (success) {
          AppSnackbar.showSuccess(
            context,
            provider.successMessage ?? 'Books received and copies generated!',
          );
        } else if (provider.errorMessage != null) {
          AppSnackbar.showError(context, provider.errorMessage!);
        }
      }
    }
  }
}
