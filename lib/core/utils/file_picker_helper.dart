import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_colors.dart';
import '../widgets/app_snackbar.dart';

class FilePickerHelper {
  static Future<void> showAttachmentOptions({
    required BuildContext context,
    required Function(List<PlatformFile>) onFilesPicked,
    required Function(PlatformFile) onPhotoTaken,
  }) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              Material(
                type: MaterialType.transparency,
                child: ListTile(
                  leading: const Icon(
                    Icons.insert_drive_file_rounded,
                    color: AppColors.deepForest,
                  ),
                  title: const Text('Upload Document / Gallery'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _pickFiles(context, onFilesPicked);
                  },
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: AppColors.deepForest,
                  ),
                  title: const Text('Take Photo'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _takePhoto(context, onPhotoTaken);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _pickFiles(
    BuildContext context,
    Function(List<PlatformFile>) onFilesPicked,
  ) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png', 'jpeg', 'txt'],
      );

      if (result != null) {
        onFilesPicked(result.files);
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(context, 'Failed to pick files');
      }
    }
  }

  static Future<void> _takePhoto(
    BuildContext context,
    Function(PlatformFile) onPhotoTaken,
  ) async {
    var status = await Permission.camera.request();
    if (status.isGranted) {
      try {
        final ImagePicker picker = ImagePicker();
        final XFile? photo = await picker.pickImage(source: ImageSource.camera);
        if (photo != null) {
          final int size = await photo.length();
          final PlatformFile pFile = PlatformFile(
            name: photo.name,
            size: size,
            path: photo.path,
          );
          onPhotoTaken(pFile);
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError(context, 'Failed to take photo');
        }
      }
    } else {
      if (context.mounted) {
        AppSnackbar.showError(context, 'Camera permission denied');
      }
    }
  }
}
