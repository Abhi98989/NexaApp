import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/student_profile_model.dart';
import '../../provider/profile_provider.dart';
import '../widgets/profile_minimal_widgets.dart';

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
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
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
        toolbarHeight: 50,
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
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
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
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
    final resolvedAvatar = ApiEndpoints.resolveUrl(student.profileImageUrl);
    final avatarUrl = resolvedAvatar.isNotEmpty ? resolvedAvatar : null;
    final canPreviewAvatar = resolvePreviewablePhotoUrl(avatarUrl) != null;

    final phone = student.contactNo ?? '';
    final parentPhone =
        student.fatherContact ??
        student.motherContact ??
        student.guardianContact ??
        '';
    final email = student.email ?? '';

    final subtitleParts = [
      if (student.className != null && student.className!.isNotEmpty)
        student.className!,
      if (student.sectionName != null && student.sectionName!.isNotEmpty)
        'Sec ${student.sectionName}',
      if (student.rollNumber != null &&
          student.rollNumber!.isNotEmpty &&
          student.rollNumber != '-')
        'Roll #${student.rollNumber}',
    ];

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            children: [
              // Centered framed avatar with status dot
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: canPreviewAvatar
                    ? () => openProfilePhotoFullscreen(
                        context,
                        imageUrl: avatarUrl,
                        title: student.fullName,
                      )
                    : null,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.deepForest.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                      ),
                      child: AppAvatar(
                        imageUrl: avatarUrl,
                        fallbackText: student.fullName,
                        radius: 36,
                        fontSize: 22,
                      ),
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
              ),
              const SizedBox(height: 8),

              // Centered student name
              Text(
                student.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              if (subtitleParts.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitleParts.join(' • '),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // Status & school pills
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  ProfilePillBadge(
                    label: student.isActive ? 'ACTIVE' : 'INACTIVE',
                    icon: student.isActive
                        ? Icons.verified_rounded
                        : Icons.pause_circle_outline_rounded,
                    color: student.isActive
                        ? AppColors.deepForest
                        : const Color(0xFFB91C1C),
                    backgroundColor: student.isActive
                        ? AppColors.deepForest.withValues(alpha: 0.08)
                        : const Color(0xFFFEE2E2),
                  ),
                  if (student.institutionName?.isNotEmpty == true)
                    ProfilePillBadge(
                      label: student.institutionName!,
                      icon: Icons.account_balance_outlined,
                      color: const Color(0xFF334155),
                      backgroundColor: const Color(0xFFF8FAFC),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Quick Action Row
              Row(
                children: [
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.phone_outlined,
                      label: 'Student',
                      enabled: phone.isNotEmpty,
                      onTap: () => _launchPhone(phone),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.family_restroom_outlined,
                      label: 'Parent',
                      enabled: parentPhone.isNotEmpty,
                      onTap: () => _launchPhone(parentPhone),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      enabled: email.isNotEmpty,
                      onTap: () => _launchEmail(email),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 4-Column Single-Row Stat Grid
        ProfileStatGrid(
          rows: [
            [
              ProfileStatItem(
                label: 'Roll',
                value: student.rollNumber?.isNotEmpty == true
                    ? student.rollNumber!
                    : '—',
              ),
              ProfileStatItem(
                label: 'Blood',
                value: student.bloodGroup?.isNotEmpty == true
                    ? student.bloodGroup!
                    : '—',
                valueColor: const Color(0xFFDC2626),
              ),
              ProfileStatItem(
                label: 'Attendance',
                value: '${student.presentDays ?? "0"}d',
                valueColor: AppColors.deepForest,
              ),
              ProfileStatItem(
                label: 'Transport',
                value: student.transportRoute?.isNotEmpty == true
                    ? student.transportRoute!
                    : '—',
              ),
            ],
          ],
        ),
      ],
    );
  }

  // --- Segmented Tab Pills ---
  Widget _buildTabPills() {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(3),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.deepForest,
          borderRadius: BorderRadius.circular(6),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF64748B),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(text: 'Academics'),
          Tab(text: 'Family'),
          Tab(text: 'Personal'),
        ],
      ),
    );
  }

  // --- TAB 1: Academics ---
  Widget _buildAcademicsTab(StudentProfileModel student) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          // Dues alert if any
          if (student.previousDue != null &&
              student.previousDue!.isNotEmpty) ...[
            _buildDuesBanner(student.previousDue!),
            const SizedBox(height: 10),
          ],

          ProfileSectionGroup(
            title: 'Enrollment & Academic Record',
            children: [
              ProfileInfoRow(
                icon: Icons.class_outlined,
                label: 'Class & Section',
                value: student.displayClassSection.isNotEmpty
                    ? student.displayClassSection
                    : '—',
              ),
              ProfileInfoRow(
                icon: Icons.numbers_rounded,
                label: 'Roll Number',
                value: student.rollNumber?.isNotEmpty == true
                    ? student.rollNumber!
                    : '—',
                onCopy: student.rollNumber?.isNotEmpty == true
                    ? () =>
                        _copyToClipboard(student.rollNumber!, 'Roll Number')
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.pin_outlined,
                label: 'Registration / ID No.',
                value: student.registrationNumber?.isNotEmpty == true
                    ? student.registrationNumber!
                    : '—',
                onCopy: student.registrationNumber?.isNotEmpty == true
                    ? () => _copyToClipboard(
                          student.registrationNumber!,
                          'Registration No.',
                        )
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.qr_code_2_rounded,
                label: 'IEMIS Code',
                value: student.iemisCode?.isNotEmpty == true
                    ? student.iemisCode!
                    : '—',
                onCopy: student.iemisCode?.isNotEmpty == true
                    ? () => _copyToClipboard(student.iemisCode!, 'IEMIS Code')
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.category_outlined,
                label: 'Caste Category',
                value: student.category?.isNotEmpty == true
                    ? student.category!
                    : 'General',
              ),
              if (student.motherTongue != null &&
                  student.motherTongue!.isNotEmpty)
                ProfileInfoRow(
                  icon: Icons.language_rounded,
                  label: 'Mother Tongue',
                  value: student.motherTongue!,
                ),
              if (student.disabilityType != null &&
                  student.disabilityType!.isNotEmpty &&
                  student.disabilityType!.toUpperCase() != 'NONE')
                ProfileInfoRow(
                  icon: Icons.accessible_rounded,
                  label: 'Disability Status',
                  value: student.disabilityType!,
                ),
              if (student.scholarshipType != null &&
                  student.scholarshipType!.isNotEmpty &&
                  student.scholarshipType!.toUpperCase() != 'NONE')
                ProfileInfoRow(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Scholarship',
                  value: student.scholarshipType!,
                ),
              if (student.hasEcdExperience == true)
                const ProfileInfoRow(
                  icon: Icons.child_care_rounded,
                  label: 'ECD Experience',
                  value: 'Yes (Grade 1 Flash I)',
                ),
              ProfileInfoRow(
                icon: Icons.menu_book_outlined,
                label: 'Program / Stream',
                value: student.program?.isNotEmpty == true
                    ? student.program!
                    : 'Regular',
              ),
              if (student.sourceOfStudent != null &&
                  student.sourceOfStudent!.isNotEmpty)
                ProfileInfoRow(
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: ProfileSectionGroup(
        title: 'Parents & Guardians',
        children: [
          _buildParentTile(
            relationship: 'Father',
            name: student.fatherName,
            phone: student.fatherContact,
          ),
          _buildParentTile(
            relationship: 'Mother',
            name: student.motherName,
            phone: student.motherContact,
          ),
          if (student.guardianName != null && student.guardianName!.isNotEmpty)
            _buildParentTile(
              relationship: 'Guardian',
              name: student.guardianName,
              phone: student.guardianContact,
            ),
        ],
      ),
    );
  }

  // --- TAB 3: Personal & Address ---
  Widget _buildPersonalTab(StudentProfileModel student) {
    final hasPhone =
        student.contactNo != null && student.contactNo!.trim().isNotEmpty;
    final hasEmail =
        student.email != null && student.email!.trim().isNotEmpty;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          ProfileSectionGroup(
            title: 'Personal Information',
            children: [
              ProfileInfoRow(
                icon: Icons.badge_outlined,
                label: 'Full Name',
                value: student.fullName,
              ),
              ProfileInfoRow(
                icon: Icons.transgender_rounded,
                label: 'Gender',
                value: student.gender?.isNotEmpty == true
                    ? student.gender!
                    : '—',
              ),
              ProfileInfoRow(
                icon: Icons.cake_outlined,
                label: 'Date of Birth (AD)',
                value: _formatDate(student.dob),
              ),
              ProfileInfoRow(
                icon: Icons.calendar_month_outlined,
                label: 'Nepali DOB (BS)',
                value: student.nepaliDob?.isNotEmpty == true
                    ? student.nepaliDob!
                    : '—',
              ),
              ProfileInfoRow(
                icon: Icons.water_drop_outlined,
                label: 'Blood Group',
                value: student.bloodGroup?.isNotEmpty == true
                    ? student.bloodGroup!
                    : '—',
                valueColor: student.bloodGroup?.isNotEmpty == true
                    ? const Color(0xFFDC2626)
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.phone_android_rounded,
                label: 'Student Phone',
                value: hasPhone ? student.contactNo! : '—',
                isPhone: hasPhone,
                onTap: hasPhone ? () => _launchPhone(student.contactNo!) : null,
              ),
              if (hasEmail)
                ProfileInfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email Address',
                  value: student.email!,
                  onTap: () => _launchEmail(student.email!),
                ),
            ],
          ),
          const SizedBox(height: 14),

          ProfileSectionGroup(
            title: 'Address & Residence',
            children: [
              ProfileInfoRow(
                icon: Icons.home_outlined,
                label: 'Current Address',
                value: student.currentAddress?.isNotEmpty == true
                    ? student.currentAddress!
                    : '—',
                onCopy: student.currentAddress?.isNotEmpty == true
                    ? () => _copyToClipboard(
                          student.currentAddress!,
                          'Current Address',
                        )
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.location_city_rounded,
                label: 'Permanent Address',
                value: student.permanentAddress?.isNotEmpty == true
                    ? student.permanentAddress!
                    : '—',
                onCopy: student.permanentAddress?.isNotEmpty == true
                    ? () => _copyToClipboard(
                          student.permanentAddress!,
                          'Permanent Address',
                        )
                    : null,
              ),
              ProfileInfoRow(
                icon: Icons.map_outlined,
                label: 'District & Province',
                value: [
                  if (student.district != null && student.district!.isNotEmpty)
                    student.district!,
                  if (student.province != null && student.province!.isNotEmpty)
                    student.province!,
                ].join(', '),
              ),
              ProfileInfoRow(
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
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
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Unpaid tuition/invoices pending',
                    style: TextStyle(color: Color(0xFFB91C1C), fontSize: 11),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.07),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.deepForest.withValues(alpha: 0.18),
              ),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.deepForest,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  relationship.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (hasPhone) ...[
                  const SizedBox(height: 2),
                  Text(
                    phone,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (hasPhone)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.deepForest,
                side: BorderSide(
                  color: AppColors.deepForest.withValues(alpha: 0.25),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.phone_outlined, size: 14),
              label: const Text(
                'Call',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              onPressed: () => _launchPhone(phone),
            ),
        ],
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
