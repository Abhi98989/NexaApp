import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../model/teacher_directory_model.dart';

class TeacherProfileScreen extends StatelessWidget {
  final TeacherDirectoryItem teacher;

  const TeacherProfileScreen({super.key, required this.teacher});

  void _copyToClipboard(BuildContext context, String text, String label) {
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

  @override
  Widget build(BuildContext context) {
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
          'Faculty Profile',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        child: Column(
          children: [
            // Teacher Header Card
            _buildTeacherHeaderCard(context),
            const SizedBox(height: 10),

            // Teaching Assignments Card
            _buildAssignmentsCard(),
            const SizedBox(height: 10),

            // Contact Details Card
            _buildContactCard(context),
            const SizedBox(height: 10),

            // Professional Profile Card
            _buildProfessionalCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // --- Teacher Header Card ---
  Widget _buildTeacherHeaderCard(BuildContext context) {
    final avatar = teacher.profileImageUrl;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppAvatar(
                imageUrl: avatar,
                fallbackText: teacher.fullName,
                radius: 26,
                fontSize: 18,
                backgroundColor: teacher.isClassTeacher
                    ? const Color(0xFFFEF3C7)
                    : null,
                textColor: teacher.isClassTeacher
                    ? const Color(0xFFD97706)
                    : null,
              ),
              const SizedBox(width: 12),

              // Name & Role
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher.fullName,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: teacher.isClassTeacher
                                ? const Color(0xFFFEF3C7)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: teacher.isClassTeacher
                                  ? const Color(0xFFFDE68A)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            teacher.isClassTeacher
                                ? 'CLASS TEACHER'
                                : (teacher.roleName.isNotEmpty
                                      ? teacher.roleName.toUpperCase()
                                      : 'FACULTY MEMBER'),
                            style: TextStyle(
                              color: teacher.isClassTeacher
                                  ? const Color(0xFF92400E)
                                  : const Color(0xFF475569),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (teacher.className.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        teacher.className,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 10),

          // Action Buttons: Call & Email
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: teacher.phone.isNotEmpty
                      ? () => _launchPhone(teacher.phone)
                      : null,
                  icon: const Icon(Icons.phone_rounded, size: 14),
                  label: const Text('Call Teacher'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF005C4A),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: teacher.email.isNotEmpty
                      ? () => _launchEmail(teacher.email)
                      : null,
                  icon: const Icon(Icons.mail_outline_rounded, size: 14),
                  label: const Text('Send Email'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F172A),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Assignments Card ---
  Widget _buildAssignmentsCard() {
    final hasSubjects = teacher.subjects.isNotEmpty;

    return _buildSectionCard(
      title: 'Teaching & Assigned Subjects',
      icon: Icons.menu_book_rounded,
      iconColor: const Color(0xFF005C4A),
      children: [
        if (teacher.isClassTeacher) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFB45309),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Designated Class Teacher',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        teacher.className.isNotEmpty
                            ? 'Assigned to ${teacher.className}'
                            : 'Active class leadership role',
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],

        if (hasSubjects) ...[
          const Text(
            'Subjects Taught in Your Class:',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: teacher.subjects.map((sub) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 12,
                      color: Color(0xFF005C4A),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ] else if (teacher.subjectName.isNotEmpty) ...[
          _buildDetailTile(
            icon: Icons.subject_rounded,
            label: 'Subject',
            value: teacher.subjectName,
          ),
        ] else ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4.0),
            child: Text(
              'No specific subject assignments listed.',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
            ),
          ),
        ],
      ],
    );
  }

  // --- Contact Card ---
  Widget _buildContactCard(BuildContext context) {
    return _buildSectionCard(
      title: 'Contact Information',
      icon: Icons.contact_phone_rounded,
      iconColor: const Color(0xFF005C4A),
      children: [
        _buildDetailTile(
          icon: Icons.phone_android_rounded,
          label: 'Mobile Phone',
          value: teacher.phone.isNotEmpty ? teacher.phone : '—',
          onTap: teacher.phone.isNotEmpty
              ? () => _launchPhone(teacher.phone)
              : null,
          onCopy: () =>
              _copyToClipboard(context, teacher.phone, 'Phone number'),
        ),
        _buildDetailTile(
          icon: Icons.email_outlined,
          label: 'Email Address',
          value: teacher.email.isNotEmpty ? teacher.email : '—',
          onTap: teacher.email.isNotEmpty
              ? () => _launchEmail(teacher.email)
              : null,
          onCopy: () =>
              _copyToClipboard(context, teacher.email, 'Email address'),
        ),
      ],
    );
  }

  // --- Professional Card ---
  Widget _buildProfessionalCard() {
    return _buildSectionCard(
      title: 'Professional Details',
      icon: Icons.badge_outlined,
      iconColor: const Color(0xFF005C4A),
      children: [
        _buildDetailTile(
          icon: Icons.person_outline_rounded,
          label: 'Full Name',
          value: teacher.fullName,
        ),
        if (teacher.roleName.isNotEmpty)
          _buildDetailTile(
            icon: Icons.workspace_premium_outlined,
            label: 'Designation / Role',
            value: teacher.roleName,
          ),
        if (teacher.gender.isNotEmpty)
          _buildDetailTile(
            icon: Icons.transgender_rounded,
            label: 'Gender',
            value: teacher.gender,
          ),
        if (teacher.className.isNotEmpty)
          _buildDetailTile(
            icon: Icons.class_outlined,
            label: 'Class Level',
            value: teacher.className,
          ),
      ],
    );
  }

  // --- UI Helpers ---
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
                child: Icon(icon, size: 14, color: iconColor),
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
          const SizedBox(height: 6),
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
}
