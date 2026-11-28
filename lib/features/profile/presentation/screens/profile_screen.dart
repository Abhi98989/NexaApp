import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/profile_model.dart';
import '../../provider/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  final int initialTab;
  const ProfileScreen({super.key, this.initialTab = 0});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileProvider _provider;
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final prov = context.read<ProfileProvider>();
        final hasData = prov.hasProfile;
        prov.fetchProfile(silent: hasData);
      }
    });
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty || raw == 'N/A') return 'N/A';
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

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {}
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
            fontSize: 18,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out of your account?',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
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
          _provider.clear();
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
    _provider = context.watch<ProfileProvider>();
    final profile = _provider.profile;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: (!_provider.hasProfile && _provider.isLoading)
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.deepForest),
              )
            : _provider.errorMessage != null && profile == null
            ? _buildErrorState()
            : profile == null
            ? const Center(child: Text('No profile data available.'))
            : RefreshIndicator(
                color: AppColors.deepForest,
                onRefresh: () => _provider.fetchProfile(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 12.0,
                      right: 12.0,
                      top: 8.0,
                      bottom: 30.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top AppBar
                        _buildAppBar(),
                        const SizedBox(height: 12),

                        // Tab Selector (My Profile vs School Profile)
                        _buildTabSelector(),
                        const SizedBox(height: 14),

                        if (_selectedTab == 0) ...[
                          // Profile Main Card (Header)
                          _buildProfileCard(profile),
                          const SizedBox(height: 14),

                          // KPI Metrics (6 Cards in grid)
                          _buildKpiMetricsGrid(profile),
                          const SizedBox(height: 14),

                          // Card 1: Professional Information
                          _buildProfessionalInfoCard(profile),
                          const SizedBox(height: 14),

                          // Card 2: Personal Details
                          _buildPersonalDetailsCard(profile),
                          const SizedBox(height: 14),

                          // Card 3: Contact Information
                          _buildContactInfoCard(profile),
                          const SizedBox(height: 14),

                          // Card 4: Academic Assignment (for Teachers)
                          if (profile.role == UserRole.teacher ||
                              profile.subjectsTaught != null ||
                              profile.classTeacherOf != null)
                            _buildAcademicAssignmentCard(profile),
                          if (profile.role == UserRole.teacher ||
                              profile.subjectsTaught != null ||
                              profile.classTeacherOf != null)
                            const SizedBox(height: 14),

                          // Settings List & Logout
                          _buildSettingsSection(),
                        ] else ...[
                          // Tab 1: Full School Profile View (Matching Web UI)
                          _buildSchoolProfileTab(profile),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              _provider.errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _provider.fetchProfile,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.deepForest,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'Profile',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        // Role badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EA),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _provider.role.icon,
                size: 13,
                color: const Color(0xFF005C4A),
              ),
              const SizedBox(width: 4),
              Text(
                _provider.role.label,
                style: const TextStyle(
                  color: Color(0xFF005C4A),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              icon: Icons.person_outline_rounded,
              label: 'Personal Profile',
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _TabButton(
              icon: Icons.account_balance_outlined,
              label: 'School Profile',
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(UserProfile profile) {
    final avatarUrl = profile.avatarUrl;
    final initials = profile.fullName.isNotEmpty
        ? profile.fullName
              .trim()
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0] : '')
              .take(2)
              .join()
        : 'U';

    final designation =
        profile.designation ??
        profile.title ??
        (profile.role == UserRole.teacher ? 'Teacher' : profile.role.label);

    final department = profile.department ?? 'Academic';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with online status dot
              Stack(
                children: [
                  AppAvatar(
                    imageUrl: avatarUrl,
                    fallbackText: initials,
                    radius: 28,
                    fontSize: 20,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: profile.isVerified
                            ? AppColors.successGreen
                            : Colors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Name, designation, employee ID
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.fullName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.deepForest,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$designation • $department',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Badges row
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (profile.employeeId != null &&
                            profile.employeeId!.isNotEmpty &&
                            profile.employeeId != 'N/A')
                          _Badge(
                            label: profile.employeeId!,
                            icon: Icons.badge_outlined,
                            color: AppColors.deepForest,
                            bgColor: AppColors.deepForest.withValues(
                              alpha: 0.08,
                            ),
                          ),
                        _Badge(
                          label: profile.status.toUpperCase(),
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.successGreen,
                          bgColor: AppColors.successGreen.withValues(
                            alpha: 0.12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),

          // Contact shortcuts row
          Row(
            children: [
              if (profile.email.isNotEmpty)
                Expanded(
                  child: InkWell(
                    onTap: () => _launchUrl('mailto:${profile.email}'),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              profile.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.deepForest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (profile.phone != null && profile.phone!.isNotEmpty)
                InkWell(
                  onTap: () => _launchUrl('tel:${profile.phone}'),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          profile.phone!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.deepForest,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiMetricsGrid(UserProfile profile) {
    final assignedClasses = profile.totalClasses ?? 1;
    final subjectsCount = profile.subjectsTaught != null &&
            profile.subjectsTaught!.trim().isNotEmpty
        ? profile.subjectsTaught!.split(',').length
        : profile.subjects.length;
    final experience = profile.experienceYears != null
        ? '${profile.experienceYears} Yrs'
        : '—';
    final attendanceRate = profile.attendanceCompletion != null
        ? '${(profile.attendanceCompletion! * 100).toInt()}%'
        : '—';
    final periods = profile.weeklyPeriods != null
        ? '${profile.weeklyPeriods}/wk'
        : '—';
    final pendingTasks = profile.pendingTasks ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 16) / 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.class_outlined,
              label: 'Classes',
              value: '$assignedClasses',
              color: const Color(0xFF0B3D2E),
            ),
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.menu_book_outlined,
              label: 'Subjects',
              value: '$subjectsCount',
              color: const Color(0xFF1E5631),
            ),
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.work_history_outlined,
              label: 'Experience',
              value: experience,
              color: const Color(0xFF2E7D32),
            ),
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.fact_check_outlined,
              label: 'Attendance',
              value: attendanceRate,
              color: const Color(0xFF388E3C),
            ),
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.schedule_outlined,
              label: 'Periods',
              value: periods,
              color: const Color(0xFF43A047),
            ),
            _KpiMetricCard(
              width: itemWidth,
              icon: Icons.task_alt_outlined,
              label: 'Pending',
              value: '$pendingTasks',
              color: pendingTasks > 0 ? Colors.orange : const Color(0xFF4CAF50),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfessionalInfoCard(UserProfile profile) {
    return _SectionCard(
      title: 'Professional Information',
      icon: Icons.business_center_outlined,
      children: [
        _DetailRow(
          label: 'Employee ID',
          value: profile.employeeId ?? 'EMP-3524',
        ),
        _DetailRow(
          label: 'Department',
          value: profile.department ?? '—',
        ),
        _DetailRow(
          label: 'Designation',
          value: profile.designation ?? profile.title ?? '—',
        ),
        _DetailRow(
          label: 'Qualification',
          value: profile.qualification ?? '—',
        ),
        _DetailRow(
          label: 'Specialization',
          value: profile.specialization ?? '—',
        ),
        _DetailRow(
          label: 'Joining Date',
          value: _formatDate(profile.joinedDate),
        ),
        _DetailRow(
          label: 'Employment Type',
          value: profile.employmentType ?? '—',
        ),
        _DetailRow(
          label: 'Account Status',
          value: profile.status,
          valueColor: profile.isVerified ? AppColors.successGreen : null,
        ),
      ],
    );
  }

  Widget _buildPersonalDetailsCard(UserProfile profile) {
    return _SectionCard(
      title: 'Personal Details',
      icon: Icons.person_pin_outlined,
      children: [
        _DetailRow(label: 'Full Name', value: profile.fullName),
        _DetailRow(label: 'Gender', value: profile.gender ?? '—'),
        _DetailRow(
          label: 'Date of Birth',
          value: _formatDate(profile.dob),
        ),
        _DetailRow(
          label: 'Nationality',
          value: profile.nationality ?? '—',
        ),
        _DetailRow(label: 'Blood Group', value: profile.bloodGroup ?? '—'),
        _DetailRow(
          label: 'Marital Status',
          value: profile.maritalStatus ?? '—',
        ),
        _DetailRow(
          label: 'Languages',
          value: profile.language ?? '—',
        ),
        _DetailRow(
          label: 'Current Address',
          value: profile.address ?? '—',
        ),
      ],
    );
  }

  Widget _buildContactInfoCard(UserProfile profile) {
    return _SectionCard(
      title: 'Contact Information',
      icon: Icons.contact_phone_outlined,
      children: [
        _DetailRow(
          label: 'Mobile Phone',
          value: profile.phone ?? 'Not provided',
          isPhone: profile.phone != null && profile.phone!.isNotEmpty,
          onTap: profile.phone != null && profile.phone!.isNotEmpty
              ? () => _launchUrl('tel:${profile.phone}')
              : null,
        ),
        if (profile.alternatePhone != null &&
            profile.alternatePhone!.isNotEmpty &&
            profile.alternatePhone != 'N/A')
          _DetailRow(
            label: 'Alternate Phone',
            value: profile.alternatePhone!,
            isPhone: true,
            onTap: () => _launchUrl('tel:${profile.alternatePhone}'),
          ),
        _DetailRow(
          label: 'Official Email',
          value: profile.email,
          isEmail: true,
          onTap: () => _launchUrl('mailto:${profile.email}'),
        ),
        if (profile.permanentAddress != null &&
            profile.permanentAddress!.isNotEmpty &&
            profile.permanentAddress != 'N/A')
          _DetailRow(
            label: 'Permanent Address',
            value: profile.permanentAddress!,
          ),
        if (profile.address != null &&
            profile.address!.isNotEmpty &&
            profile.address != 'N/A')
          _DetailRow(label: 'Current Address', value: profile.address!),
      ],
    );
  }

  Widget _buildAcademicAssignmentCard(UserProfile profile) {
    final classTeacher = profile.classTeacherOf ?? '—';
    final subjects = profile.subjectsTaught ?? '—';

    return _SectionCard(
      title: 'Academic Assignment',
      icon: Icons.school_outlined,
      children: [
        _DetailRow(label: 'Class Teacher Of', value: classTeacher),
        _DetailRow(label: 'Subjects Taught', value: subjects),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // School Profile Tab View (Exact 1:1 match with Web UI at /profile?tab=school)
  // ---------------------------------------------------------------------------
  Widget _buildSchoolProfileTab(UserProfile profile) {
    final inst = profile.institution;
    final schoolName = inst?.name ?? profile.institutionName ?? 'School Name';
    final logoUrl = inst?.logoUrl ?? profile.institutionLogo;
    final email = inst?.officialEmail ?? profile.schoolOfficialEmail ?? 'N/A';
    final phone = inst?.officialPhone ?? profile.schoolOfficialPhone ?? 'N/A';
    final estYear = inst?.establishedYear ?? profile.schoolEstablishedYear;
    final panNo = inst?.panVatNumber ?? profile.schoolPanNumber ?? '—';
    final regNo = inst?.registrationNumber ?? profile.schoolRegNumber ?? '—';
    final street = inst?.address ?? profile.schoolAddress ?? '—';
    final region = inst?.region ?? profile.schoolRegion ?? '—';
    final district = inst?.district ?? profile.schoolDistrict ?? '—';
    final city = inst?.city ?? profile.schoolCity ?? '—';
    final ward = inst?.ward ?? profile.schoolWard ?? '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main School Info Card matching Web "Institution Details"
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Institution Details',
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (inst?.subscriptionStatus != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        inst!.subscriptionStatus!.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.successGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // School Logo row matching Web UI
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.tealDark.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: logoUrl != null && logoUrl.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.contain,
                            memCacheWidth: 140,
                            memCacheHeight: 140,
                            errorWidget: const Icon(
                              Icons.school_rounded,
                              color: AppColors.deepForest,
                              size: 28,
                            ),
                          )
                        : const Icon(
                            Icons.school_rounded,
                            color: AppColors.deepForest,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'School Logo',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        inst?.institutionCode ?? 'Official Registered Seal',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 14),

              // Fields in 2-column or full layout matching web
              _WebFormField(label: 'School Name', value: schoolName),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _WebFormField(
                      label: 'Official Email',
                      value: email,
                      icon: Icons.email_outlined,
                      onTap: email != 'N/A'
                          ? () => _launchUrl('mailto:$email')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _WebFormField(
                      label: 'Official Phone',
                      value: phone,
                      icon: Icons.phone_outlined,
                      onTap: phone != 'N/A'
                          ? () => _launchUrl('tel:$phone')
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _WebFormField(
                      label: 'Established Year',
                      value: estYear != null && estYear.isNotEmpty
                          ? _formatDate(estYear)
                          : 'mm/dd/yyyy',
                      icon: Icons.calendar_today_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _WebFormField(
                      label: 'Registration Number',
                      value: regNo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              _WebFormField(label: 'PAN / VAT Number', value: panNo),

              const SizedBox(height: 20),

              // Subheading: Location Address
              const Text(
                'Location Address',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              _WebFormField(label: 'Street Address', value: street),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _WebFormField(
                      label: 'Region / Province',
                      value: region,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WebFormField(label: 'District', value: district),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _WebFormField(
                      label: 'City / Municipality',
                      value: city,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: _WebFormField(label: 'Ward No.', value: ward),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Quick Actions Card (Call School, Email School, Copy Info)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quick School Contact',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (phone != 'N/A')
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _launchUrl('tel:$phone'),
                        icon: const Icon(Icons.phone, size: 16),
                        label: const Text(
                          'Call School',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  if (phone != 'N/A' && email != 'N/A')
                    const SizedBox(width: 8),
                  if (email != 'N/A')
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepForest,
                          side: const BorderSide(color: AppColors.deepForest),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _launchUrl('mailto:$email'),
                        icon: const Icon(Icons.email_outlined, size: 16),
                        label: const Text(
                          'Email',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.cream,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.deepForest,
                    ),
                    onPressed: () {
                      final dossier =
                          '$schoolName\n'
                          'Email: $email\n'
                          'Phone: $phone\n'
                          'Address: $street, Ward $ward, $city, $district, $region';
                      Clipboard.setData(ClipboardData(text: dossier));
                      AppSnackbar.showSuccess(
                        context,
                        'School details copied to clipboard!',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    final settingsList = [
      _SettingItem(
        icon: Icons.notifications_none_rounded,
        title: 'Notification Preferences',
        subtitle: 'Manage push notification permissions & alerts',
        onTap: _showNotificationPreferencesSheet,
      ),
      _SettingItem(
        icon: Icons.help_outline_rounded,
        title: 'Help & Support',
        subtitle: 'Contact school administration for account & support',
        onTap: _showHelpSupportSheet,
      ),
      _SettingItem(
        icon: Icons.logout_rounded,
        title: 'Sign Out',
        subtitle: 'Sign out from your account',
        isDestructive: true,
        onTap: _handleLogout,
      ),
    ];
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: settingsList.length,
        separatorBuilder: (_, _) =>
            const Divider(color: AppColors.border, height: 1),
        itemBuilder: (context, index) {
          final item = settingsList[index];
          final color = item.isDestructive ? Colors.red : AppColors.deepForest;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Icon(item.icon, color: color, size: 20),
            title: Text(
              item.title,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              item.subtitle,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: item.isDestructive ? Colors.red : AppColors.textMuted,
              size: 20,
            ),
            onTap: item.onTap,
          );
        },
      ),
    );
  }

  Future<void> _showNotificationPreferencesSheet() async {
    final status = await Permission.notification.status;
    if (!mounted) return;
    final isGranted = status.isGranted;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notification Preferences',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isGranted
                    ? 'Push notifications are enabled on this device.'
                    : 'Push notifications are currently disabled on this device.',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isGranted
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  color: AppColors.deepForest,
                ),
                title: const Text(
                  'System Notification Settings',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Manage alert channels and permissions in device settings',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  await openAppSettings();
                },
              ),
              const Divider(color: AppColors.border, height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.inbox_outlined,
                  color: AppColors.deepForest,
                ),
                title: const Text(
                  'View All Notifications',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Open your recent alerts and announcements',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  Navigator.pushNamed(context, AppRouter.notifications);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpSupportSheet() {
    final profile = _provider.profile;
    final email =
        profile?.institution?.officialEmail ?? profile?.schoolOfficialEmail;
    final phone =
        profile?.institution?.officialPhone ?? profile?.schoolOfficialPhone;
    final schoolName =
        profile?.institution?.name ??
        profile?.institutionName ??
        AppStrings.appName;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help & Support',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Account & password updates are managed by $schoolName administration. Reach out below if you need assistance.',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              if (phone != null && phone.trim().isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.deepForest,
                  ),
                  title: const Text(
                    'Call School Office',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    phone,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _launchUrl('tel:$phone');
                  },
                ),
              if (email != null && email.trim().isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppColors.deepForest,
                  ),
                  title: const Text(
                    'Email Support',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _launchUrl('mailto:$email');
                  },
                ),
              if ((phone == null || phone.trim().isEmpty) &&
                  (email == null || email.trim().isEmpty))
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No school support contact is configured yet. Please reach out to your school administrator directly.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              const Divider(color: AppColors.border, height: 20),
              const Text(
                '${AppStrings.appName} • v1.0.0',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable Widgets
// ---------------------------------------------------------------------------

class _TabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF334155),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WebFormField extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;

  const _WebFormField({
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: AppColors.tealDark),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    value.isNotEmpty ? value : '—',
                    style: TextStyle(
                      color: onTap != null
                          ? AppColors.tealDark
                          : const Color(0xFF0F172A),
                      fontSize: 12.5,
                      fontWeight: onTap != null
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  final double width;
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _KpiMetricCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(icon, size: 13, color: AppColors.deepForest),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(icon, size: 14, color: AppColors.deepForest),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isPhone;
  final bool isEmail;
  final VoidCallback? onTap;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isPhone = false,
    this.isEmail = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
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
            flex: 3,
            child: InkWell(
              onTap: onTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color:
                            valueColor ??
                            (onTap != null
                                ? AppColors.deepForest
                                : const Color(0xFF0F172A)),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        decoration: onTap != null
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      isPhone
                          ? Icons.phone_forwarded_outlined
                          : Icons.open_in_new_rounded,
                      size: 12,
                      color: AppColors.deepForest,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _Badge({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final VoidCallback onTap;

  _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    required this.onTap,
  });
}
