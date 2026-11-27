import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/library_book_model.dart';
import '../../model/library_transaction_model.dart';
import '../../provider/library_provider.dart';
import '../widgets/book_details_sheet.dart';
import '../widgets/book_form_sheet.dart';
import '../widgets/fine_action_sheet.dart';
import '../widgets/issue_book_sheet.dart';
import '../widgets/library_acquisitions_tab.dart';
import '../widgets/library_analytics_tab.dart';
import '../widgets/library_suppliers_tab.dart';
import '../widgets/print_barcode_labels_sheet.dart';
import '../widgets/reservations_queue_tab.dart';
import '../widgets/return_book_sheet.dart';

class LibraryScreen extends StatefulWidget {
  final int initialTabIndex;
  const LibraryScreen({super.key, this.initialTabIndex = 0});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // Common state
  final TextEditingController _searchCtrl = TextEditingController();

  // Student/Teacher tab index: 0 = My Borrowed, 1 = Explore Catalog
  int _borrowerTabIndex = 0;

  // Librarian/Admin tab index:
  // 0: Circulation Desk
  // 1: Book Catalog
  // 2: Loans & Overdue
  // 3: Reservations Queue
  // 4: Acquisitions & POs
  // 5: Suppliers & Vendors
  // 6: Analytics & Reports
  // 7: Borrowers
  // 8: Fines
  // 9: Settings
  int _adminTabIndex = 0;

  // Settings controllers
  final TextEditingController _studentDaysCtrl = TextEditingController();
  final TextEditingController _studentMaxCtrl = TextEditingController();
  final TextEditingController _studentFineCtrl = TextEditingController();
  final TextEditingController _staffDaysCtrl = TextEditingController();
  final TextEditingController _staffMaxCtrl = TextEditingController();
  final TextEditingController _staffFineCtrl = TextEditingController();
  final TextEditingController _reminderDaysCtrl = TextEditingController();
  final TextEditingController _maxRenewalsCtrl = TextEditingController();
  final TextEditingController _holdHoursCtrl = TextEditingController();
  bool _settingsLoaded = false;

  @override
  void initState() {
    super.initState();
    _adminTabIndex = widget.initialTabIndex;
    _borrowerTabIndex = widget.initialTabIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final auth = context.read<AuthProvider>();
    final isLibrarianOrAdmin =
        auth.userRole == UserRole.librarian ||
        auth.userRole == UserRole.schoolAdmin ||
        auth.userRole == UserRole.superAdmin;

    final provider = context.read<LibraryProvider>();
    provider.fetchCatalog();

    if (isLibrarianOrAdmin) {
      provider.fetchAdminTransactions();
      provider.fetchReservations();
      provider.fetchSuppliers();
      provider.fetchPurchaseOrders();
      provider.fetchAnalyticsOverview();
      provider.searchMembers('');
      provider.fetchSettings().then((_) {
        if (mounted && !_settingsLoaded) {
          final s = provider.settings;
          _studentDaysCtrl.text = '${s.studentLoanPeriodDays}';
          _studentMaxCtrl.text = '${s.studentMaxBooks}';
          _studentFineCtrl.text = s.studentFinePerDay.toStringAsFixed(0);
          _staffDaysCtrl.text = '${s.staffLoanPeriodDays}';
          _staffMaxCtrl.text = '${s.staffMaxBooks}';
          _staffFineCtrl.text = s.staffFinePerDay.toStringAsFixed(0);
          _reminderDaysCtrl.text = '${s.dueReminderDaysBefore}';
          _maxRenewalsCtrl.text = '${s.maxRenewalsAllowed}';
          _holdHoursCtrl.text = '${s.reservationHoldHours}';
          _settingsLoaded = true;
        }
      });
    } else {
      provider.fetchMyBooks();
      provider.fetchMyReservations();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _studentDaysCtrl.dispose();
    _studentMaxCtrl.dispose();
    _studentFineCtrl.dispose();
    _staffDaysCtrl.dispose();
    _staffMaxCtrl.dispose();
    _staffFineCtrl.dispose();
    _reminderDaysCtrl.dispose();
    _maxRenewalsCtrl.dispose();
    _holdHoursCtrl.dispose();
    super.dispose();
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '—';
    try {
      final dt = DateTime.parse(rawDate);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return rawDate.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLibrarianOrAdmin =
        auth.userRole == UserRole.librarian ||
        auth.userRole == UserRole.schoolAdmin ||
        auth.userRole == UserRole.superAdmin;
    final isTeacher = auth.userRole == UserRole.teacher;
    final provider = context.watch<LibraryProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.deepForest,
                  size: 18,
                ),
                onPressed: () => Navigator.maybePop(context),
              )
            : null,
        title: Text(
          isLibrarianOrAdmin ? 'Library Management' : 'Library & LMS',
          style: const TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0,
          ),
        ),
        actions: [
          if (isLibrarianOrAdmin) ...[
            IconButton(
              icon: const Icon(
                Icons.qr_code_2_rounded,
                color: AppColors.deepForest,
                size: 22,
              ),
              tooltip: 'Print Barcode Labels',
              onPressed: () => PrintBarcodeLabelsSheet.show(context),
            ),
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.deepForest,
                size: 22,
              ),
              tooltip: 'Add Book to Catalog',
              onPressed: () => BookFormSheet.show(context),
            ),
          ],
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 22,
            ),
            tooltip: 'Refresh',
            onPressed: () {
              provider.fetchCatalog();
              if (isLibrarianOrAdmin) {
                provider.fetchAdminTransactions();
                provider.searchMembers('');
              } else {
                provider.fetchMyBooks();
              }
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: isLibrarianOrAdmin
            ? _buildLibrarianManagementHub(provider)
            : _buildBorrowerExperience(provider, isTeacher),
      ),
    );
  }

  // ===========================================================================
  // SECTION A: LIBRARIAN & ADMIN MANAGEMENT HUB
  // ===========================================================================

  String _getTabName(int index) {
    switch (index) {
      case 0:
        return 'Circulation Desk';
      case 1:
        return 'Book Catalog';
      case 2:
        return 'Loans & Overdue';
      case 3:
        return 'Hold Reservations Queue';
      case 4:
        return 'Acquisitions & POs';
      case 5:
        return 'Suppliers & Vendors';
      case 6:
        return 'Analytics & Reports';
      case 7:
        return 'Borrowers Directory';
      case 8:
        return 'Fines & Receipts';
      case 9:
        return 'Settings & Policies';
      default:
        return 'Module';
    }
  }

  IconData _getTabIcon(int index) {
    switch (index) {
      case 0:
        return Icons.flash_on_rounded;
      case 1:
        return Icons.menu_book_rounded;
      case 2:
        return Icons.assignment_rounded;
      case 3:
        return Icons.bookmark_added_rounded;
      case 4:
        return Icons.local_shipping_rounded;
      case 5:
        return Icons.storefront_rounded;
      case 6:
        return Icons.bar_chart_rounded;
      case 7:
        return Icons.people_alt_rounded;
      case 8:
        return Icons.receipt_long_rounded;
      case 9:
        return Icons.settings_rounded;
      default:
        return Icons.widgets_rounded;
    }
  }

  Widget _buildLibrarianManagementHub(LibraryProvider provider) {
    final overdueCount = provider.totalAdminOverdueLoans;
    final readyHoldsCount = provider.reservations
        .where((r) => r.isReadyForPickup)
        .length;
    final isSecondaryActive = _adminTabIndex >= 3;

    return Column(
      children: [
        // Top Multi-Tab Navigation Bar (Timetable Switcher Style)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                Expanded(
                  child: _buildAdminTabSegment(
                    index: 0,
                    label: 'Circulation',
                    icon: Icons.flash_on_rounded,
                  ),
                ),
                Expanded(
                  child: _buildAdminTabSegment(
                    index: 1,
                    label: 'Catalog',
                    icon: Icons.menu_book_rounded,
                  ),
                ),
                Expanded(
                  child: _buildAdminTabSegment(
                    index: 2,
                    label: 'Loans',
                    icon: Icons.assignment_rounded,
                    badge: overdueCount > 0 ? '$overdueCount' : null,
                  ),
                ),
                _buildMoreHubButton(
                  provider,
                  isSecondaryActive,
                  readyHoldsCount,
                ),
              ],
            ),
          ),
        ),

        // Active Secondary Module Context Banner
        if (isSecondaryActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.08),
              border: const Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Icon(
                  _getTabIcon(_adminTabIndex),
                  size: 16,
                  color: AppColors.deepForest,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getTabName(_adminTabIndex),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showOperationsHubSheet(context, provider),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepForest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Switch',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() => _adminTabIndex = 0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          const Divider(height: 1, color: AppColors.border),

        // Active Tab View
        Expanded(
          child: IndexedStack(
            index: _adminTabIndex,
            children: [
              _buildCirculationDeskTab(provider),
              _buildCatalogManagementTab(provider),
              _buildLoansAndOverdueTab(provider),
              const ReservationsQueueTab(),
              const LibraryAcquisitionsTab(),
              const LibrarySuppliersTab(),
              const LibraryAnalyticsTab(),
              _buildBorrowersDirectoryTab(provider),
              _buildFinesTab(provider),
              _buildLibrarySettingsTab(provider),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdminTabSegment({
    required int index,
    required String label,
    required IconData icon,
    String? badge,
  }) {
    final isSelected = _adminTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _adminTabIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? AppColors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? AppColors.white : AppColors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.redAccent : Colors.red.shade700,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMoreHubButton(
    LibraryProvider provider,
    bool isSecondaryActive,
    int readyHoldsCount,
  ) {
    return GestureDetector(
      onTap: () => _showOperationsHubSheet(context, provider),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSecondaryActive
              ? const Color(0xFFFEF3C7)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.grid_view_rounded,
              size: 14,
              color: isSecondaryActive
                  ? const Color(0xFFB45309)
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              'More ▾',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSecondaryActive
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: isSecondaryActive
                    ? const Color(0xFFB45309)
                    : AppColors.textMuted,
              ),
            ),
            if (readyHoldsCount > 0) ...[
              const SizedBox(width: 4),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.amber,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showOperationsHubSheet(BuildContext context, LibraryProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(
                      Icons.grid_view_rounded,
                      color: AppColors.deepForest,
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Library Operations Hub',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select a module to manage library workflows and records',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 18),

                // Group 1: Desk & Circulation
                const Text(
                  'DESK & CIRCULATION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildHubItem(
                        title: 'Circulation Desk',
                        subtitle: 'Issue & check-in',
                        icon: Icons.flash_on_rounded,
                        color: const Color(0xFF0284C7),
                        bgColor: const Color(0xFFE0F2FE),
                        isActive: _adminTabIndex == 0,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 0);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildHubItem(
                        title: 'Loans & Returns',
                        subtitle:
                            '${provider.totalAdminActiveLoans} active loans',
                        icon: Icons.assignment_rounded,
                        color: const Color(0xFF2563EB),
                        bgColor: const Color(0xFFEFF6FF),
                        badge: provider.totalAdminOverdueLoans > 0
                            ? '${provider.totalAdminOverdueLoans} Overdue'
                            : null,
                        isActive: _adminTabIndex == 2,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 2);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildHubItem(
                        title: 'Hold Requests',
                        subtitle:
                            '${provider.reservations.length} reservations',
                        icon: Icons.bookmark_added_rounded,
                        color: const Color(0xFFD97706),
                        bgColor: const Color(0xFFFEF3C7),
                        badge:
                            provider.reservations
                                .where((r) => r.isReadyForPickup)
                                .isNotEmpty
                            ? '${provider.reservations.where((r) => r.isReadyForPickup).length} Ready'
                            : null,
                        isActive: _adminTabIndex == 3,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 3);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildHubItem(
                        title: 'Borrowers',
                        subtitle: 'Students & staff directory',
                        icon: Icons.people_alt_rounded,
                        color: const Color(0xFF059669),
                        bgColor: const Color(0xFFECFDF5),
                        isActive: _adminTabIndex == 7,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 7);
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                // Group 2: Inventory & Barcodes
                const Text(
                  'CATALOG & BARCODES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildHubItem(
                        title: 'Book Catalog',
                        subtitle: '${provider.catalog.length} titles in stock',
                        icon: Icons.menu_book_rounded,
                        color: const Color(0xFF065F46),
                        bgColor: const Color(0xFFD1FAE5),
                        isActive: _adminTabIndex == 1,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 1);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildHubItem(
                        title: 'Print Barcodes',
                        subtitle: 'Code-128 sticker labels',
                        icon: Icons.qr_code_2_rounded,
                        color: const Color(0xFF4F46E5),
                        bgColor: const Color(0xFFEEF2FF),
                        isActive: true,
                        onTap: () {
                          Navigator.pop(ctx);
                          PrintBarcodeLabelsSheet.show(context);
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                // Group 3: Procurement & Management
                const Text(
                  'PROCUREMENT & ADMINISTRATION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildHubItem(
                        title: 'Acquisitions & POs',
                        subtitle: '${provider.purchaseOrders.length} orders',
                        icon: Icons.local_shipping_rounded,
                        color: const Color(0xFF7C3AED),
                        bgColor: const Color(0xFFF5F3FF),
                        isActive: _adminTabIndex == 4,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 4);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildHubItem(
                        title: 'Suppliers',
                        subtitle: '${provider.suppliers.length} vendors',
                        icon: Icons.storefront_rounded,
                        color: const Color(0xFF0D9488),
                        bgColor: const Color(0xFFCCFBF1),
                        isActive: _adminTabIndex == 5,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 5);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildHubItem(
                        title: 'Fines & Receipts',
                        subtitle: 'Fee collection',
                        icon: Icons.receipt_long_rounded,
                        color: const Color(0xFFE11D48),
                        bgColor: const Color(0xFFFFE4E6),
                        isActive: _adminTabIndex == 8,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 8);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildHubItem(
                        title: 'Analytics & Rules',
                        subtitle: 'Reports & policies',
                        icon: Icons.tune_rounded,
                        color: const Color(0xFF475569),
                        bgColor: const Color(0xFFF1F5F9),
                        isActive: _adminTabIndex == 6 || _adminTabIndex == 9,
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _adminTabIndex = 6);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHubItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
    bool isActive = false,
    String? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.deepForest.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? AppColors.deepForest : AppColors.border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: isActive
                                ? AppColors.deepForest
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade700,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. CIRCULATION DESK TAB ---
  Widget _buildCirculationDeskTab(LibraryProvider provider) {
    final overdueCount = provider.totalAdminOverdueLoans;
    final activeCount = provider.totalAdminActiveLoans;
    final totalBooks = provider.catalog.fold<int>(
      0,
      (sum, b) => sum + b.totalCopies,
    );
    final availableCopies = provider.catalog.fold<int>(
      0,
      (sum, b) => sum + b.availableCopies,
    );

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () async {
        provider.fetchCatalog();
        provider.fetchAdminTransactions();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick Action Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A2B), Color(0xFF142B20)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.desk_rounded, color: Colors.amber, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Circulation Desk',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (overdueCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$overdueCount Overdue',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage book check-outs, returns, renewals, and overdue alerts.',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
                const SizedBox(height: 14),

                // Quick Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.deepForest,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(
                          Icons.assignment_turned_in_rounded,
                          size: 16,
                        ),
                        label: const Text(
                          'Issue Book',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () => IssueBookSheet.show(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.library_add_rounded, size: 16),
                        label: const Text(
                          'Add Book',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () => BookFormSheet.show(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Circulation Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Titles',
                  value: '${provider.catalog.length}',
                  subtitle: '$totalBooks copies total',
                  icon: Icons.auto_stories_rounded,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Available',
                  value: '$availableCopies',
                  subtitle: 'Copies in stock',
                  icon: Icons.inventory_2_outlined,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Active Loans',
                  value: '$activeCount',
                  subtitle: 'Currently issued',
                  icon: Icons.bookmark_added_outlined,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Overdue Books',
                  value: '$overdueCount',
                  subtitle: overdueCount > 0
                      ? 'Action required'
                      : 'All on time',
                  icon: Icons.warning_amber_rounded,
                  color: overdueCount > 0
                      ? Colors.red.shade700
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Overdue / Urgent Action Section
          if (overdueCount > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.notification_important_rounded,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Urgent Overdue Loans',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () async {
                    final ok = await provider.sendReminders(
                      sendToAllOverdue: true,
                    );
                    if (mounted && ok) {
                      AppSnackbar.showSuccess(
                        context,
                        'Overdue reminder notifications sent!',
                      );
                    }
                  },
                  icon: const Icon(Icons.send_rounded, size: 14),
                  label: const Text(
                    'Remind All',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...provider.adminTransactions
                .where((t) => t.isOverdue && t.status == 'ISSUED')
                .take(4)
                .map((t) => _buildTransactionCard(t, isLibrarian: true)),
          ],

          const SizedBox(height: 16),

          // Recent Activity Section
          const Text(
            'Recent Active Loans',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 8),
          if (provider.adminTransactions.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text(
                  'No transactions recorded yet.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            )
          else
            ...provider.adminTransactions
                .where((t) => t.status == 'ISSUED')
                .take(6)
                .map((t) => _buildTransactionCard(t, isLibrarian: true)),
        ],
      ),
    );
  }

  // --- 2. CATALOG MANAGEMENT TAB ---
  Widget _buildCatalogManagementTab(LibraryProvider provider) {
    final filtered = provider.filteredCatalog;

    return Column(
      children: [
        // Search & Category Filter
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => provider.setSearchQuery(v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search by title, author, barcode, ISBN, rack...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Categories horizontal list
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildGenreChip('ALL', 'All Genres', provider),
                    ...provider.categories.map(
                      (cat) => _buildGenreChip(cat, cat, provider),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Catalog List
        Expanded(
          child: provider.loadingCatalog
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No books found matching search criteria',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Book to Catalog'),
                        onPressed: () => BookFormSheet.show(context),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: () => provider.fetchCatalog(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final book = filtered[idx];
                      return _buildCatalogAdminCard(book, provider);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildBookCover(
    String title,
    String? category, {
    double width = 46,
    double height = 64,
  }) {
    final cat = (category ?? '').toLowerCase();
    List<Color> gradientColors;
    IconData iconData;

    if (cat.contains('sci') ||
        cat.contains('phys') ||
        cat.contains('chem') ||
        cat.contains('bio')) {
      gradientColors = [const Color(0xFF0284C7), const Color(0xFF0369A1)];
      iconData = Icons.biotech_rounded;
    } else if (cat.contains('math') ||
        cat.contains('stat') ||
        cat.contains('calc')) {
      gradientColors = [const Color(0xFF7C3AED), const Color(0xFF6D28D9)];
      iconData = Icons.calculate_rounded;
    } else if (cat.contains('lit') ||
        cat.contains('eng') ||
        cat.contains('poet') ||
        cat.contains('nov')) {
      gradientColors = [const Color(0xFFD97706), const Color(0xFFB45309)];
      iconData = Icons.auto_stories_rounded;
    } else if (cat.contains('hist') ||
        cat.contains('geo') ||
        cat.contains('civ')) {
      gradientColors = [const Color(0xFF059669), const Color(0xFF047857)];
      iconData = Icons.public_rounded;
    } else if (cat.contains('comp') ||
        cat.contains('tech') ||
        cat.contains('code') ||
        cat.contains('info')) {
      gradientColors = [const Color(0xFF4F46E5), const Color(0xFF3730A3)];
      iconData = Icons.computer_rounded;
    } else if (cat.contains('art') ||
        cat.contains('mus') ||
        cat.contains('design')) {
      gradientColors = [const Color(0xFFDB2777), const Color(0xFFBE185D)];
      iconData = Icons.palette_rounded;
    } else {
      gradientColors = [const Color(0xFF1E3A2B), const Color(0xFF142B20)];
      iconData = Icons.menu_book_rounded;
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Spine accent line
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
            ),
          ),
          Center(
            child: Icon(
              iconData,
              color: Colors.white.withValues(alpha: 0.92),
              size: width * 0.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogAdminCard(
    LibraryBookModel book,
    LibraryProvider provider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rich Book Cover
            _buildBookCover(book.title, book.category),
            const SizedBox(width: 12),

            // Book Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${book.author ?? 'Unknown Author'} · ${book.category ?? 'General'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: book.isInStock
                              ? Colors.green.withValues(alpha: 0.12)
                              : Colors.red.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${book.availableCopies}/${book.totalCopies} Available',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: book.isInStock
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                          ),
                        ),
                      ),
                      if (book.rackNumber != null &&
                          book.rackNumber!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            'Rack: ${book.rackNumber}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                      if (book.barcode != null && book.barcode!.isNotEmpty)
                        Text(
                          '#${book.barcode}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions Menu
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              onSelected: (val) {
                if (val == 'issue') {
                  IssueBookSheet.show(context, book: book);
                } else if (val == 'edit') {
                  BookFormSheet.show(context, book: book);
                } else if (val == 'view') {
                  BookDetailsSheet.show(context, book);
                } else if (val == 'barcode') {
                  PrintBarcodeLabelsSheet.show(context, initialBook: book);
                } else if (val == 'delete') {
                  _confirmDeleteBook(book, provider);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'issue',
                  child: Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 16,
                        color: AppColors.deepForest,
                      ),
                      SizedBox(width: 8),
                      Text('Issue to Member', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'barcode',
                  child: Row(
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 16,
                        color: AppColors.deepForest,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Print Barcode Label',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_rounded,
                        size: 16,
                        color: AppColors.deepForest,
                      ),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        size: 16,
                        color: AppColors.deepForest,
                      ),
                      SizedBox(width: 8),
                      Text('Edit Book', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: Colors.red,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Delete Book',
                        style: TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteBook(LibraryBookModel book, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Delete Book',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.deleteBook(book.id);
              if (mounted && success) {
                AppSnackbar.showSuccess(
                  context,
                  'Book removed from catalogue.',
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // --- 3. LOANS & OVERDUE TRACKER TAB ---
  Widget _buildLoansAndOverdueTab(LibraryProvider provider) {
    final filtered = provider.filteredAdminTransactions;

    return Column(
      children: [
        // Status filter chips
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => provider.setTransactionSearchQuery(v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search borrower, title, barcode, roll...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildStatusChip('ALL', 'All Loans', provider),
                    const SizedBox(width: 8),
                    _buildStatusChip('ISSUED', 'Active', provider),
                    const SizedBox(width: 8),
                    _buildStatusChip('OVERDUE', 'Overdue', provider),
                    const SizedBox(width: 8),
                    _buildStatusChip('RETURNED', 'Returned', provider),
                    const SizedBox(width: 8),
                    _buildStatusChip('LOST', 'Lost', provider),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Loans list
        Expanded(
          child: provider.loadingAdmin
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : filtered.isEmpty
              ? const Center(
                  child: Text(
                    'No loans match selected filters.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: () => provider.fetchAdminTransactions(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final tx = filtered[idx];
                      return _buildTransactionCard(tx, isLibrarian: true);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(
    String status,
    String label,
    LibraryProvider provider,
  ) {
    final isSelected = provider.transactionStatusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.deepForest,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        color: isSelected ? AppColors.white : AppColors.deepForest,
      ),
      onSelected: (_) => provider.setTransactionStatusFilter(status),
    );
  }

  // --- 4. BORROWERS DIRECTORY TAB ---
  Widget _buildBorrowersDirectoryTab(LibraryProvider provider) {
    final members = provider.filteredMembers;

    return Column(
      children: [
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => provider.searchMembers(v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search student / staff by name, roll, code...',
                  prefixIcon: const Icon(Icons.person_search_rounded, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('All Members'),
                    selected: provider.memberRoleFilter == 'ALL',
                    selectedColor: AppColors.deepForest,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: provider.memberRoleFilter == 'ALL'
                          ? AppColors.white
                          : AppColors.deepForest,
                    ),
                    onSelected: (_) => provider.setMemberRoleFilter('ALL'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Students'),
                    selected: provider.memberRoleFilter == 'STUDENT',
                    selectedColor: AppColors.deepForest,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: provider.memberRoleFilter == 'STUDENT'
                          ? AppColors.white
                          : AppColors.deepForest,
                    ),
                    onSelected: (_) => provider.setMemberRoleFilter('STUDENT'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Staff & Teachers'),
                    selected: provider.memberRoleFilter == 'STAFF',
                    selectedColor: AppColors.deepForest,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: provider.memberRoleFilter == 'STAFF'
                          ? AppColors.white
                          : AppColors.deepForest,
                    ),
                    onSelected: (_) => provider.setMemberRoleFilter('STAFF'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.loadingMembers
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : members.isEmpty
              ? const Center(
                  child: Text(
                    'No members found',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: members.length,
                  itemBuilder: (context, idx) {
                    final member = members[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.deepForest.withValues(
                              alpha: 0.1,
                            ),
                            child: Icon(
                              member.isStaff
                                  ? Icons.badge_outlined
                                  : Icons.person_outline_rounded,
                              color: AppColors.deepForest,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            member.fullName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.deepForest,
                            ),
                          ),
                          subtitle: Text(
                            member.subtitle,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForest,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Issue',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () =>
                                IssueBookSheet.show(context, member: member),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // --- 5. FINES TAB ---
  Widget _buildFinesTab(LibraryProvider provider) {
    final fineTxs = provider.adminTransactions
        .where(
          (t) =>
              t.fineStatus == 'UNPAID' ||
              t.fineStatus == 'PAID' ||
              t.computedFine > 0,
        )
        .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Outstanding Fines',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    'Rs ${provider.totalAdminUnpaidFines.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                ),
                icon: const Icon(Icons.send_rounded, size: 15),
                label: const Text(
                  'Send Reminders',
                  style: TextStyle(fontSize: 12),
                ),
                onPressed: () => provider.sendReminders(sendToAllOverdue: true),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: fineTxs.isEmpty
              ? const Center(
                  child: Text(
                    'No outstanding fines on record.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: fineTxs.length,
                  itemBuilder: (context, idx) {
                    final tx = fineTxs[idx];
                    return _buildTransactionCard(tx, isLibrarian: true);
                  },
                ),
        ),
      ],
    );
  }

  // --- 6. SETTINGS TAB ---
  Widget _buildLibrarySettingsTab(LibraryProvider provider) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Student Borrowing Rules',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              TextField(
                controller: _studentDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Default Loan Duration (Days)',
                  hintText: '14',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _studentMaxCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Max Books Allowed Per Student',
                  hintText: '3',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _studentFineCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Daily Fine per Overdue Day (Rs)',
                  hintText: '5',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Faculty / Staff Borrowing Rules',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              TextField(
                controller: _staffDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Staff Loan Duration (Days)',
                  hintText: '30',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _staffMaxCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Max Books Allowed for Staff',
                  hintText: '5',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _staffFineCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Daily Fine per Overdue Day for Staff (Rs)',
                  hintText: '0',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.autorenew_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Renewals & Reservation Hold Policies',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              TextField(
                controller: _maxRenewalsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Maximum Renewals Allowed (Anti-Hoarding)',
                  hintText: '2',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _holdHoursCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pickup Hold Duration (Hours)',
                  hintText: '48',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepForest,
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          onPressed: () async {
            final payload = {
              'student_loan_period_days':
                  int.tryParse(_studentDaysCtrl.text.trim()) ?? 14,
              'student_max_books':
                  int.tryParse(_studentMaxCtrl.text.trim()) ?? 3,
              'student_fine_per_day':
                  double.tryParse(_studentFineCtrl.text.trim()) ?? 5.0,
              'staff_loan_period_days':
                  int.tryParse(_staffDaysCtrl.text.trim()) ?? 30,
              'staff_max_books': int.tryParse(_staffMaxCtrl.text.trim()) ?? 5,
              'staff_fine_per_day':
                  double.tryParse(_staffFineCtrl.text.trim()) ?? 0.0,
              'max_renewals_allowed':
                  int.tryParse(_maxRenewalsCtrl.text.trim()) ?? 2,
              'reservation_hold_hours':
                  int.tryParse(_holdHoursCtrl.text.trim()) ?? 48,
            };

            final ok = await provider.updateSettings(payload);
            if (mounted && ok) {
              AppSnackbar.showSuccess(
                context,
                'Library settings updated successfully!',
              );
            }
          },
          child: const Text(
            'Save Settings',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SECTION B: STUDENT & TEACHER BORROWER EXPERIENCE
  // ===========================================================================

  Widget _buildBorrowerExperience(LibraryProvider provider, bool isTeacher) {
    return Column(
      children: [
        // View Switcher (Timetable Daily Schedule vs Weekly Grid style)
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 8.0),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                Expanded(
                  child: _buildBorrowerSegmentButton(
                    title: 'My Borrowed',
                    badgeCount: provider.activeLoans.length,
                    isSelected: _borrowerTabIndex == 0,
                    onTap: () => setState(() => _borrowerTabIndex = 0),
                  ),
                ),
                Expanded(
                  child: _buildBorrowerSegmentButton(
                    title: 'Explore Catalog',
                    badgeCount: provider.catalog.length,
                    isSelected: _borrowerTabIndex == 1,
                    onTap: () => setState(() => _borrowerTabIndex = 1),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Tab Content
        Expanded(
          child: _borrowerTabIndex == 0
              ? _buildBorrowerLoansView(provider, isTeacher)
              : _buildBorrowerCatalogView(provider),
        ),
      ],
    );
  }

  Widget _buildBorrowerSegmentButton({
    required String title,
    required int badgeCount,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.white : AppColors.textMuted,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.white.withValues(alpha: 0.25)
                      : AppColors.deepForest.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? AppColors.white : AppColors.deepForest,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBorrowerLoansView(LibraryProvider provider, bool isTeacher) {
    if (provider.loadingLoans) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepForest),
      );
    }

    final active = provider.activeLoans;
    final past = provider.pastLoans;
    final summary = provider.summary;

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => provider.fetchMyBooks(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary Ribbon
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryStat(
                  'Active Loans',
                  '${summary.activeCount}',
                  Icons.auto_stories_rounded,
                  AppColors.deepForest,
                ),
                _buildSummaryStat(
                  'Past Returns',
                  '${summary.pastCount}',
                  Icons.task_alt_rounded,
                  Colors.blue.shade700,
                ),
                _buildSummaryStat(
                  'Overdue',
                  '${summary.overdueCount}',
                  Icons.warning_amber_rounded,
                  summary.overdueCount > 0
                      ? Colors.red.shade700
                      : Colors.grey.shade500,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Active Books Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Currently Borrowed',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              Text(
                '${active.length} books',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (active.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 38,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No active book loans at the moment.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Visit the catalog tab to explore and request library books.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...active.map((t) => _buildTransactionCard(t, isLibrarian: false)),

          const SizedBox(height: 24),

          // Active Book Reservations & Priority Holds Section
          if (provider.myReservations.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Book Holds & Reservations',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                Text(
                  '${provider.myReservations.length} holds',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...provider.myReservations.map((r) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: r.isReadyForPickup
                        ? Colors.green.shade300
                        : AppColors.border,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              r.bookTitle,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: r.isReadyForPickup
                                  ? Colors.green.withValues(alpha: 0.15)
                                  : Colors.amber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r.isReadyForPickup
                                  ? 'READY FOR PICKUP'
                                  : 'QUEUE #${r.priorityOrder}',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: r.isReadyForPickup
                                    ? Colors.green.shade800
                                    : Colors.amber.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (r.bookAuthor != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'by ${r.bookAuthor}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                      if (r.isReadyForPickup) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '🎉 Available at desk! Please pick up by ${_formatDate(r.holdExpiresAt)}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reserved: ${_formatDate(r.reservationDate)}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          if (r.isPending || r.isReadyForPickup)
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () async {
                                final success = await provider
                                    .cancelReservation(r.id);
                                if (mounted && success) {
                                  AppSnackbar.showInfo(
                                    context,
                                    'Hold cancelled.',
                                  );
                                }
                              },
                              child: const Text(
                                'Cancel Hold',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],

          // Past History Section
          if (past.isNotEmpty) ...[
            const Text(
              'Past Borrowing History',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 8),
            ...past.map((t) => _buildTransactionCard(t, isLibrarian: false)),
          ],
        ],
      ),
    );
  }

  Widget _buildBorrowerCatalogView(LibraryProvider provider) {
    final filtered = provider.filteredCatalog;

    return Column(
      children: [
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => provider.setSearchQuery(v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search library catalog by title, author...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildGenreChip('ALL', 'All Genres', provider),
                    ...provider.categories.map(
                      (cat) => _buildGenreChip(cat, cat, provider),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.loadingCatalog
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : filtered.isEmpty
              ? const Center(
                  child: Text(
                    'No books found',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final book = filtered[idx];
                    return GestureDetector(
                      onTap: () => BookDetailsSheet.show(context, book),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            _buildBookCover(
                              book.title,
                              book.category,
                              width: 42,
                              height: 58,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  Text(
                                    '${book.author ?? 'Unknown'} · ${book.category ?? 'General'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: book.isInStock
                                              ? Colors.green.withValues(
                                                  alpha: 0.12,
                                                )
                                              : Colors.red.withValues(
                                                  alpha: 0.12,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          book.isInStock
                                              ? '${book.availableCopies} in stock'
                                              : 'Issued Out',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: book.isInStock
                                                ? Colors.green.shade800
                                                : Colors.red.shade800,
                                          ),
                                        ),
                                      ),
                                      if (book.rackNumber != null) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          'Rack ${book.rackNumber}',
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SHARED REUSABLE COMPONENTS
  // ===========================================================================

  Widget _buildGenreChip(String value, String label, LibraryProvider provider) {
    final isSelected = provider.selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppColors.deepForest,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          color: isSelected ? AppColors.white : AppColors.deepForest,
        ),
        onSelected: (_) => provider.setSelectedCategory(value),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(
    LibraryTransactionModel t, {
    required bool isLibrarian,
  }) {
    final fine = t.computedFine > 0 ? t.computedFine : t.fineAmount;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: t.isOverdue
              ? Colors.red.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.bookTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepForest,
                        ),
                      ),
                      if (isLibrarian && t.borrowerName != null) ...[
                        Text(
                          'Borrower: ${t.borrowerName} (${t.borrowerRoleName ?? (t.isStaff ? 'Staff' : 'Student')})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                      const SizedBox(height: 3),
                      Text(
                        'Issued: ${_formatDate(t.issueDate)} · Due: ${_formatDate(t.dueDate)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: t.isOverdue
                        ? Colors.red.withValues(alpha: 0.15)
                        : (t.status == 'RETURNED'
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.blue.withValues(alpha: 0.15)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    t.isOverdue ? 'OVERDUE' : t.status,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: t.isOverdue
                          ? Colors.red.shade800
                          : (t.status == 'RETURNED'
                                ? Colors.green.shade800
                                : Colors.blue.shade800),
                    ),
                  ),
                ),
              ],
            ),

            if (fine > 0) ...[
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Fine: Rs ${fine.toStringAsFixed(0)} (${t.fineStatus})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: t.fineStatus == 'PAID'
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                    ),
                  ),
                  if (isLibrarian && t.status == 'ISSUED')
                    InkWell(
                      onTap: () =>
                          FineActionSheet.show(context, transaction: t),
                      child: Text(
                        'Settle Fine',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                ],
              ),
            ],

            if (t.status == 'ISSUED') ...[
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Renewals: ${t.renewalCount} of ${context.read<LibraryProvider>().settings.maxRenewalsAllowed}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color:
                          t.renewalCount >=
                              context
                                  .read<LibraryProvider>()
                                  .settings
                                  .maxRenewalsAllowed
                          ? Colors.redAccent
                          : AppColors.textMuted,
                    ),
                  ),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.autorenew_rounded, size: 13),
                        label: const Text(
                          'Renew (+14d)',
                          style: TextStyle(fontSize: 10.5),
                        ),
                        onPressed: () async {
                          final provider = context.read<LibraryProvider>();
                          final ok = await provider.renewBook(t.id);
                          if (mounted) {
                            if (ok) {
                              AppSnackbar.showSuccess(
                                context,
                                provider.successMessage ??
                                    'Loan renewed successfully!',
                              );
                            } else {
                              AppSnackbar.showError(
                                context,
                                provider.errorMessage ?? 'Cannot renew book.',
                              );
                            }
                          }
                        },
                      ),
                      if (isLibrarian) ...[
                        const SizedBox(width: 6),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () =>
                              ReturnBookSheet.show(context, transaction: t),
                          child: const Text(
                            'Return',
                            style: TextStyle(fontSize: 10.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepForest,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 0,
                          ),
                          onPressed: () async {
                            final ok = await context
                                .read<LibraryProvider>()
                                .sendReminders(transactionId: t.id);
                            if (mounted && ok) {
                              AppSnackbar.showSuccess(
                                context,
                                'Reminder sent to member!',
                              );
                            }
                          },
                          child: const Text(
                            'Remind',
                            style: TextStyle(fontSize: 10.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
