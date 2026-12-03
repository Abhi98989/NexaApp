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
import '../widgets/profile_minimal_widgets.dart';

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
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAppBar(),
                        const SizedBox(height: 8),
                        _buildTabSelector(),
                        const SizedBox(height: 12),
                        if (_selectedTab == 0) ...[
                          _buildProfileCard(profile),
                          const SizedBox(height: 10),
                          _buildKpiMetricsGrid(profile),
                          const SizedBox(height: 14),
                          _buildProfessionalInfoCard(profile),
                          const SizedBox(height: 14),
                          _buildPersonalDetailsCard(profile),
                          const SizedBox(height: 14),
                          _buildContactInfoCard(profile),
                          const SizedBox(height: 14),
                          if (profile.role == UserRole.teacher ||
                              profile.subjectsTaught != null ||
                              profile.classTeacherOf != null) ...[
                            _buildAcademicAssignmentCard(profile),
                            const SizedBox(height: 14),
                          ],
                          _buildSettingsSection(),
                        ] else ...[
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
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.deepForest,
            size: 19,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 4),
        const Expanded(
          child: Text(
            'Profile',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        ProfilePillBadge(
          label: context.watch<AuthProvider>().displayPosition,
          icon: _provider.role.icon,
          color: AppColors.deepForest,
          backgroundColor: AppColors.deepForest.withValues(alpha: 0.08),
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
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

    final authPosition = context.watch<AuthProvider>().displayPosition;
    final rawDesignation = profile.designation?.trim();
    final rawTitle = profile.title?.trim();
    final designation =
        (rawDesignation != null &&
            rawDesignation.isNotEmpty &&
            rawDesignation.toLowerCase() != 'teacher')
        ? rawDesignation
        : (rawTitle != null &&
              rawTitle.isNotEmpty &&
              rawTitle.toLowerCase() != 'teacher')
        ? rawTitle
        : authPosition;

    final department = profile.department ?? 'Academic';
    final hasEmail = profile.email.isNotEmpty;
    final hasPhone = profile.phone != null && profile.phone!.isNotEmpty;
    final canPreviewAvatar = resolvePreviewablePhotoUrl(avatarUrl) != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canPreviewAvatar
                ? () => openProfilePhotoFullscreen(
                    context,
                    imageUrl: avatarUrl,
                    title: profile.fullName,
                  )
                : null,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.deepForest.withValues(alpha: 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: AppAvatar(
                    imageUrl: avatarUrl,
                    fallbackText: initials,
                    radius: 36,
                    fontSize: 22,
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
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
          ),
          const SizedBox(height: 8),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$designation • $department',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              if (profile.employeeId != null &&
                  profile.employeeId!.isNotEmpty &&
                  profile.employeeId != 'N/A')
                ProfilePillBadge(
                  label: profile.employeeId!,
                  icon: Icons.badge_outlined,
                ),
              ProfilePillBadge(
                label: profile.status.toUpperCase(),
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.deepForest,
                backgroundColor: AppColors.deepForest.withValues(alpha: 0.08),
              ),
            ],
          ),
          if (hasEmail || hasPhone) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (hasEmail)
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      onTap: () => _launchUrl('mailto:${profile.email}'),
                    ),
                  ),
                if (hasEmail && hasPhone) const SizedBox(width: 8),
                if (hasPhone)
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.phone_outlined,
                      label: 'Call',
                      onTap: () => _launchUrl('tel:${profile.phone}'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpiMetricsGrid(UserProfile profile) {
    final assignedClasses = profile.totalClasses ?? 1;
    final subjectsCount =
        profile.subjectsTaught != null &&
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

    return ProfileStatGrid(
      rows: [
        [
          ProfileStatItem(label: 'Classes', value: '$assignedClasses'),
          ProfileStatItem(label: 'Subjects', value: '$subjectsCount'),
          ProfileStatItem(label: 'Attendance', value: attendanceRate),
        ],
        [
          ProfileStatItem(label: 'Experience', value: experience),
          ProfileStatItem(label: 'Periods', value: periods),
          ProfileStatItem(label: 'Pending', value: '$pendingTasks'),
        ],
      ],
    );
  }

  Widget _buildProfessionalInfoCard(UserProfile profile) {
    return ProfileSectionGroup(
      title: 'Professional Information',
      children: [
        ProfileInfoRow(label: 'Employee ID', value: profile.employeeId ?? '—'),
        ProfileInfoRow(label: 'Department', value: profile.department ?? '—'),
        ProfileInfoRow(
          label: 'Designation',
          value: profile.designation ?? profile.title ?? '—',
        ),
        ProfileInfoRow(
          label: 'Qualification',
          value: profile.qualification ?? '—',
        ),
        ProfileInfoRow(
          label: 'Specialization',
          value: profile.specialization ?? '—',
        ),
        ProfileInfoRow(
          label: 'Joining Date',
          value: _formatDate(profile.joinedDate),
        ),
        ProfileInfoRow(
          label: 'Employment Type',
          value: profile.employmentType ?? '—',
        ),
        ProfileInfoRow(
          label: 'Account Status',
          value: profile.status,
          valueColor: profile.isVerified ? AppColors.successGreen : null,
        ),
      ],
    );
  }

  Widget _buildPersonalDetailsCard(UserProfile profile) {
    return ProfileSectionGroup(
      title: 'Personal Details',
      children: [
        ProfileInfoRow(label: 'Full Name', value: profile.fullName),
        ProfileInfoRow(label: 'Gender', value: profile.gender ?? '—'),
        ProfileInfoRow(label: 'Date of Birth', value: _formatDate(profile.dob)),
        ProfileInfoRow(label: 'Nationality', value: profile.nationality ?? '—'),
        ProfileInfoRow(label: 'Blood Group', value: profile.bloodGroup ?? '—'),
        ProfileInfoRow(
          label: 'Marital Status',
          value: profile.maritalStatus ?? '—',
        ),
        ProfileInfoRow(label: 'Languages', value: profile.language ?? '—'),
        ProfileInfoRow(label: 'Current Address', value: profile.address ?? '—'),
      ],
    );
  }

  Widget _buildContactInfoCard(UserProfile profile) {
    return ProfileSectionGroup(
      title: 'Contact Information',
      children: [
        ProfileInfoRow(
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
          ProfileInfoRow(
            label: 'Alternate Phone',
            value: profile.alternatePhone!,
            isPhone: true,
            onTap: () => _launchUrl('tel:${profile.alternatePhone}'),
          ),
        ProfileInfoRow(
          label: 'Official Email',
          value: profile.email,
          onTap: () => _launchUrl('mailto:${profile.email}'),
        ),
        if (profile.permanentAddress != null &&
            profile.permanentAddress!.isNotEmpty &&
            profile.permanentAddress != 'N/A')
          ProfileInfoRow(
            label: 'Permanent Address',
            value: profile.permanentAddress!,
          ),
        if (profile.address != null &&
            profile.address!.isNotEmpty &&
            profile.address != 'N/A')
          ProfileInfoRow(label: 'Current Address', value: profile.address!),
      ],
    );
  }

  Widget _buildAcademicAssignmentCard(UserProfile profile) {
    final classTeacher = profile.classTeacherOf ?? '—';
    final subjects = profile.subjectsTaught ?? '—';

    return ProfileSectionGroup(
      title: 'Academic Assignment',
      children: [
        ProfileInfoRow(label: 'Class Teacher Of', value: classTeacher),
        ProfileInfoRow(label: 'Subjects Taught', value: subjects),
      ],
    );
  }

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
    final hasPhone = phone != 'N/A' && phone.trim().isNotEmpty;
    final hasEmail = email != 'N/A' && email.trim().isNotEmpty;
    final canPreviewLogo = resolvePreviewablePhotoUrl(logoUrl) != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: canPreviewLogo
                    ? () => openProfilePhotoFullscreen(
                        context,
                        imageUrl: logoUrl,
                        title: schoolName,
                      )
                    : null,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.deepForest.withValues(alpha: 0.2),
                    ),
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
                            size: 26,
                          ),
                        )
                      : const Icon(
                          Icons.school_rounded,
                          color: AppColors.deepForest,
                          size: 26,
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                schoolName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if ((inst?.institutionCode != null &&
                      inst!.institutionCode!.isNotEmpty) ||
                  inst?.subscriptionStatus != null) ...[
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (inst?.institutionCode != null &&
                        inst!.institutionCode!.isNotEmpty)
                      ProfilePillBadge(
                        label: inst.institutionCode!,
                        icon: Icons.qr_code_rounded,
                      ),
                    if (inst?.subscriptionStatus != null)
                      ProfilePillBadge(
                        label: inst!.subscriptionStatus!.toUpperCase(),
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.deepForest,
                        backgroundColor: AppColors.deepForest.withValues(
                          alpha: 0.08,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.phone_outlined,
                      label: 'Call',
                      enabled: hasPhone,
                      onTap: () => _launchUrl('tel:$phone'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      enabled: hasEmail,
                      onTap: () => _launchUrl('mailto:$email'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ProfileQuickAction(
                      icon: Icons.copy_rounded,
                      label: 'Copy',
                      onTap: () {
                        final dossier =
                            '$schoolName\nEmail: $email\nPhone: $phone\nAddress: $street, Ward $ward, $city, $district, $region';
                        Clipboard.setData(ClipboardData(text: dossier));
                        AppSnackbar.showSuccess(
                          context,
                          'School details copied to clipboard!',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ProfileSectionGroup(
          title: 'Institution Details',
          children: [
            ProfileInfoRow(label: 'School Name', value: schoolName),
            ProfileInfoRow(
              label: 'Official Email',
              value: email,
              onTap: hasEmail ? () => _launchUrl('mailto:$email') : null,
            ),
            ProfileInfoRow(
              label: 'Official Phone',
              value: phone,
              isPhone: true,
              onTap: hasPhone ? () => _launchUrl('tel:$phone') : null,
            ),
            ProfileInfoRow(
              label: 'Established',
              value: estYear != null && estYear.isNotEmpty
                  ? _formatDate(estYear)
                  : '—',
            ),
            ProfileInfoRow(label: 'Registration No.', value: regNo),
            ProfileInfoRow(label: 'PAN / VAT No.', value: panNo),
          ],
        ),
        const SizedBox(height: 14),
        ProfileSectionGroup(
          title: 'Campus Address',
          children: [
            ProfileInfoRow(label: 'Street Address', value: street),
            ProfileInfoRow(label: 'City / Municipality', value: city),
            ProfileInfoRow(label: 'Ward No.', value: ward),
            ProfileInfoRow(label: 'District', value: district),
            ProfileInfoRow(label: 'Province / Region', value: region),
          ],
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
    return ProfileSectionGroup(
      title: 'Preferences & Account',
      children: [
        for (final item in settingsList)
          ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -1),
            minVerticalPadding: 6,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 0,
            ),
            leading: Icon(
              item.icon,
              color: item.isDestructive ? Colors.red : AppColors.deepForest,
              size: 19,
            ),
            title: Text(
              item.title,
              style: TextStyle(
                color: item.isDestructive
                    ? Colors.red
                    : const Color(0xFF0F172A),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              item.subtitle,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: item.isDestructive ? Colors.red : const Color(0xFF64748B),
              size: 18,
            ),
            onTap: item.onTap,
          ),
      ],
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
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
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
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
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
    return Material(
      color: isSelected ? AppColors.deepForest : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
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
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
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
