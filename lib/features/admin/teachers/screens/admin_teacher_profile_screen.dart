import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../model/admin_teacher_model.dart';
import '../provider/admin_teacher_provider.dart';

class AdminTeacherProfileScreen extends StatefulWidget {
  final String teacherId;
  final AdminTeacherSummary? initialSummary;

  const AdminTeacherProfileScreen({
    super.key,
    required this.teacherId,
    this.initialSummary,
  });

  @override
  State<AdminTeacherProfileScreen> createState() =>
      _AdminTeacherProfileScreenState();
}

class _AdminTeacherProfileScreenState extends State<AdminTeacherProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminTeacherProvider>().fetchTeacherDetail(widget.teacherId);
    });
  }

  Future<void> _launchContact(String scheme, String value) async {
    if (value.isEmpty || value == 'N/A') return;
    final clean = scheme == 'tel'
        ? value.replaceAll(RegExp(r'[^0-9+]'), '').trim()
        : value.trim();
    if (clean.isEmpty) return;
    try {
      await launchUrl(
        Uri(scheme: scheme, path: clean),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminTeacherProvider>();
    final detail = provider.selectedDetail;
    final summary = widget.initialSummary;

    final displayName = detail?.name ?? summary?.fullName ?? 'Teacher Profile';
    final displayRole = detail?.role ?? summary?.displayTitle ?? 'Teacher';
    final displayPhoto = detail?.photoUrl ?? summary?.avatarUrl;
    final isActive = detail?.isActive ?? summary?.isActive ?? true;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.deepForest),
        title: const Text(
          'Staff Profile',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.deepForest,
        onRefresh: () => provider.fetchTeacherDetail(widget.teacherId),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderCard(
              name: displayName,
              role: displayRole,
              department: detail?.department ?? summary?.department ?? 'Academic',
              empId: detail?.empId ?? summary?.employeeCode ?? 'N/A',
              photoUrl: displayPhoto,
              isActive: isActive,
              phone: detail?.phone ?? summary?.phone ?? '',
              email: detail?.email ?? summary?.email ?? '',
            ),
            const SizedBox(height: 14),
            if (provider.isLoadingDetail && detail == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                ),
              )
            else if (provider.detailError != null && detail == null)
              _buildErrorCard(provider)
            else if (detail != null) ...[
              _buildStatsRow(detail),
              const SizedBox(height: 14),
              _InfoSection(
                title: 'Teaching & Role',
                rows: [
                  ('Role', detail.roleName),
                  ('Designation', detail.role),
                  ('Department', detail.department),
                  ('Class Teacher Of', detail.classTeacherOf),
                  ('Subjects Taught', detail.subjectsTaught),
                  ('Employment Type', detail.employmentType),
                  ('Join Date', detail.joinDate),
                ],
              ),
              const SizedBox(height: 12),
              _InfoSection(
                title: 'Qualification & HR',
                rows: [
                  ('Employee Code', detail.empId),
                  ('Qualification', detail.qualification),
                  ('Specialization', detail.specialization),
                  if (detail.salary != 'N/A') ('Salary', detail.salary),
                  if (detail.citizenshipNo != 'N/A')
                    ('Citizenship No.', detail.citizenshipNo),
                ],
              ),
              const SizedBox(height: 12),
              _InfoSection(
                title: 'Contact & Address',
                rows: [
                  ('Username', detail.username),
                  ('Email', detail.email),
                  ('Phone', detail.phone),
                  if (detail.alternatePhone != 'N/A')
                    ('Alternate Phone', detail.alternatePhone),
                  ('Current Address', detail.address),
                  ('Permanent Address', detail.permanentAddress),
                  if (detail.formattedLocation != 'N/A')
                    ('Location', detail.formattedLocation),
                ],
              ),
              const SizedBox(height: 12),
              _InfoSection(
                title: 'Personal Details',
                rows: [
                  ('Gender', detail.gender),
                  ('Date of Birth', detail.dob),
                  ('Blood Group', detail.bloodGroup),
                  ('Marital Status', detail.maritalStatus),
                  ('Nationality', detail.nationality),
                  ('Languages', detail.language),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard({
    required String name,
    required String role,
    required String department,
    required String empId,
    required String? photoUrl,
    required bool isActive,
    required String phone,
    required String email,
  }) {
    final canCall = phone.isNotEmpty && phone != 'N/A';
    final canEmail = email.isNotEmpty && email != 'N/A';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppAvatar(
                imageUrl: photoUrl,
                fallbackText: name,
                radius: 32,
                fontSize: 20,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (isActive
                                        ? AppColors.successGreen
                                        : AppColors.adminAlertRed)
                                    .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isActive ? 'ACTIVE' : 'INACTIVE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isActive
                                  ? AppColors.successGreen
                                  : AppColors.adminAlertRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$role • $department',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.tealDark,
                      ),
                    ),
                    if (empId != 'N/A') ...[
                      const SizedBox(height: 2),
                      Text(
                        'Employee ID: $empId',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (canCall || canEmail) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (canCall)
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _launchContact('tel', phone),
                      icon: const Icon(Icons.call_outlined, size: 16),
                      label: const Text('Call', style: TextStyle(fontSize: 12.5)),
                    ),
                  ),
                if (canCall && canEmail) const SizedBox(width: 10),
                if (canEmail)
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _launchContact('mailto', email),
                      icon: const Icon(Icons.email_outlined, size: 16),
                      label: const Text('Email', style: TextStyle(fontSize: 12.5)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(AdminTeacherDetail detail) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            label: 'Classes',
            value: '${detail.assignedClassesCount}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'Subjects',
            value: '${detail.subjectsTaughtCount}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            label: 'Experience',
            value: '${detail.experienceYears} yr',
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard(AdminTeacherProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            provider.detailError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => provider.fetchTeacherDetail(widget.teacherId),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;

  const _InfoSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 126,
                    child: Text(
                      row.$1,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.$2,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
