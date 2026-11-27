import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:public_file_saver/public_file_saver.dart';
import 'package:url_launcher/url_launcher.dart';
import '../network/t_http_helper.dart';
import '../constants/app_colors.dart';
import '../constants/api_endpoints.dart';
import '../widgets/in_app_image_viewer.dart';
import '../widgets/app_snackbar.dart';

class UiHelpers {
  static final Dio _downloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      followRedirects: true,
      maxRedirects: 5,
    ),
  );

  /// Formats raw or technical exceptions into clean, user-friendly messages.
  static String formatErrorMessage(
    dynamic error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error == null) return fallback;
    final str = error.toString().toLowerCase();

    if (str.contains('socketexception') ||
        str.contains('connection refused') ||
        str.contains('network is unreachable') ||
        str.contains('failed host lookup') ||
        str.contains('connection error') ||
        str.contains('timed out') ||
        str.contains('timeout')) {
      return 'Unable to connect to the server. Please check your internet connection and try again.';
    }

    if (str.contains('401') || str.contains('unauthorized')) {
      return 'Your session has expired. Please log in again.';
    }

    if (str.contains('403') || str.contains('forbidden')) {
      return 'You do not have permission to access this resource.';
    }

    if (str.contains('404') || str.contains('not found')) {
      return 'The requested information could not be found.';
    }

    if (str.contains('500') ||
        str.contains('internal server error') ||
        str.contains('syntax error') ||
        str.contains('exception') ||
        str.contains('query failed') ||
        str.contains('error:') ||
        str.contains('invalid input') ||
        str.contains('failed to load')) {
      return 'Server is temporarily unavailable. Please try again shortly.';
    }

    final clean = error.toString().replaceAll('Exception: ', '').trim();
    if (clean.isNotEmpty &&
        clean.length < 80 &&
        !clean.contains('{') &&
        !clean.contains('(') &&
        !clean.contains('/') &&
        !clean.contains('at ')) {
      return clean;
    }

    return fallback;
  }

  /// Shows a customized floating Snackbar, automatically dismissing any prior active snackbars.
  static void showSnackbar(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isSuccess = false,
    bool isWarning = false,
    Duration? duration,
    SnackBarAction? action,
  }) {
    if (!context.mounted) return;

    AppSnackbarType type = AppSnackbarType.info;
    if (isError) {
      type = AppSnackbarType.error;
    } else if (isSuccess) {
      type = AppSnackbarType.success;
    } else if (isWarning) {
      type = AppSnackbarType.warning;
    }

    AppSnackbar.show(
      context,
      message: message,
      type: type,
      duration:
          duration ??
          (isError
              ? const Duration(milliseconds: 3500)
              : const Duration(milliseconds: 2500)),
      action: action,
    );
  }

  /// Dismisses any active snackbar immediately.
  static void hideSnackbar(BuildContext context) {
    AppSnackbar.hide(context);
  }

  /// Shows a confirmation dialog with custom title, content, and action callbacks.
  static void showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
    required VoidCallback onConfirm,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDangerous = false,
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            content,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (onCancel != null) onCancel();
              },
              child: Text(
                cancelLabel,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDangerous
                    ? const Color(0xFFEF4444)
                    : AppColors.deepForest,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: Text(
                confirmLabel,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Displays a non-dismissible loading dialog with smooth animation
  static void showLoadingDialog(
    BuildContext context, {
    String message = 'Please wait...',
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: AppColors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(width: 18),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Safely dismisses the loading dialog if open
  static void hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  /// Helper to convert relative URLs to full absolute URLs.
  static Future<String> _getAbsoluteUrl(String fileUrl) async {
    String fullUrl = fileUrl.trim();
    if (fullUrl.isEmpty) return '';

    String currentBaseUrl = ApiEndpoints.baseUrl;
    if (!kReleaseMode) {
      final customBaseUrl = await THttpHelper().storage.getData('baseUrl');
      if (customBaseUrl != null && customBaseUrl.toString().trim().isNotEmpty) {
        currentBaseUrl = customBaseUrl.toString().trim();
      }
    }
    final baseOrigin = currentBaseUrl
        .replaceAll(RegExp(r'/api/v1/?$'), '')
        .replaceAll(RegExp(r'/$'), '');

    // If the database has hardcoded the production URL but we are pointing to a different environment:
    if (fullUrl.startsWith('https://edu.thenexaedu.com')) {
      fullUrl = fullUrl.replaceFirst('https://edu.thenexaedu.com', baseOrigin);
    }

    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      if (fullUrl.startsWith('/')) {
        fullUrl = '$baseOrigin$fullUrl';
      } else {
        fullUrl = '$baseOrigin/$fullUrl';
      }
    }
    return fullUrl;
  }

  /// Downloads file bytes with header cleanup and automatic fallback URL resolution.
  static Future<Response<List<int>>> _fetchFileBytesWithFallback(
    String fullUrl, {
    ValueNotifier<double>? progressNotifier,
  }) async {
    final Map<String, dynamic> authHeaders = {'Accept': '*/*'};
    if (THttpHelper.isTrustedApiHost(fullUrl)) {
      final rawHeaders = await THttpHelper().getHeaders();
      authHeaders.addAll(rawHeaders);
      authHeaders.remove('Content-Type');
      authHeaders['Accept'] = '*/*';
    }

    final urlsToTry = <String>[fullUrl];

    // Generate fallback variants between /api/v1/uploads and /uploads
    if (fullUrl.contains('/api/v1/uploads/')) {
      urlsToTry.add(fullUrl.replaceFirst('/api/v1/uploads/', '/uploads/'));
    } else if (fullUrl.contains('/uploads/')) {
      urlsToTry.add(fullUrl.replaceFirst('/uploads/', '/api/v1/uploads/'));
    }

    DioException? lastError;
    for (final url in urlsToTry) {
      try {
        if (kDebugMode) {
          debugPrint('📁 Fetching File URL: $url');
        }
        final requestHeaders = THttpHelper.isTrustedApiHost(url)
            ? authHeaders
            : const {'Accept': '*/*'};
        final response = await _downloadDio.get<List<int>>(
          url,
          options: Options(
            responseType: ResponseType.bytes,
            headers: requestHeaders,
            validateStatus: (status) =>
                status != null && status >= 200 && status < 300,
          ),
          onReceiveProgress: (received, total) {
            if (total > 0 && progressNotifier != null) {
              progressNotifier.value = received / total;
            }
          },
        );

        if (response.data != null && response.data!.isNotEmpty) {
          return response;
        }
      } on DioException catch (e) {
        lastError = e;
        if (kDebugMode) {
          debugPrint(
            '⚠️ Fetch failed for $url (Status: ${e.response?.statusCode}). Trying fallback if available...',
          );
        }
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    throw Exception('Failed to fetch file from all candidate URLs');
  }

  /// Opens/Views a file directly without saving permanently to Public Downloads.
  static Future<void> viewFileUrl(
    String fileUrl, {
    BuildContext? context,
  }) async {
    if (fileUrl.trim().isEmpty) return;
    final fullUrl = await _getAbsoluteUrl(fileUrl);

    if (kIsWeb) {
      final uri = Uri.parse(fullUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, webOnlyWindowName: '_blank');
      } else {
        if (context != null && context.mounted) {
          AppSnackbar.showError(context, 'Could not launch file');
        }
      }
      return;
    }

    final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);
    bool dialogShowing = false;

    if (context != null && context.mounted) {
      dialogShowing = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: false,
            child: AlertDialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: AppColors.deepForest,
                    ),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<double>(
                      valueListenable: progressNotifier,
                      builder: (ctx, value, _) {
                        final percentage = (value * 100).toInt();
                        return Text(
                          value > 0
                              ? 'Opening File... $percentage%'
                              : 'Preparing File...',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.deepForest,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    try {
      final uri = Uri.parse(fullUrl);
      if (!uri.hasScheme || uri.host.isEmpty) {
        throw Exception('Invalid file URL');
      }

      final response = await _fetchFileBytesWithFallback(
        fullUrl,
        progressNotifier: progressNotifier,
      );

      if (kDebugMode) {
        debugPrint('✅ File response: ${response.statusCode}');
      }

      if (response.data == null || response.data!.isEmpty) {
        throw Exception('Empty file received');
      }

      final Uint8List bytes = Uint8List.fromList(response.data!);
      String fileName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : 'temp_file';
      fileName = fileName.split('?').first;
      if (fileName.isEmpty) fileName = 'temp_file';

      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsBytes(bytes);

      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogShowing = false;
      }

      final mimeType = _getMimeType(fileName);
      final isImage =
          mimeType.startsWith('image/') ||
          fileName.toLowerCase().endsWith('.jpg') ||
          fileName.toLowerCase().endsWith('.jpeg') ||
          fileName.toLowerCase().endsWith('.png') ||
          fileName.toLowerCase().endsWith('.webp') ||
          fileName.toLowerCase().endsWith('.gif');

      if (isImage && context != null && context.mounted) {
        await InAppImageViewer.show(
          context,
          title: fileName,
          fileUrl: fullUrl,
          imageBytes: bytes,
          localFilePath: tempFile.path,
        );
      } else {
        await OpenFile.open(tempFile.path);
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint("❌ File URL: ${e.requestOptions.uri}");
        debugPrint("❌ Status: ${e.response?.statusCode}");
        debugPrint("❌ Response: ${e.response?.data}");
      }

      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (context != null && context.mounted) {
        AppSnackbar.showError(
          context,
          'Could not view file (HTTP ${e.response?.statusCode ?? 'Error'})',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('File view error: $e');
      }
      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (context != null && context.mounted) {
        AppSnackbar.showError(
          context,
          'Could not view file: ${e.toString().replaceAll('Exception: ', '')}',
        );
      }
    }
  }

  /// Downloads a file and saves it to the phone's public Downloads folder.
  static Future<void> downloadFileUrl(
    String fileUrl, {
    BuildContext? context,
  }) async {
    if (fileUrl.trim().isEmpty) return;
    final fullUrl = await _getAbsoluteUrl(fileUrl);

    if (kIsWeb) {
      final uri = Uri.parse(fullUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, webOnlyWindowName: '_blank');
      } else {
        if (context != null && context.mounted) {
          AppSnackbar.showError(context, 'Could not launch download');
        }
      }
      return;
    }

    final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);
    bool dialogShowing = false;

    if (context != null && context.mounted) {
      dialogShowing = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: false,
            child: AlertDialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: AppColors.deepForest,
                    ),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<double>(
                      valueListenable: progressNotifier,
                      builder: (ctx, value, _) {
                        final percentage = (value * 100).toInt();
                        return Text(
                          value > 0
                              ? 'Downloading File... $percentage%'
                              : 'Downloading File...',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.deepForest,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    try {
      final uri = Uri.parse(fullUrl);
      if (!uri.hasScheme || uri.host.isEmpty) {
        throw Exception('Invalid file URL');
      }

      final response = await _fetchFileBytesWithFallback(
        fullUrl,
        progressNotifier: progressNotifier,
      );

      if (kDebugMode) {
        debugPrint('✅ File response: ${response.statusCode}');
      }

      if (response.data == null || response.data!.isEmpty) {
        throw Exception('Empty file received');
      }

      final Uint8List bytes = Uint8List.fromList(response.data!);
      String fileName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : 'downloaded_file';
      fileName = fileName.split('?').first;
      if (fileName.isEmpty) fileName = 'downloaded_file';

      final mimeType = _getMimeType(fileName);

      await PublicFileSaver().save(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );

      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsBytes(bytes);

      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        dialogShowing = false;
      }

      if (context != null && context.mounted) {
        AppSnackbar.show(
          context,
          message: 'Saved to Downloads',
          type: AppSnackbarType.success,
          action: SnackBarAction(
            label: 'OPEN',
            textColor: Colors.amberAccent,
            onPressed: () {
              OpenFile.open(tempFile.path);
            },
          ),
        );
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint("❌ File URL: ${e.requestOptions.uri}");
        debugPrint("❌ Status: ${e.response?.statusCode}");
        debugPrint("❌ Response: ${e.response?.data}");
      }

      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (context != null && context.mounted) {
        AppSnackbar.showError(
          context,
          'Could not download file (HTTP ${e.response?.statusCode ?? 'Error'})',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('File download error: $e');
      }
      if (dialogShowing && context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (context != null && context.mounted) {
        AppSnackbar.showError(
          context,
          'Could not download file: ${e.toString().replaceAll('Exception: ', '')}',
        );
      }
    }
  }

  /// Alias for backward compatibility
  static Future<void> launchFileUrl(
    String fileUrl, {
    BuildContext? context,
  }) async {
    await viewFileUrl(fileUrl, context: context);
  }

  static String _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'txt':
        return 'text/plain';
      case 'csv':
        return 'text/csv';
      case 'zip':
        return 'application/zip';
      default:
        return 'application/octet-stream';
    }
  }
}
