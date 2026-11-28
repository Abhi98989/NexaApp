import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import 'package:sikshya_nexa/core/utils/ui_helpers.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/core/widgets/in_app_image_viewer.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sikshya_nexa/core/widgets/shimmer_skeleton.dart';
import '../../../../core/constants/app_colors.dart';
import '../../model/resource_model.dart';
import '../../provider/resource_provider.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  late ResourceProvider _provider;
  final TextEditingController _searchController = TextEditingController();
  bool _canUpload = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final prov = context.read<ResourceProvider>();
        final hasData = prov.resources.isNotEmpty;
        prov.init(silent: hasData);
      }
    });
    _checkPermissions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _provider = Provider.of<ResourceProvider>(context, listen: false);
  }

  Future<void> _checkPermissions() async {
    final roleCode = await LocalStorage().getData('roleCode');
    final role = UserRole.fromString(roleCode);
    final allowed =
        role == UserRole.teacher ||
        role == UserRole.schoolAdmin ||
        role == UserRole.superAdmin;
    if (mounted && _canUpload != allowed) {
      setState(() {
        _canUpload = allowed;
      });
    }
  }

  bool _isTeacherOrAdmin(BuildContext ctx) {
    try {
      final auth = Provider.of<AuthProvider>(ctx, listen: false);
      final role = auth.userRole;
      return role == UserRole.teacher ||
          role == UserRole.schoolAdmin ||
          role == UserRole.superAdmin;
    } catch (_) {
      return _canUpload;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleViewResource(ResourceModel resource) async {
    if (resource.fileUrl == null || resource.fileUrl!.isEmpty) {
      AppSnackbar.showError(
        context,
        'No file attachment linked to this resource.',
      );
      return;
    }

    String fullUrl = resource.fileUrl!;
    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      if (fullUrl.startsWith('/')) {
        fullUrl = 'https://edu.thenexaedu.com$fullUrl';
      } else {
        fullUrl = '${ApiEndpoints.baseUrl}/$fullUrl';
      }
    }

    await _provider.recordView(resource.id);

    final isImage =
        resource.resourceType == 'IMAGE' ||
        fullUrl.toLowerCase().endsWith('.jpg') ||
        fullUrl.toLowerCase().endsWith('.jpeg') ||
        fullUrl.toLowerCase().endsWith('.png') ||
        fullUrl.toLowerCase().endsWith('.webp') ||
        fullUrl.toLowerCase().endsWith('.gif');

    if (isImage) {
      if (mounted) {
        await InAppImageViewer.show(
          context,
          title: resource.title,
          fileUrl: fullUrl,
        );
      }
      return;
    }

    final isLink =
        resource.resourceType == 'LINK' &&
        !fullUrl.toLowerCase().endsWith('.pdf') &&
        !fullUrl.toLowerCase().endsWith('.docx') &&
        !fullUrl.toLowerCase().endsWith('.mp4');

    if (isLink) {
      final uri = Uri.tryParse(fullUrl);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      }
      return;
    }

    if (mounted) {
      await UiHelpers.launchFileUrl(fullUrl, context: context);
    }
  }

  Future<void> _handleDownloadResource(ResourceModel resource) async {
    if (resource.fileUrl == null || resource.fileUrl!.isEmpty) {
      AppSnackbar.showError(context, 'No file attachment to download.');
      return;
    }

    String fullUrl = resource.fileUrl!;
    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      if (fullUrl.startsWith('/')) {
        fullUrl = 'https://edu.thenexaedu.com$fullUrl';
      } else {
        fullUrl = '${ApiEndpoints.baseUrl}/$fullUrl';
      }
    }

    await _provider.recordDownload(resource.id);
    if (mounted) {
      await UiHelpers.downloadFileUrl(fullUrl, context: context);
    }
  }

  void _showResourceDetails(ResourceModel item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Icon(
                    item.typeIcon,
                    color: const Color(0xFF005C4A),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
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
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Text(
                              item.resourceType,
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.displayCategory,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    item.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: item.isSaved
                        ? const Color(0xFF005C4A)
                        : const Color(0xFF94A3B8),
                  ),
                  onPressed: () {
                    _provider.toggleBookmark(item.id);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Description
            if (item.description != null && item.description!.isNotEmpty) ...[
              Text(
                item.description!,
                style: const TextStyle(
                  color: Color(0xFF334155),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
            ],

            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 12),

            // Details metadata
            _buildDetailRow(
              Icons.class_outlined,
              'Target Scope',
              item.displayTargets,
            ),
            const SizedBox(height: 6),
            _buildDetailRow(
              Icons.person_outline,
              'Uploaded By',
              item.uploaderName ?? item.uploaderRole,
            ),
            const SizedBox(height: 6),
            _buildDetailRow(
              Icons.insert_drive_file_outlined,
              'File Size',
              item.formattedFileSize,
            ),
            const SizedBox(height: 6),
            _buildDetailRow(
              Icons.remove_red_eye_outlined,
              'Engagement',
              '${item.viewCount} views • ${item.downloadCount} downloads',
            ),
            const SizedBox(height: 18),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleViewResource(item);
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Open / View'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F172A),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleDownloadResource(item);
                    },
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: const Text('Download'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005C4A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showAddResourceDialog() {
    if (!_canUpload && !_isTeacherOrAdmin(context)) {
      AppSnackbar.showError(
        context,
        'Only teachers and school administrators can upload resources.',
      );
      return;
    }

    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedCatId = _provider.categories.isNotEmpty
        ? _provider.categories.first.id
        : '';
    String selectedType = 'PDF';
    String? pickedFilePath;
    String? pickedFileName;
    int pickedFileSize = 0;
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Upload Learning Resource',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Share lesson notes, question banks, or documents.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  ),
                  const SizedBox(height: 14),

                  // File Picker Area
                  InkWell(
                    onTap: isUploading
                        ? null
                        : () async {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: [
                                'pdf',
                                'doc',
                                'docx',
                                'xlsx',
                                'ppt',
                                'pptx',
                                'jpg',
                                'png',
                                'mp4',
                              ],
                            );
                            if (result != null &&
                                result.files.single.path != null &&
                                ctx.mounted) {
                              setModalState(() {
                                pickedFilePath = result.files.single.path;
                                pickedFileName = result.files.single.name;
                                pickedFileSize = result.files.single.size;
                                if (pickedFileName!.endsWith('.pdf')) {
                                  selectedType = 'PDF';
                                }
                                if (pickedFileName!.endsWith('.doc') ||
                                    pickedFileName!.endsWith('.docx')) {
                                  selectedType = 'DOCUMENT';
                                }
                                if (pickedFileName!.endsWith('.mp4')) {
                                  selectedType = 'VIDEO';
                                }
                                if (pickedFileName!.endsWith('.jpg') ||
                                    pickedFileName!.endsWith('.png')) {
                                  selectedType = 'IMAGE';
                                }
                              });
                            }
                          },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            pickedFileName != null
                                ? Icons.check_circle_rounded
                                : Icons.cloud_upload_outlined,
                            color: pickedFileName != null
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF005C4A),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pickedFileName ??
                                      'Choose a document or media file',
                                  style: TextStyle(
                                    color: const Color(0xFF0F172A),
                                    fontSize: 12,
                                    fontWeight: pickedFileName != null
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (pickedFileSize > 0)
                                  Text(
                                    '${(pickedFileSize / (1024 * 1024)).toStringAsFixed(1)} MB',
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            pickedFileName != null ? 'Change' : 'Browse',
                            style: const TextStyle(
                              color: Color(0xFF005C4A),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Title input
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Resource Title *',
                      labelStyle: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFF005C4A)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description input
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Description (Optional)',
                      labelStyle: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFF005C4A)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Category & Type Dropdowns
                  Row(
                    children: [
                      // Category
                      if (_provider.categories.isNotEmpty)
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCatId.isNotEmpty
                                ? selectedCatId
                                : _provider.categories.first.id,
                            decoration: InputDecoration(
                              labelText: 'Category',
                              labelStyle: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(
                                  color: Color(0xFF005C4A),
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            items: _provider.categories.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(
                                  c.name,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedCatId = val);
                              }
                            },
                          ),
                        ),
                      const SizedBox(width: 8),

                      // Resource Type
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: InputDecoration(
                            labelText: 'Type',
                            labelStyle: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(
                                color: Color(0xFF005C4A),
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'PDF',
                              child: Text(
                                'PDF',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'DOCUMENT',
                              child: Text(
                                'Document',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'VIDEO',
                              child: Text(
                                'Video',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'IMAGE',
                              child: Text(
                                'Image',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'LINK',
                              child: Text(
                                'Link',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => selectedType = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isUploading
                          ? null
                          : () async {
                              final title = titleController.text.trim();
                              if (title.isEmpty) {
                                AppSnackbar.showError(
                                  ctx,
                                  'Please enter a resource title.',
                                );
                                return;
                              }

                              setModalState(() => isUploading = true);

                              try {
                                String? fileUrl;
                                if (pickedFilePath != null) {
                                  final uploadResult = await _provider
                                      .uploadResourceFile(pickedFilePath!);
                                  fileUrl = uploadResult['fileUrl']?.toString();
                                }

                                final payload = {
                                  'title': title,
                                  'description': descController.text.trim(),
                                  'categoryId': selectedCatId.isNotEmpty
                                      ? selectedCatId
                                      : null,
                                  'resourceType': selectedType,
                                  'fileUrl': fileUrl,
                                  'fileSize': pickedFileSize,
                                  'status': 'PUBLISHED',
                                  'visibility': 'EVERYONE',
                                };

                                final success = await _provider.createResource(
                                  payload,
                                );
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                }
                                if (mounted) {
                                  if (success) {
                                    AppSnackbar.showSuccess(
                                      this.context,
                                      'Resource uploaded successfully!',
                                    );
                                  } else {
                                    AppSnackbar.showError(
                                      this.context,
                                      'Failed to upload resource.',
                                    );
                                  }
                                }
                              } catch (e) {
                                if (ctx.mounted) {
                                  setModalState(() => isUploading = false);
                                  AppSnackbar.showError(
                                    ctx,
                                    'Error: ${e.toString()}',
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF005C4A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: isUploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Publish Resource',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() {
      titleController.dispose();
      descController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    _provider = context.watch<ResourceProvider>();
    final resources = _provider.resources;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.deepForest,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Scaffold.maybeOf(context)?.openDrawer();
            }
          },
        ),
        title: const Text(
          'Learning Resources',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          if (_canUpload || _isTeacherOrAdmin(context))
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: Color(0xFF0F172A),
                size: 20,
              ),
              tooltip: 'Upload Resource',
              onPressed: _showAddResourceDialog,
            ),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF0F172A),
              size: 20,
            ),
            tooltip: 'Refresh',
            onPressed: () => _provider.fetchResources(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _provider.fetchResources(),
          color: const Color(0xFF005C4A),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Stats Bar
                _buildStatsRow(),
                const SizedBox(height: 10),

                // 2. Search & Bookmarks Toggle
                _buildSearchAndFilterRow(),
                const SizedBox(height: 10),

                // 3. Category Filter Chips
                _buildCategoryChips(),
                const SizedBox(height: 12),

                // 4. Resources List (Skeleton loading when cold or initial frame)
                if (!_provider.hasFetched ||
                    (_provider.isLoading && resources.isEmpty))
                  const Column(
                    children: [
                      ShimmerLoading(child: ResourceCardSkeleton()),
                      SizedBox(height: 8),
                      ShimmerLoading(child: ResourceCardSkeleton()),
                      SizedBox(height: 8),
                      ShimmerLoading(child: ResourceCardSkeleton()),
                      SizedBox(height: 8),
                      ShimmerLoading(child: ResourceCardSkeleton()),
                    ],
                  )
                else if (resources.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 36,
                      horizontal: 20,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.folder_off_outlined,
                          size: 36,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _provider.savedOnly
                              ? 'No saved resources yet'
                              : 'No learning resources found',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _provider.savedOnly
                              ? 'Tap the bookmark icon on any resource to save it for quick access.'
                              : 'Try changing your category filter or search query.',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resources.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      return _buildResourceCard(resources[index]);
                    },
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    if (!_provider.hasFetched ||
        (_provider.isLoading && _provider.resources.isEmpty)) {
      return const ShimmerLoading(child: ResourceStatsSkeleton());
    }
    return Row(
      children: [
        _buildStatCard(
          icon: Icons.menu_book_outlined,
          iconColor: const Color(0xFF005C4A),
          value: '${_provider.totalCount}',
          title: 'Total Files',
          subtitle: 'Available materials',
        ),
        const SizedBox(width: 8),
        _buildStatCard(
          icon: Icons.bookmark_rounded,
          iconColor: const Color(0xFF2563EB),
          value: '${_provider.savedCount}',
          title: 'Saved',
          subtitle: 'Bookmarked by you',
        ),
        const SizedBox(width: 8),
        _buildStatCard(
          icon: Icons.category_outlined,
          iconColor: const Color(0xFF059669),
          value: '${_provider.categories.length}',
          title: 'Categories',
          subtitle: 'Subject topics',
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(icon, color: iconColor, size: 13),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 8.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterRow() {
    return Row(
      children: [
        // Search Input
        Expanded(
          child: Container(
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                if (val.isEmpty) {
                  _provider.setSearchQuery('');
                }
                setState(() {});
              },
              onSubmitted: (val) => _provider.setSearchQuery(val),
              style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: 'Search resources...',
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.5,
                ),
                prefixIcon: IconButton(
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF94A3B8),
                    size: 16,
                  ),
                  onPressed: () =>
                      _provider.setSearchQuery(_searchController.text),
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
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Saved Bookmarks Toggle Button
        InkWell(
          onTap: () => _provider.toggleSavedOnly(),
          borderRadius: BorderRadius.circular(6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _provider.savedOnly
                  ? const Color(0xFF005C4A)
                  : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _provider.savedOnly
                    ? const Color(0xFF005C4A)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _provider.savedOnly
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: _provider.savedOnly
                      ? Colors.white
                      : const Color(0xFF0F172A),
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  'Saved',
                  style: TextStyle(
                    color: _provider.savedOnly
                        ? Colors.white
                        : const Color(0xFF0F172A),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    final categories = _provider.categories;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // All Categories Chip
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: ChoiceChip(
              label: const Text('All Categories'),
              selected: _provider.selectedCategoryId == 'ALL',
              onSelected: (_) => _provider.setCategory('ALL'),
              selectedColor: const Color(0xFF005C4A),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: _provider.selectedCategoryId == 'ALL'
                    ? Colors.white
                    : const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
                fontSize: 10.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: _provider.selectedCategoryId == 'ALL'
                      ? Colors.transparent
                      : const Color(0xFFE2E8F0),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),

          // Dynamic Category Chips from backend
          ...categories.map((cat) {
            final isSelected = _provider.selectedCategoryId == cat.id;

            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: ChoiceChip(
                label: Text(cat.name),
                selected: isSelected,
                onSelected: (_) => _provider.setCategory(cat.id),
                selectedColor: const Color(0xFF005C4A),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                  fontSize: 10.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: BorderSide(
                    color: isSelected
                        ? Colors.transparent
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResourceCard(ResourceModel item) {
    return InkWell(
      onTap: () => _showResourceDetails(item),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  item.typeIcon,
                  color: const Color(0xFF005C4A),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Save / Bookmark Button
                        InkWell(
                          onTap: () => _provider.toggleBookmark(item.id),
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: Icon(
                              item.isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: item.isSaved
                                  ? const Color(0xFF005C4A)
                                  : const Color(0xFF94A3B8),
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),

                    // Target / Category Subtitle
                    Text(
                      '${item.displayCategory} • ${item.displayTargets}',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // File size, Uploader & Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.formattedFileSize,
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (item.viewCount > 0) ...[
                              const Text(
                                ' • ',
                                style: TextStyle(color: Color(0xFFE2E8F0)),
                              ),
                              Text(
                                '${item.viewCount} views',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            // View / Open button
                            InkWell(
                              onTap: () => _handleViewResource(item),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.remove_red_eye_outlined,
                                      size: 11,
                                      color: Color(0xFF0F172A),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'View',
                                      style: TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),

                            // Download button
                            InkWell(
                              onTap: () => _handleDownloadResource(item),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF005C4A),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.download_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'Get',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
