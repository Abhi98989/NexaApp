import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';

class ExamRoutineScreen extends StatefulWidget {
  const ExamRoutineScreen({super.key});

  @override
  State<ExamRoutineScreen> createState() => _ExamRoutineScreenState();
}

class _ExamRoutineScreenState extends State<ExamRoutineScreen> {
  String _selectedTermId = '';
  String _selectedClassFilter = '';
  String _selectedSectionFilter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final terms = provider.terms;
    final allRoutines = provider.examRoutines;

    final classes = {
      '',
      ...allRoutines.map((r) => r.className).where((c) => c.isNotEmpty),
    }.toList();
    final sections = {
      '',
      ...allRoutines
          .where(
            (r) =>
                _selectedClassFilter.isEmpty ||
                r.className == _selectedClassFilter,
          )
          .map((r) => r.sectionName ?? '')
          .where((s) => s.isNotEmpty),
    }.toList();

    final selectedTermObj = terms.firstWhere(
      (t) => t.id == _selectedTermId,
      orElse: () => const TermItem(id: '', name: '', isLocked: false),
    );
    final isTermLocked = _selectedTermId.isNotEmpty && selectedTermObj.isLocked;

    final filteredRoutines = allRoutines.where((r) {
      if (_selectedTermId.isNotEmpty && r.examTermId != _selectedTermId) {
        return false;
      }
      if (_selectedClassFilter.isNotEmpty &&
          r.className != _selectedClassFilter) {
        return false;
      }
      if (_selectedSectionFilter.isNotEmpty &&
          (r.sectionName ?? '') != _selectedSectionFilter) {
        return false;
      }
      return true;
    }).toList();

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
          icon: const Icon(Icons.arrow_back, color: AppColors.deepForest),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Published Exam Routine',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.deepForest),
            onPressed: () => provider.fetchExams(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchExams(),
        color: AppColors.deepForest,
        child: provider.isLoading && allRoutines.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.deepForest),
              )
            : Column(
                children: [
                  // Filter Bar
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.white,
                    child: Row(
                      children: [
                        // Terminal Dropdown
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedTermId,
                                isExpanded: true,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: '',
                                    child: Text('All / Current Terminals'),
                                  ),
                                  ...terms.map(
                                    (t) => DropdownMenuItem(
                                      value: t.id,
                                      child: Row(
                                        children: [
                                          if (t.isLocked)
                                            const Padding(
                                              padding: EdgeInsets.only(
                                                right: 4,
                                              ),
                                              child: Icon(
                                                Icons.lock,
                                                size: 12,
                                                color: Colors.orange,
                                              ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              t.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedTermId = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Class Dropdown
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedClassFilter,
                                isExpanded: true,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                items: classes.map((c) {
                                  return DropdownMenuItem(
                                    value: c,
                                    child: Text(c.isEmpty ? 'All Classes' : c),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedClassFilter = val;
                                      _selectedSectionFilter = '';
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Section Dropdown
                        Expanded(
                          flex: 1,
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedSectionFilter,
                                isExpanded: true,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                items: sections.map((s) {
                                  return DropdownMenuItem(
                                    value: s,
                                    child: Text(s.isEmpty ? 'All' : s),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(
                                      () => _selectedSectionFilter = val,
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  if (isTermLocked)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      color: Colors.orange.shade50,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock,
                            size: 14,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Marks entry is locked for ${selectedTermObj.name}.',
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: filteredRoutines.isEmpty
                        ? Center(
                            child: Text(
                              _selectedTermId.isEmpty &&
                                      _selectedClassFilter.isEmpty
                                  ? 'No routines published yet.'
                                  : 'No routines found matching filters.',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: filteredRoutines.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final routine = filteredRoutines[index];
                              return _buildRoutineCard(context, routine);
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildRoutineCard(BuildContext context, ExamRoutineModel routine) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('dd').format(routine.date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.deepForest,
                  ),
                ),
                Text(
                  DateFormat('MMM (EEE)').format(routine.date),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    routine.bsShort,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        routine.subjectName,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Room ${routine.room}',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${routine.displayClass} • ${routine.timeRange}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  routine.formattedDualDate,
                  style: const TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (routine.termName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    routine.termName!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
