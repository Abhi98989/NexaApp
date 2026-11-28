import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../model/student_model.dart';
import '../../provider/student_provider.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  late final StudentProvider _provider;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _provider = StudentProvider()..addListener(_onProviderUpdate);
    _provider.fetchTeacherStudents();
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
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
    final students = _provider.filteredStudents;
    final assignedClasses = _provider.assignedClasses;
    final assignedSections = _provider.assignedSections;

    // Filter available sections for currently selected class
    final availableSections = _provider.selectedClassId == 'ALL'
        ? <AssignedSectionModel>[]
        : assignedSections
              .where((s) => s.classId == _provider.selectedClassId)
              .toList();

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
        title: const Text(
          'My Students',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 21,
            ),
            tooltip: 'Refresh',
            onPressed: () => _provider.fetchTeacherStudents(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic Assigned Class Carousel
              if (assignedClasses.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      // "All Assigned" Chip
                      Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: ChoiceChip(
                          avatar: Icon(
                            Icons.groups_rounded,
                            size: 15,
                            color: _provider.selectedClassId == 'ALL'
                                ? Colors.white
                                : const Color(0xFF005C4A),
                          ),
                          label: Text('All (${_provider.students.length})'),
                          selected: _provider.selectedClassId == 'ALL',
                          onSelected: (selected) {
                            if (selected) {
                              _provider.setSelectedClassId('ALL');
                            }
                          },
                          selectedColor: const Color(0xFF005C4A),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 0,
                          ),
                          labelStyle: TextStyle(
                            color: _provider.selectedClassId == 'ALL'
                                ? Colors.white
                                : const Color(0xFF0F172A),
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: _provider.selectedClassId == 'ALL'
                                  ? const Color(0xFF005C4A)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ),
                      // Individual Assigned Class Chips
                      ...assignedClasses.map((cls) {
                        final isSelected = _provider.selectedClassId == cls.id;
                        final count = _provider.students
                            .where(
                              (s) =>
                                  s.classId == cls.id ||
                                  s.className == cls.name,
                            )
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: ChoiceChip(
                            label: Text(
                              count > 0 ? '${cls.name} ($count)' : cls.name,
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                _provider.setSelectedClassId(cls.id);
                              }
                            },
                            selectedColor: const Color(0xFF005C4A),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                              side: BorderSide(
                                color: isSelected
                                    ? const Color(0xFF005C4A)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Section Selector Pills (if multiple sections exist for selected class)
              if (availableSections.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      // "All Sections" Pill
                      Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: ChoiceChip(
                          label: const Text('All Sections'),
                          selected: _provider.selectedSectionId == 'ALL',
                          onSelected: (selected) {
                            if (selected) _provider.setSelectedSectionId('ALL');
                          },
                          selectedColor: const Color(0xFF005C4A),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 0,
                          ),
                          labelStyle: TextStyle(
                            color: _provider.selectedSectionId == 'ALL'
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: _provider.selectedSectionId == 'ALL'
                                  ? const Color(0xFF005C4A)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ),
                      ...availableSections.map((sec) {
                        final isSecSelected =
                            _provider.selectedSectionId == sec.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: ChoiceChip(
                            label: Text('Sec ${sec.name}'),
                            selected: isSecSelected,
                            onSelected: (selected) {
                              if (selected) {
                                _provider.setSelectedSectionId(sec.id);
                              }
                            },
                            selectedColor: const Color(0xFF005C4A),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            labelStyle: TextStyle(
                              color: isSecSelected
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                              side: BorderSide(
                                color: isSecSelected
                                    ? const Color(0xFF005C4A)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Modern Search Bar
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => _provider.setSearchQuery(value),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by student name, roll or admission...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF64748B),
                      size: 18,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _provider.setSearchQuery('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 9),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Student list or Empty / Error state
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF005C4A),
                  onRefresh: () => _provider.fetchTeacherStudents(),
                  child: _provider.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF005C4A),
                          ),
                        )
                      : _provider.errorMessage != null
                      ? _buildErrorUI(_provider.errorMessage!)
                      : students.isEmpty
                      ? _buildEmptyUI()
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          itemCount: students.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            return _buildStudentCard(students[index]);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyUI() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 50),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  size: 36,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'No Students Found',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'No students found in your assigned classes matching this filter.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005C4A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 15),
                onPressed: () => _provider.fetchTeacherStudents(),
                label: const Text(
                  'Refresh',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorUI(String errorMsg) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            margin: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFDC2626),
                  size: 32,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Could Not Load Students',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  errorMsg,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005C4A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  onPressed: () => _provider.fetchTeacherStudents(),
                  label: const Text(
                    'Retry',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(TeacherStudentModel student) {
    final avatar = student.avatarUrl;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRouter.studentProfile,
          arguments: student,
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppAvatar(
                  imageUrl: avatar,
                  fallbackText: student.name,
                  radius: 21,
                  fontSize: 16,
                ),
                const SizedBox(width: 10),

                // Name & Badges
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              student.name,
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Class, Section & Roll Pills
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          if (student.className.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Text(
                                student.sectionName.isNotEmpty
                                    ? '${student.className} • Sec ${student.sectionName}'
                                    : student.className,
                                style: const TextStyle(
                                  color: Color(0xFF005C4A),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          if (student.rollNumber.isNotEmpty &&
                              student.rollNumber != '-')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Text(
                                'Roll #${student.rollNumber}',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(color: Color(0xFFE2E8F0), height: 1),
            const SizedBox(height: 6),

            // Footer Contact Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Parent Name
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.family_restroom_outlined,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          student.parentName.isNotEmpty
                              ? student.parentName
                              : 'Parent',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                // Quick Phone & Mail Actions
                Row(
                  children: [
                    // Phone Action
                    if (student.parentPhone.isNotEmpty)
                      InkWell(
                        onTap: () => _launchPhone(student.parentPhone),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.phone_outlined,
                                size: 12,
                                color: Color(0xFF15803D),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Call',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Mail Action
                    if (student.email.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _launchEmail(student.email),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFDDD6FE)),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.mail_outline_rounded,
                                size: 12,
                                color: Color(0xFF6D28D9),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Mail',
                                style: TextStyle(
                                  color: Color(0xFF6D28D9),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
