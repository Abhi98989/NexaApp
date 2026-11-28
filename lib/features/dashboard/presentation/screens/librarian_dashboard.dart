import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/app_bootstrapper_service.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../widgets/dashboard_widgets.dart';
import '../../../library/model/library_transaction_model.dart';
import '../../../library/presentation/screens/library_screen.dart';
import '../../../library/presentation/widgets/book_form_sheet.dart';
import '../../../library/presentation/widgets/issue_book_sheet.dart';
import '../../../library/presentation/widgets/print_barcode_labels_sheet.dart';
import '../../../library/presentation/widgets/return_book_sheet.dart';
import '../../../library/provider/library_provider.dart';

class LibrarianDashboard extends StatefulWidget {
  const LibrarianDashboard({super.key});

  @override
  State<LibrarianDashboard> createState() => _LibrarianDashboardState();
}

class _LibrarianDashboardState extends State<LibrarianDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final libProv = context.read<LibraryProvider>();
      final hasData = libProv.catalog.isNotEmpty;
      if (AppBootstrapperService.hasBootstrapped && hasData) return;
      _loadData(silent: hasData);
    });
  }

  void _loadData({bool silent = false}) {
    final libraryProvider = context.read<LibraryProvider>();
    libraryProvider.fetchCatalog(silent: silent);
    libraryProvider.fetchAdminTransactions();
    libraryProvider.fetchReservations();
    libraryProvider.searchMembers('');
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final profile = context.watch<ProfileProvider>().profile;
    final user = context.watch<AuthProvider>().currentUser;
    final libraryProvider = context.watch<LibraryProvider>();

    final librarianName = profile?.fullName.isNotEmpty == true
        ? profile!.fullName
        : (user?.fullName ?? user?.username ?? '');
    final greetingTitle = '${_getTimeGreeting()}, $librarianName';

    final overdueCount = libraryProvider.totalAdminOverdueLoans;
    final activeCount = libraryProvider.totalAdminActiveLoans;
    final totalBooks = libraryProvider.catalog.fold<int>(
      0,
      (sum, b) => sum + b.totalCopies,
    );
    final availableCopies = libraryProvider.catalog.fold<int>(
      0,
      (sum, b) => sum + b.availableCopies,
    );

    final activeTransactions = libraryProvider.adminTransactions
        .where((t) => t.status == 'ISSUED')
        .toList();

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () async {
        _loadData();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardGreeting(
              title: greetingTitle,
              subtitle: 'Circulation & inventory overview',
            ),
            const SizedBox(height: 8),

            // Hero Circulation Card
            DashboardCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.local_library_rounded,
                          color: AppColors.deepForest,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Circulation Desk',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForest,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(
                              Icons.assignment_turned_in_rounded,
                              size: 15,
                            ),
                            label: const Text(
                              'Issue Book',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onPressed: () => IssueBookSheet.show(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.deepForest,
                              side: const BorderSide(
                                color: AppColors.deepForest,
                                width: 1.2,
                              ),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(
                              Icons.library_add_rounded,
                              size: 15,
                            ),
                            label: const Text(
                              'Add Book',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onPressed: () => BookFormSheet.show(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Statistics Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatTile(
                    label: 'Book Titles',
                    value: '${libraryProvider.catalog.length}',
                    subtext: '$totalBooks copies',
                    icon: Icons.auto_stories_rounded,
                    color: AppColors.deepForest,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LibraryScreen(initialTabIndex: 1),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    label: 'Available',
                    value: '$availableCopies',
                    subtext: 'In stock',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.successGreen,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LibraryScreen(initialTabIndex: 1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStatTile(
                    label: 'Active Loans',
                    value: '$activeCount',
                    subtext: 'With members',
                    icon: Icons.bookmark_added_outlined,
                    color: AppColors.tealDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LibraryScreen(initialTabIndex: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatTile(
                    label: 'Overdue Books',
                    value: '$overdueCount',
                    subtext: overdueCount > 0 ? 'Requires action' : 'All clear',
                    icon: Icons.warning_amber_rounded,
                    color: overdueCount > 0
                        ? const Color(0xFFEF4444)
                        : AppColors.textMuted,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LibraryScreen(initialTabIndex: 2),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // 4. Circulation Management Shortcuts Grid
            DashboardCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Library Management Desk',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.menu_book_rounded,
                          title: 'Catalog',
                          color: const Color(0xFF0284C7),
                          bgColor: const Color(0xFFE0F2FE),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 1),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.bookmark_added_rounded,
                          title: 'Loans',
                          color: const Color(0xFF2563EB),
                          bgColor: const Color(0xFFEFF6FF),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.bookmark_add_rounded,
                          title: 'Holds',
                          color: const Color(0xFFD97706),
                          bgColor: const Color(0xFFFEF3C7),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.groups_rounded,
                          title: 'Members',
                          color: const Color(0xFF059669),
                          bgColor: const Color(0xFFECFDF5),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 7),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.receipt_long_rounded,
                          title: 'Fines',
                          color: const Color(0xFFE11D48),
                          bgColor: const Color(0xFFFFE4E6),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.tune_rounded,
                          title: 'Rules',
                          color: const Color(0xFF7C3AED),
                          bgColor: const Color(0xFFF5F3FF),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 9),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.qr_code_2_rounded,
                          title: 'Barcodes',
                          color: const Color(0xFF4F46E5),
                          bgColor: const Color(0xFFEEF2FF),
                          onTap: () => PrintBarcodeLabelsSheet.show(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.local_shipping_rounded,
                          title: 'Acquisitions',
                          color: const Color(0xFF8B5CF6),
                          bgColor: const Color(0xFFF3E8FF),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickToolCard(
                          icon: Icons.storefront_rounded,
                          title: 'Suppliers',
                          color: const Color(0xFF0D9488),
                          bgColor: const Color(0xFFCCFBF1),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const LibraryScreen(initialTabIndex: 5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 6. Recent Active Loans / Live Checkouts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Active Loans',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LibraryScreen(initialTabIndex: 2),
                    ),
                  ),
                  child: const Text(
                    'View All →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.tealDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (activeTransactions.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.auto_stories_outlined,
                      size: 28,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'No active loans currently',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'All issued books have been returned.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...activeTransactions.take(4).map((tx) => _buildLiveLoanCard(tx)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickToolCard({
    required IconData icon,
    required String title,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required String label,
    required String value,
    required String subtext,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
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
                  label,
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
              subtext,
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveLoanCard(LibraryTransactionModel tx) {
    final isOverdue = tx.isOverdue;
    final parsedDue = DateTime.tryParse(tx.dueDate);
    final dueDateStr = parsedDue != null
        ? DateFormat('MMM dd, yyyy').format(parsedDue)
        : tx.dueDate;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOverdue ? Colors.red.shade200 : AppColors.border,
          width: isOverdue ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: AppColors.tealDark,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.bookTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.borrowerName ?? 'Member'} · ${tx.borrowerRoleName ?? (tx.isStaff ? 'STAFF' : 'STUDENT')}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isOverdue
                              ? Colors.red.shade300
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        isOverdue ? 'Overdue: $dueDateStr' : 'Due: $dueDateStr',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: isOverdue
                              ? Colors.red.shade800
                              : AppColors.deepForest,
                        ),
                      ),
                    ),
                    if (tx.fineAmount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: Text(
                          'Fine: Rs. ${tx.fineAmount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isOverdue
                  ? Colors.red.shade700
                  : AppColors.deepForest,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            onPressed: () => ReturnBookSheet.show(context, transaction: tx),
            child: const Text(
              'Return',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
