import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/meeting_model.dart';
import '../../provider/meeting_provider.dart';
import 'schedule_meeting_screen.dart';

class MeetingsListScreen extends StatefulWidget {
  final String userId;
  final bool canSchedule;

  const MeetingsListScreen({
    super.key,
    required this.userId,
    this.canSchedule = false,
  });

  @override
  State<MeetingsListScreen> createState() => _MeetingsListScreenState();
}

class _MeetingsListScreenState extends State<MeetingsListScreen> {
  String _selectedFilter = 'all';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MeetingProvider>(
        context,
        listen: false,
      ).loadMeetings(filter: _selectedFilter);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged(String filter) {
    setState(() => _selectedFilter = filter);
    Provider.of<MeetingProvider>(
      context,
      listen: false,
    ).loadMeetings(filter: filter);
  }

  Future<void> _launchMeetingLink(String urlStr) async {
    if (urlStr.isEmpty) return;
    String cleanUrl = urlStr.trim();
    if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
      cleanUrl = 'https://$cleanUrl';
    }

    try {
      final uri = Uri.parse(cleanUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          AppSnackbar.showError(context, 'Could not open meeting link.');
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Error launching link: $e');
      }
    }
  }

  void _confirmCancelMeeting(MeetingModel meeting, MeetingProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Cancel Session',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.deepForest,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel "${meeting.title}"? Participants will be notified.',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Keep Session',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await provider.cancelMeeting(meeting.id);
              if (mounted) {
                if (ok) {
                  AppSnackbar.showSuccess(
                    context,
                    'Session cancelled successfully.',
                  );
                } else {
                  AppSnackbar.showError(context, 'Failed to cancel session.');
                }
              }
            },
            child: const Text(
              'Cancel Session',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showMeetingDetailsSheet(
    MeetingModel meeting,
    MeetingProvider provider,
  ) {
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');
    final isHostOrAdmin = widget.canSchedule || meeting.hostId == widget.userId;
    final duration = meeting.endTime.difference(meeting.startTime);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          padding: EdgeInsets.only(
            top: 14,
            left: 16,
            right: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 18,
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Title and close
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildTypeTag(meeting.meetingType),
                            const SizedBox(width: 6),
                            _buildStatusPill(meeting),
                            if (meeting.myRsvpStatus != null) ...[
                              const SizedBox(width: 6),
                              _buildRsvpBadge(meeting.myRsvpStatus!),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          meeting.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForest,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),

              // Scrollable Details
              Expanded(
                child: ListView(
                  children: [
                    // Timing Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_rounded,
                                size: 16,
                                color: AppColors.deepForest,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  dateFormat.format(meeting.startTime),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${timeFormat.format(meeting.startTime)} - ${timeFormat.format(meeting.endTime)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.deepForest.withValues(
                                    alpha: 0.06,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  duration.inMinutes >= 60
                                      ? '${duration.inHours} hr ${duration.inMinutes % 60 > 0 ? "${duration.inMinutes % 60}m" : ""}'
                                      : '${duration.inMinutes} mins',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Location / Video Call Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                meeting.isOnline
                                    ? Icons.videocam_rounded
                                    : Icons.location_on_rounded,
                                size: 16,
                                color: meeting.isOnline
                                    ? AppColors.tealDark
                                    : AppColors.mustardGold,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                meeting.isOnline
                                    ? 'Online Video Call'
                                    : 'Campus In-Person Room',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            meeting.meetingLink.isNotEmpty
                                ? meeting.meetingLink
                                : (meeting.isOnline
                                      ? 'Link will be provided before session'
                                      : 'School Campus Conference Hall'),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          if (meeting.isOnline &&
                              meeting.meetingLink.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(sheetContext);
                                      _launchMeetingLink(meeting.meetingLink);
                                    },
                                    icon: const Icon(
                                      Icons.open_in_new_rounded,
                                      size: 14,
                                    ),
                                    label: Text(
                                      meeting.isLive
                                          ? 'Join Live Now'
                                          : 'Open Link',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: meeting.isLive
                                          ? AppColors.tealDark
                                          : AppColors.deepForest,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: meeting.meetingLink),
                                    );
                                    AppSnackbar.showSuccess(
                                      context,
                                      'Meeting link copied!',
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 14,
                                  ),
                                  label: const Text(
                                    'Copy',
                                    style: TextStyle(fontSize: 11.5),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.deepForest,
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Host & Audience Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Host:',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                meeting.hostName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              if (meeting.hostEmail != null &&
                                  meeting.hostEmail!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '(${meeting.hostEmail})',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textMuted,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (meeting.className != null &&
                              meeting.className!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.school_outlined,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Class:',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${meeting.className} ${meeting.sectionName ?? ""}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.groups_outlined,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Audience:',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 6),
                              _buildAudienceTag(meeting.targetRole),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Description / Agenda if present
                    if (meeting.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Agenda & Notes',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              meeting.description,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // RSVP Actions for Participants (if upcoming)
                    if (!meeting.isPast &&
                        meeting.status != 'CANCELLED' &&
                        !isHostOrAdmin) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Attendance (RSVP)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      Navigator.pop(sheetContext);
                                      final ok = await provider.respondRsvp(
                                        meeting.id,
                                        'ACCEPTED',
                                      );
                                      if (mounted && ok) {
                                        AppSnackbar.showSuccess(
                                          context,
                                          'RSVP updated: Attending session.',
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: Colors.green,
                                    ),
                                    label: const Text(
                                      'Attending',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.green.shade800,
                                      side: BorderSide(
                                        color:
                                            meeting.myRsvpStatus == 'ACCEPTED'
                                            ? Colors.green.shade600
                                            : AppColors.border,
                                        width:
                                            meeting.myRsvpStatus == 'ACCEPTED'
                                            ? 1.5
                                            : 1.0,
                                      ),
                                      backgroundColor:
                                          meeting.myRsvpStatus == 'ACCEPTED'
                                          ? const Color(0xFFF0FDF4)
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      Navigator.pop(sheetContext);
                                      final ok = await provider.respondRsvp(
                                        meeting.id,
                                        'DECLINED',
                                      );
                                      if (mounted && ok) {
                                        AppSnackbar.showSuccess(
                                          context,
                                          'RSVP updated: Not attending.',
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.red,
                                    ),
                                    label: const Text(
                                      'Cannot Attend',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red.shade800,
                                      side: BorderSide(
                                        color:
                                            meeting.myRsvpStatus == 'DECLINED'
                                            ? Colors.red.shade400
                                            : AppColors.border,
                                        width:
                                            meeting.myRsvpStatus == 'DECLINED'
                                            ? 1.5
                                            : 1.0,
                                      ),
                                      backgroundColor:
                                          meeting.myRsvpStatus == 'DECLINED'
                                          ? const Color(0xFFFEF2F2)
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Host cancel option
                    if (isHostOrAdmin &&
                        meeting.status != 'CANCELLED' &&
                        !meeting.isPast) ...[
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _confirmCancelMeeting(meeting, provider);
                        },
                        icon: const Icon(
                          Icons.cancel_outlined,
                          size: 14,
                          color: Colors.redAccent,
                        ),
                        label: const Text(
                          'Cancel this Session',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.redAccent,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFECACA)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppColors.deepForest,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'PTM & Online Sessions',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 18,
            ),
            tooltip: 'Refresh',
            onPressed: () {
              Provider.of<MeetingProvider>(
                context,
                listen: false,
              ).loadMeetings(filter: _selectedFilter);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Tabs & Search Header (Clean, minimal, 0 shadow)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterSwitcher(),
                const SizedBox(height: 8),
                _buildSearchBar(),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.border),

          // Meetings List
          Expanded(
            child: Consumer<MeetingProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.deepForest,
                      ),
                    ),
                  );
                }

                var list = provider.meetings;
                if (_searchQuery.isNotEmpty) {
                  list = list.filterBySearch(_searchQuery);
                }

                if (list.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () =>
                        provider.loadMeetings(filter: _selectedFilter),
                    color: AppColors.deepForest,
                    child: ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 48),
                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.video_camera_front_outlined,
                              size: 26,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? 'No matching sessions found'
                                : 'No Sessions Found',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? 'Try searching with different keywords.'
                                : 'There are no ${_selectedFilter != "all" ? _selectedFilter : ""} meetings or sessions scheduled.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        if (widget.canSchedule && _searchQuery.isEmpty) ...[
                          const SizedBox(height: 16),
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: () => _openScheduleScreen(),
                              icon: const Icon(Icons.add_rounded, size: 14),
                              label: const Text(
                                'Schedule First Session',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.deepForest,
                                side: const BorderSide(
                                  color: AppColors.deepForest,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      provider.loadMeetings(filter: _selectedFilter),
                  color: AppColors.deepForest,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final meeting = list[index];
                      return _buildMeetingCard(meeting, provider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.canSchedule
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => _openScheduleScreen(),
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'Schedule Session',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
              ),
            )
          : null,
    );
  }

  Future<void> _openScheduleScreen() async {
    final meetingProv = Provider.of<MeetingProvider>(context, listen: false);
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScheduleMeetingScreen(userId: widget.userId),
      ),
    );
    if (result == true) {
      meetingProv.loadMeetings(filter: _selectedFilter);
    }
  }

  Widget _buildFilterSwitcher() {
    final filters = [
      {'key': 'all', 'label': 'All'},
      {'key': 'upcoming', 'label': 'Upcoming'},
      {'key': 'today', 'label': 'Today'},
      {'key': 'past', 'label': 'Completed'},
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f['key'];
          return Expanded(
            child: GestureDetector(
              onTap: () => _onFilterChanged(f['key']!),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.deepForest : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    f['label']!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 12, color: AppColors.deepForest),
        onChanged: (val) => setState(() => _searchQuery = val.trim()),
        decoration: InputDecoration(
          hintText: 'Search by title, host, class or type...',
          hintStyle: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textMuted,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 16,
            color: AppColors.textMuted,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildMeetingCard(MeetingModel meeting, MeetingProvider provider) {
    final isLive = meeting.isLive;
    final isOnline = meeting.isOnline;
    final isHostOrAdmin = widget.canSchedule || meeting.hostId == widget.userId;

    final dateFormat = DateFormat('EEE, MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return InkWell(
      onTap: () => _showMeetingDetailsSheet(meeting, provider),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isLive ? AppColors.deepForest : AppColors.border,
            width: isLive ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Type Badge + Online/Campus Pill + Status Pill + More/Cancel
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildTypeTag(meeting.meetingType),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isOnline
                                  ? Icons.videocam_rounded
                                  : Icons.location_on_rounded,
                              size: 11,
                              color: isOnline
                                  ? AppColors.tealDark
                                  : AppColors.mustardGold,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              isOnline ? 'Online' : 'Campus',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (meeting.myRsvpStatus != null) ...[
                        const SizedBox(width: 6),
                        _buildRsvpBadge(meeting.myRsvpStatus!),
                      ],
                    ],
                  ),
                  Row(
                    children: [
                      _buildStatusPill(meeting),
                      if (isHostOrAdmin &&
                          meeting.status != 'CANCELLED' &&
                          !meeting.isPast) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(
                            Icons.cancel_outlined,
                            size: 16,
                            color: Colors.redAccent,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Cancel Session',
                          onPressed: () =>
                              _confirmCancelMeeting(meeting, provider),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // Body: Title, Description, Date & Time Slot, Host, Class
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meeting.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (meeting.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      meeting.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),

                  // Date & Time Box (Compact, flat, 8px radius)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: AppColors.deepForest,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          dateFormat.format(meeting.startTime),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForest,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${timeFormat.format(meeting.startTime)} - ${timeFormat.format(meeting.endTime)}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),
                  // Host & Target info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Host: ${meeting.hostName}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (meeting.className != null &&
                              meeting.className!.isNotEmpty) ...[
                            Text(
                              'Class: ${meeting.className} ${meeting.sectionName ?? ""}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          _buildAudienceTag(meeting.targetRole),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer: Action Buttons (Flat, pure white, border top)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  if (isOnline && meeting.meetingLink.isNotEmpty) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _launchMeetingLink(meeting.meetingLink),
                        icon: Icon(
                          isLive
                              ? Icons.videocam_rounded
                              : Icons.open_in_new_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        label: Text(
                          isLive ? 'Join Live Call Now' : 'Open Meeting Link',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLive
                              ? AppColors.tealDark
                              : AppColors.deepForest,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: AppColors.deepForest,
                      ),
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: meeting.meetingLink),
                        );
                        AppSnackbar.showSuccess(
                          context,
                          'Meeting link copied to clipboard!',
                        );
                      },
                      tooltip: 'Copy link',
                    ),
                  ] else ...[
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.pin_drop_rounded,
                            size: 14,
                            color: AppColors.mustardGold,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              meeting.meetingLink.isNotEmpty
                                  ? meeting.meetingLink
                                  : 'Campus Conference Room / Hall',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepForest,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildRsvpBadge(String status) {
    final isAccepted = status.toUpperCase() == 'ACCEPTED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: isAccepted ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAccepted ? Colors.green.shade300 : Colors.red.shade200,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAccepted ? Icons.check_rounded : Icons.close_rounded,
            size: 9,
            color: isAccepted
                ? const Color(0xFF15803D)
                : const Color(0xFFB91C1C),
          ),
          const SizedBox(width: 2.5),
          Text(
            isAccepted ? 'Attending' : 'Declined',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: isAccepted
                  ? const Color(0xFF15803D)
                  : const Color(0xFFB91C1C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeTag(String type) {
    Color bg;
    Color fg;
    String label;

    switch (type.toUpperCase()) {
      case 'PTM':
        bg = AppColors.deepForest.withValues(alpha: 0.08);
        fg = AppColors.deepForest;
        label = 'PTM Conference';
        break;
      case 'ONLINE_CLASS':
        bg = AppColors.tealDark.withValues(alpha: 0.1);
        fg = AppColors.tealDark;
        label = 'Doubt Session';
        break;
      case 'STAFF_MEETING':
        bg = AppColors.mustardGold.withValues(alpha: 0.15);
        fg = const Color(0xFF92400E);
        label = 'Staff Meeting';
        break;
      default:
        bg = Colors.white;
        fg = AppColors.deepForest;
        label = type;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }

  Widget _buildAudienceTag(String role) {
    String label = role;
    switch (role.toUpperCase()) {
      case 'PARENTS':
        label = 'Parents';
        break;
      case 'STUDENTS':
        label = 'Students';
        break;
      case 'TEACHERS':
        label = 'Teachers';
        break;
      case 'ALL':
        label = 'All Roles';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildStatusPill(MeetingModel meeting) {
    if (meeting.status == 'CANCELLED') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: const Text(
          'Cancelled',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFFB91C1C),
          ),
        ),
      );
    }

    if (meeting.isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.green.shade400),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF15803D),
              ),
            ),
            const SizedBox(width: 3),
            const Text(
              'LIVE NOW',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF15803D),
              ),
            ),
          ],
        ),
      );
    }

    if (meeting.isPast) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'Completed',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.deepForest.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.deepForest.withValues(alpha: 0.2)),
      ),
      child: const Text(
        'Scheduled',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForest,
        ),
      ),
    );
  }
}

extension MeetingListExtension on List<MeetingModel> {
  List<MeetingModel> filterBySearch(String q) {
    if (q.isEmpty) return this;
    final lower = q.toLowerCase();
    return where((m) {
      return m.title.toLowerCase().contains(lower) ||
          m.hostName.toLowerCase().contains(lower) ||
          (m.className != null && m.className!.toLowerCase().contains(lower)) ||
          m.meetingType.toLowerCase().contains(lower) ||
          m.targetRole.toLowerCase().contains(lower);
    }).toList();
  }
}
