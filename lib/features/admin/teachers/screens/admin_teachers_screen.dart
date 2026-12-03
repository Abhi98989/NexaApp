import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../model/admin_teacher_model.dart';
import '../provider/admin_teacher_provider.dart';

class AdminTeachersScreen extends StatefulWidget {
  const AdminTeachersScreen({super.key});

  @override
  State<AdminTeachersScreen> createState() => _AdminTeachersScreenState();
}

class _AdminTeachersScreenState extends State<AdminTeachersScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const _roles = [
    ('ALL', 'All Staff'),
    ('TEACHER', 'Teachers'),
    ('STAFF', 'Staff'),
    ('LIBRARIAN', 'Librarians'),
    ('ACCOUNTANT', 'Accountants'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminTeacherProvider>().fetchTeachers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchContact(String scheme, String value) async {
    final clean = scheme == 'tel'
        ? value.replaceAll(RegExp(r'[^0-9+]'), '').trim()
        : value.trim();
    if (clean.isEmpty) return;
    final uri = Uri(scheme: scheme, path: clean);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminTeacherProvider>();
    final teachers = provider.filteredTeachers;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.deepForest),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Teachers & Staff',
              style: TextStyle(
                color: AppColors.deepForest,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            Text(
              '${teachers.length} member${teachers.length == 1 ? '' : 's'}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list_rounded, size: 22),
            tooltip: 'Filter by status',
            onSelected: provider.setStatusFilter,
            itemBuilder: (_) => [
              _statusMenuItem('ACTIVE', 'Active Only', provider.selectedStatus),
              _statusMenuItem('INACTIVE', 'Inactive', provider.selectedStatus),
              _statusMenuItem('ALL', 'All Statuses', provider.selectedStatus),
            ],
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search name, email, code, or subject...',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.cream,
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
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.deepForest),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _roles.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final (code, label) = _roles[index];
                      final selected = provider.selectedRole == code;
                      return ChoiceChip(
                        label: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? AppColors.white
                                : AppColors.deepForest,
                          ),
                        ),
                        selected: selected,
                        selectedColor: AppColors.deepForest,
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                          color: selected
                              ? AppColors.deepForest
                              : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => provider.setRoleFilter(code),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Expanded(child: _buildBody(provider, teachers)),
        ],
      ),
    );
  }

  PopupMenuItem<String> _statusMenuItem(
    String value,
    String label,
    String current,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            current == value
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 16,
            color: AppColors.deepForest,
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildBody(
    AdminTeacherProvider provider,
    List<AdminTeacherSummary> teachers,
  ) {
    if (provider.isLoading && teachers.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepForest),
      );
    }

    if (provider.error != null && teachers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.adminAlertRed,
              ),
              const SizedBox(height: 10),
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () => provider.fetchTeachers(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (teachers.isEmpty) {
      return RefreshIndicator(
        color: AppColors.deepForest,
        onRefresh: () => provider.fetchTeachers(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(Icons.people_outline_rounded, size: 48, color: AppColors.textMuted),
            SizedBox(height: 10),
            Center(
              child: Text(
                'No teachers or staff found',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => provider.fetchTeachers(),
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: teachers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) => _TeacherCard(
          teacher: teachers[index],
          onTap: () => Navigator.pushNamed(
            context,
            AppRouter.adminTeacherProfile,
            arguments: teachers[index],
          ),
          onCall: () => _launchContact('tel', teachers[index].phone),
          onEmail: () => _launchContact('mailto', teachers[index].email),
        ),
      ),
    );
  }
}

class _TeacherCard extends StatelessWidget {
  final AdminTeacherSummary teacher;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onEmail;

  const _TeacherCard({
    required this.teacher,
    required this.onTap,
    required this.onCall,
    required this.onEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppAvatar(
                    imageUrl: teacher.avatarUrl,
                    fallbackText: teacher.fullName,
                    radius: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                teacher.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            ),
                            _Badge(
                              label: teacher.roleName,
                              color: AppColors.tealDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            teacher.displayTitle,
                            if (teacher.department != null) teacher.department!,
                            if (teacher.employeeCode != null)
                              '#${teacher.employeeCode}',
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (teacher.classTeacherOf != null ||
                  teacher.subjectsTaught != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (teacher.classTeacherOf != null)
                      _MetaPill(
                        icon: Icons.class_outlined,
                        text: 'Class Teacher: ${teacher.classTeacherOf}',
                      ),
                    if (teacher.subjectsTaught != null)
                      _MetaPill(
                        icon: Icons.menu_book_outlined,
                        text: teacher.subjectsTaught!,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      teacher.phone.isNotEmpty
                          ? teacher.phone
                          : (teacher.email.isNotEmpty
                                ? teacher.email
                                : 'View full profile'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  if (teacher.phone.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.call_outlined,
                        size: 18,
                        color: AppColors.tealDark,
                      ),
                      onPressed: onCall,
                      tooltip: 'Call',
                    ),
                  if (teacher.email.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.email_outlined,
                        size: 18,
                        color: AppColors.tealDark,
                      ),
                      onPressed: onEmail,
                      tooltip: 'Email',
                    ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.tealDark),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.deepForest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
