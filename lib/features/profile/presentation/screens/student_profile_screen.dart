import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/student_profile_model.dart';
import '../../provider/profile_provider.dart';

class StudentProfileScreen extends StatefulWidget {
  final StudentProfileModel? student;
  final bool isOwnProfile;

  const StudentProfileScreen({
    super.key,
    this.student,
    this.isOwnProfile = true,
  });

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.student == null) {
        final prov = context.read<ProfileProvider>();
        final hasData = prov.hasProfile;
        prov.fetchProfile(silent: hasData);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty || raw == 'N/A') return '—';
    try {
      final parsed = DateTime.parse(raw);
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
      return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
    } catch (_) {
      return raw;
    }
  }

  void _copyToClipboard(String text, String label) {
    if (text.isEmpty || text == '—') return;
    Clipboard.setData(ClipboardData(text: text));
    AppSnackbar.showSuccess(context, '$label copied to clipboard');
  }

  Future<void> _launchPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    if (clean.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: clean);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(uri);
      }
    } catch (_) {
      try {
        await launchUrl(Uri.parse('tel:$clean'));
      } catch (_) {}
    }
  }

  Future<void> _launchEmail(String email) async {
    final clean = email.trim();
    if (clean.isEmpty) return;
    final uri = Uri(scheme: 'mailto', path: clean);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(uri);
      }
    } catch (_) {
      try {
        await launchUrl(Uri.parse('mailto:$clean'));
      } catch (_) {}
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Sign Out',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out of your account?',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      UiHelpers.showLoadingDialog(context, message: 'Signing out securely...');
      try {
        await context.read<AuthProvider>().logout();
        if (mounted) {
          context.read<ProfileProvider>().clear();
        }
      } finally {
        if (mounted) {
          UiHelpers.hideLoadingDialog(context);
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final studentData = widget.student ?? profileProvider.studentProfile;
    final fallbackUser = profileProvider.profile;

    final student =
        studentData ??
        (fallbackUser != null
            ? StudentProfileModel(
                id: fallbackUser.id,
                fullName: fallbackUser.fullName,
                email: fallbackUser.email,
                contactNo: fallbackUser.phone,
                profileImageUrl: fallbackUser.avatarUrl,
                status: fallbackUser.status,
                className: fallbackUser.designation,
                rollNumber: fallbackUser.title,
                institutionId: fallbackUser.institutionId,
                institutionName: fallbackUser.institutionName,
                institution: fallbackUser.institution,
              )
            : null);

    if (profileProvider.isLoading && student == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.deepForest,
            ),
          ),
        ),
      );
    }

    if (student == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.deepForest,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Student Profile',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: AppColors.border),
          ),
        ),
        body: _buildEmptyState(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Student Profile',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          if (widget.isOwnProfile)
            IconButton(
              icon: const Icon(
                Icons.logout_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
              tooltip: 'Sign Out',
              onPressed: _handleLogout,
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.deepForest,
        backgroundColor: Colors.white,
        onRefresh: () async {
          await profileProvider.fetchProfile();
        },
        child: NestedScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: [
                      _buildStudentHeaderCard(student),
                      const SizedBox(height: 10),
                      _buildTabPills(),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildAcademicsTab(student),
              _buildFamilyTab(student),
              _buildPersonalTab(student),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentHeaderCard(StudentProfileModel student) {
    String? avatarUrl = student.profileImageUrl?.trim();
    if (avatarUrl != null &&
        avatarUrl.isNotEmpty &&
        !avatarUrl.startsWith('http')) {
      avatarUrl =
          'https://edu.thenexaedu.com${avatarUrl.startsWith('/') ? '' : '/'}$avatarUrl';
    }

    final phone = student.contactNo ?? '';
    final parentPhone =
        student.fatherContact ??
        student.motherContact ??
        student.guardianContact ??
        '';
    final email = student.email ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with status indicator
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  AppAvatar(
                    imageUrl: avatarUrl,
                    fallbackText: student.fullName,
                    radius: 36,
                    fontSize: 24,
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: student.isActive
                          ? AppColors.successGreen
                          : Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Student Identity & Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            student.fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4EA),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            student.isActive ? 'ACTIVE' : 'INACTIVE',
                            style: const TextStyle(
                              color: Color(0xFF005C4A),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (student.className != null &&
                            student.className!.isNotEmpty)
                          student.className!,
                        if (student.sectionName != null &&
                            student.sectionName!.isNotEmpty)
                          'Sec ${student.sectionName}',
                        if (student.rollNumber != null &&
                            student.rollNumber!.isNotEmpty &&
                            student.rollNumber != '-')
                          'Roll #${student.rollNumber}',
                      ].join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.institutionName?.isNotEmpty == true
                          ? student.institutionName!
                          : 'NexaEdu Academic Campus',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 4 Metric Chips Row
          Row(
            children: [
              _buildMiniMetric(
                'ROLL',
                student.rollNumber?.isNotEmpty == true
                    ? student.rollNumber!
                    : '—',
                const Color(0xFF0F172A),
              ),
              _buildMiniMetric(
                'BLOOD',
                student.bloodGroup?.isNotEmpty == true
                    ? student.bloodGroup!
                    : '—',
                const Color(0xFFDC2626),
              ),
              _buildMiniMetric(
                'ATTENDANCE',
                '${student.presentDays ?? "0"} Days',
                const Color(0xFF008565),
              ),
              _buildMiniMetric(
                'TRANSPORT',
                student.transportRoute?.isNotEmpty == true
                    ? student.transportRoute!
                    : '—',
                const Color(0xFF0F172A),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 8),

          // Quick Action Row
          Row(
            children: [
              Expanded(
                child: _buildActionPill(
                  icon: Icons.phone_outlined,
                  label: 'Student',
                  enabled: phone.isNotEmpty,
                  color: AppColors.deepForest,
                  bgColor: Colors.white,
                  onTap: () => _launchPhone(phone),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionPill(
                  icon: Icons.family_restroom_outlined,
                  label: 'Parent',
                  enabled: parentPhone.isNotEmpty,
                  color: AppColors.deepForest,
                  bgColor: Colors.white,
                  onTap: () => _launchPhone(parentPhone),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildActionPill(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  enabled: email.isNotEmpty,
                  color: AppColors.deepForest,
                  bgColor: Colors.white,
                  onTap: () => _launchEmail(email),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionPill({
    required IconData icon,
    required String label,
    required bool enabled,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: enabled ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: enabled ? color : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: enabled ? color : const Color(0xFF94A3B8),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // --- Segmented Tab Pills ---
  Widget _buildTabPills() {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(3),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.deepForest,
          borderRadius: BorderRadius.circular(4),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF64748B),
        labelStyle: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(text: 'Academics'),
          Tab(text: 'Parents & Family'),
          Tab(text: 'Personal Details'),
        ],
      ),
    );
  }

  // --- TAB 1: Academics ---
  Widget _buildAcademicsTab(StudentProfileModel student) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
      child: Column(
        children: [
          // Dues alert if any
          if (student.previousDue != null &&
              student.previousDue!.isNotEmpty) ...[
            _buildDuesBanner(student.previousDue!),
            const SizedBox(height: 10),
          ],

          _buildSectionCard(
            title: 'Enrollment & Academic Record',
            icon: Icons.school_rounded,
            iconColor: AppColors.deepForest,
            children: [
              _buildDetailTile(
                icon: Icons.class_outlined,
                label: 'Class & Section',
                value: student.displayClassSection.isNotEmpty
                    ? student.displayClassSection
                    : '—',
              ),
              _buildDetailTile(
                icon: Icons.numbers_rounded,
                label: 'Roll Number',
                value: student.rollNumber?.isNotEmpty == true
                    ? student.rollNumber!
                    : '—',
                onCopy: () =>
                    _copyToClipboard(student.rollNumber ?? '', 'Roll Number'),
              ),
              _buildDetailTile(
                icon: Icons.pin_outlined,
                label: 'Registration / ID No.',
                value: student.registrationNumber?.isNotEmpty == true
                    ? student.registrationNumber!
                    : '—',
                onCopy: () => _copyToClipboard(
                  student.registrationNumber ?? '',
                  'Registration No.',
                ),
              ),
              _buildDetailTile(
                icon: Icons.qr_code_2_rounded,
                label: 'IEMIS Code',
                value: student.iemisCode?.isNotEmpty == true
                    ? student.iemisCode!
                    : '—',
                onCopy: () =>
                    _copyToClipboard(student.iemisCode ?? '', 'IEMIS Code'),
              ),
              _buildDetailTile(
                icon: Icons.category_outlined,
                label: 'Caste Category',
                value: student.category?.isNotEmpty == true
                    ? student.category!
                    : 'General',
              ),
              if (student.motherTongue != null &&
                  student.motherTongue!.isNotEmpty)
                _buildDetailTile(
                  icon: Icons.language_rounded,
                  label: 'Mother Tongue',
                  value: student.motherTongue!,
                ),
              if (student.disabilityType != null &&
                  student.disabilityType!.isNotEmpty &&
                  student.disabilityType!.toUpperCase() != 'NONE')
                _buildDetailTile(
                  icon: Icons.accessible_rounded,
                  label: 'Disability Status',
                  value: student.disabilityType!,
                ),
              if (student.scholarshipType != null &&
                  student.scholarshipType!.isNotEmpty &&
                  student.scholarshipType!.toUpperCase() != 'NONE')
                _buildDetailTile(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Scholarship',
                  value: student.scholarshipType!,
                ),
              if (student.hasEcdExperience == true)
                _buildDetailTile(
                  icon: Icons.child_care_rounded,
                  label: 'ECD Experience',
                  value: 'Yes (Grade 1 Flash I)',
                ),
              _buildDetailTile(
                icon: Icons.menu_book_outlined,
                label: 'Program / Stream',
                value: student.program?.isNotEmpty == true
                    ? student.program!
                    : 'Regular',
              ),
              if (student.sourceOfStudent != null &&
                  student.sourceOfStudent!.isNotEmpty)
                _buildDetailTile(
                  icon: Icons.input_rounded,
                  label: 'Source of Student',
                  value: student.sourceOfStudent!,
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --- TAB 2: Parents & Family ---
  Widget _buildFamilyTab(StudentProfileModel student) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
      child: Column(
        children: [
          // Father Card
          _buildParentTile(
            relationship: 'Father',
            name: student.fatherName,
            phone: student.fatherContact,
            avatarIcon: Icons.man_rounded,
            badgeColor: const Color(0xFF0284C7),
          ),
          const SizedBox(height: 10),

          // Mother Card
          _buildParentTile(
            relationship: 'Mother',
            name: student.motherName,
            phone: student.motherContact,
            avatarIcon: Icons.woman_rounded,
            badgeColor: const Color(0xFFD946EF),
          ),
          const SizedBox(height: 10),

          // Guardian Card (if provided)
          if (student.guardianName != null && student.guardianName!.isNotEmpty)
            _buildParentTile(
              relationship: 'Guardian',
              name: student.guardianName,
              phone: student.guardianContact,
              avatarIcon: Icons.supervised_user_circle_rounded,
              badgeColor: const Color(0xFFD97706),
            ),
        ],
      ),
    );
  }

  // --- TAB 3: Personal & Address ---
  Widget _buildPersonalTab(StudentProfileModel student) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
      child: Column(
        children: [
          _buildSectionCard(
            title: 'Personal Information',
            icon: Icons.person_rounded,
            iconColor: const Color(0xFF7C3AED),
            children: [
              _buildDetailTile(
                icon: Icons.badge_outlined,
                label: 'Full Name',
                value: student.fullName,
              ),
              _buildDetailTile(
                icon: Icons.transgender_rounded,
                label: 'Gender',
                value: student.gender?.isNotEmpty == true
                    ? student.gender!
                    : '—',
              ),
              _buildDetailTile(
                icon: Icons.cake_outlined,
                label: 'Date of Birth (AD)',
                value: _formatDate(student.dob),
              ),
              _buildDetailTile(
                icon: Icons.calendar_month_outlined,
                label: 'Nepali DOB (BS)',
                value: student.nepaliDob?.isNotEmpty == true
                    ? student.nepaliDob!
                    : '—',
              ),
              _buildDetailTile(
                icon: Icons.water_drop_outlined,
                label: 'Blood Group',
                value: student.bloodGroup?.isNotEmpty == true
                    ? student.bloodGroup!
                    : '—',
              ),
              _buildDetailTile(
                icon: Icons.phone_android_rounded,
                label: 'Student Phone',
                value: student.contactNo?.isNotEmpty == true
                    ? student.contactNo!
                    : '—',
                onTap: student.contactNo != null
                    ? () => _launchPhone(student.contactNo!)
                    : null,
              ),
              if (student.email != null && student.email!.isNotEmpty)
                _buildDetailTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email Address',
                  value: student.email!,
                  onTap: () => _launchEmail(student.email!),
                ),
            ],
          ),
          const SizedBox(height: 10),

          _buildSectionCard(
            title: 'Address & Residence',
            icon: Icons.location_on_rounded,
            iconColor: const Color(0xFF0284C7),
            children: [
              _buildDetailTile(
                icon: Icons.home_outlined,
                label: 'Current Address',
                value: student.currentAddress?.isNotEmpty == true
                    ? student.currentAddress!
                    : '—',
                onCopy: () => _copyToClipboard(
                  student.currentAddress ?? '',
                  'Current Address',
                ),
              ),
              _buildDetailTile(
                icon: Icons.location_city_rounded,
                label: 'Permanent Address',
                value: student.permanentAddress?.isNotEmpty == true
                    ? student.permanentAddress!
                    : '—',
                onCopy: () => _copyToClipboard(
                  student.permanentAddress ?? '',
                  'Permanent Address',
                ),
              ),
              _buildDetailTile(
                icon: Icons.map_outlined,
                label: 'District & Province',
                value: [
                  if (student.district != null && student.district!.isNotEmpty)
                    student.district!,
                  if (student.province != null && student.province!.isNotEmpty)
                    student.province!,
                ].join(', '),
              ),
              _buildDetailTile(
                icon: Icons.holiday_village_outlined,
                label: 'Municipality / Ward',
                value: [
                  if (student.city != null && student.city!.isNotEmpty)
                    student.city!,
                  if (student.wardNo != null && student.wardNo!.isNotEmpty)
                    'Ward ${student.wardNo}',
                ].join(' • '),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- UI Components ---
  Widget _buildDuesBanner(String dueAmount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFDC2626),
                size: 18,
              ),
              SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Outstanding Due Balance',
                    style: TextStyle(
                      color: Color(0xFF991B1B),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Unpaid tuition/invoices pending',
                    style: TextStyle(color: Color(0xFFB91C1C), fontSize: 10.5),
                  ),
                ],
              ),
            ],
          ),
          Text(
            dueAmount,
            style: const TextStyle(
              color: Color(0xFFDC2626),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParentTile({
    required String relationship,
    required String? name,
    required String? phone,
    required IconData avatarIcon,
    required Color badgeColor,
  }) {
    final hasPhone =
        phone != null &&
        phone.trim().isNotEmpty &&
        phone != '—' &&
        phone != 'N/A';
    final displayName =
        (name != null && name.trim().isNotEmpty && name != 'N/A')
        ? name.trim()
        : '—';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Color(0xFF0F172A),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        relationship.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (hasPhone) ...[
                  const SizedBox(height: 1),
                  Text(
                    phone,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Action Button
          if (hasPhone)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF005C4A),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.phone_rounded, size: 13),
              label: const Text(
                'Call',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
              onPressed: () => _launchPhone(phone),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(icon, size: 14, color: const Color(0xFF005C4A)),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    VoidCallback? onCopy,
  }) {
    final display = value.trim().isEmpty ? '—' : value.trim();

    return InkWell(
      onTap: onTap ?? onCopy,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2.0),
        child: Row(
          children: [
            Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      display,
                      style: TextStyle(
                        color: onTap != null
                            ? const Color(0xFF0284C7)
                            : const Color(0xFF0F172A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onCopy != null) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.copy_rounded,
                      size: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.person_off_outlined,
                size: 32,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Student Data',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Profile details could not be found.',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
