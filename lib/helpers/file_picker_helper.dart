import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'static_data.dart' as Statics;

/*
// Example 1: Pick an audio file with a 25 MB limit
final audioFile = await AppFilePicker.pickFile(
  context: context,
  mode: FilePickMode.audioOnly,
  maxNonImageSizeMb: 25.0,
);

// Example 2: Pick an image with a Camera/Gallery prompt sheet
final photo = await AppFilePicker.pickImage(
  context: context,
  choice: ImageSourceChoice.prompt,
  maxImageSizeMb: 5.0,
);

// Example 3: When backend upgrades to Multipart/Form-data:
final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
request.files.add(await pickedFile.toMultipartFile(fieldName: 'attachment'));
final streamedResponse = await request.send();
*/

/// Pick mode supported by [AppFilePicker]
enum FilePickMode {
  /// Allows picking any supported file (Images, PDF, Documents, Audio, Video, etc.)
  any,

  /// Restricted to images only (Camera or Gallery)
  imageOnly,

  /// Restricted to audio files only (MP3, WAV, M4A, AAC, OGG, FLAC, AMR)
  audioOnly,

  /// Custom extension list defined by caller
  custom,
}

/// Preferred source when picking images
enum ImageSourceChoice {
  /// Prompt the user with a modal sheet to choose between Camera or Gallery
  prompt,

  /// Open device Camera directly
  camera,

  /// Open device Gallery directly
  gallery,
}

/// Standardized file result model representing a picked and validated file.
/// Provides both current Base64 encoding AND future-proof multipart form-data support.
class AppPickedFile {
  /// The local File on disk
  final File file;

  /// Absolute path of the file
  final String path;

  /// File name with extension (e.g. "recording.mp3", "vrutta.jpg")
  final String name;

  /// Lowercase extension without the leading dot (e.g. "jpg", "pdf", "mp3")
  final String extension;

  /// Byte contents of the file (already compressed if applicable)
  final Uint8List bytes;

  /// File size in bytes
  final int sizeInBytes;

  /// Whether image compression was applied to this file
  final bool wasCompressed;

  AppPickedFile({
    required this.file,
    required this.path,
    required this.name,
    required this.extension,
    required this.bytes,
    required this.sizeInBytes,
    this.wasCompressed = false,
  });

  /// Size formatted in Megabytes
  double get sizeInMb => sizeInBytes / (1024 * 1024);

  /// Raw Base64 string without data URI prefix
  String get rawBase64 => base64Encode(bytes);

  /// Auto-resolved MIME type string (e.g. "image/jpeg", "audio/mp3", "application/pdf")
  String get mimeType => AppFilePicker.resolveMimeType(extension);

  /// Whether this file is an image
  bool get isImage => AppFilePicker.isImageExtension(extension);

  /// Whether this file is an audio recording
  bool get isAudio => AppFilePicker.isAudioExtension(extension);

  /// Data URI formatted Base64 string for legacy APIs (e.g. SaveEventVruttaForApp).
  /// Generates:
  /// - "data:image/jpeg;base64,..." for images
  /// - "data:file/mp3;base64,..." or "data:file/pdf;base64,..." for other files
  String get base64DataUrl {
    if (isImage) {
      final ext = extension == 'jpg' ? 'jpeg' : extension;
      return 'data:image/$ext;base64,$rawBase64';
    }
    return 'data:file/$extension;base64,$rawBase64';
  }

  // ---------------------------------------------------------------------------
  // FUTURE-PROOF MULTIPART / FORMDATA SUPPORT
  // ---------------------------------------------------------------------------

  /// Creates an [http.MultipartFile] for multipart/form-data upload endpoints.
  /// Works out-of-the-box as soon as backend upgrades to multipart!
  Future<http.MultipartFile> toMultipartFile({String fieldName = 'file'}) async {
    if (await file.exists()) {
      return http.MultipartFile.fromPath(fieldName, path, filename: name);
    }
    return http.MultipartFile.fromBytes(fieldName, bytes, filename: name);
  }

  /// Synchronous variant using the memory-resident bytes
  http.MultipartFile toMultipartFileFromBytes({String fieldName = 'file'}) {
    return http.MultipartFile.fromBytes(fieldName, bytes, filename: name);
  }
}

/// Global, centralized utility for file picking, size validation, background
/// image compression, and payload preparation.
class AppFilePicker {
  AppFilePicker._();

  static const double kDefaultMaxImageSizeMb = 5.0;
  static const double kDefaultMaxNonImageSizeMb = 10.0;

  static const List<String> kImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
    'heic',
    'heif',
  ];

  static const List<String> kAudioExtensions = [
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
    'flac',
    'amr',
  ];

  static bool isImageExtension(String ext) {
    return kImageExtensions.contains(ext.trim().toLowerCase().replaceAll('.', ''));
  }

  static bool isAudioExtension(String ext) {
    return kAudioExtensions.contains(ext.trim().toLowerCase().replaceAll('.', ''));
  }

  static String resolveMimeType(String ext) {
    final clean = ext.trim().toLowerCase().replaceAll('.', '');
    switch (clean) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'm4a':
        return 'audio/mp4';
      case 'aac':
        return 'audio/aac';
      case 'ogg':
        return 'audio/ogg';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'mp4':
        return 'video/mp4';
      default:
        return 'application/octet-stream';
    }
  }

  /// Single global entry point for picking and processing any file.
  ///
  /// - [mode]: [FilePickMode.any], [FilePickMode.imageOnly], [FilePickMode.audioOnly], or [FilePickMode.custom]
  /// - [maxImageSizeMb]: Fixed limit for images (default: 5.0 MB). If > 5 MB, auto-compresses.
  /// - [maxNonImageSizeMb]: Variable limit for other files (audio, pdf, etc.), e.g. 10.0 MB or 25.0 MB.
  /// - [allowedExtensions]: Optional whitelist of extensions when [mode] is [FilePickMode.custom].
  /// - [imageSource]: When picking images, choose [ImageSourceChoice.prompt], [ImageSourceChoice.camera], or [ImageSourceChoice.gallery].
  static Future<AppPickedFile?> pickFile({
    BuildContext? context,
    FilePickMode mode = FilePickMode.any,
    ImageSourceChoice imageSource = ImageSourceChoice.prompt,
    double maxImageSizeMb = kDefaultMaxImageSizeMb,
    double maxNonImageSizeMb = kDefaultMaxNonImageSizeMb,
    List<String>? allowedExtensions,
  }) async {
    try {
      if (mode == FilePickMode.imageOnly) {
        return await _pickImageFile(
          context: context,
          choice: imageSource,
          maxImageSizeMb: maxImageSizeMb,
        );
      }

      // Determine allowed extensions for FilePicker
      List<String>? extensionsToPass;
      FileType pickerType = FileType.any;

      if (mode == FilePickMode.audioOnly) {
        pickerType = FileType.custom;
        extensionsToPass = kAudioExtensions;
      } else if (mode == FilePickMode.custom && allowedExtensions != null && allowedExtensions.isNotEmpty) {
        pickerType = FileType.custom;
        extensionsToPass = allowedExtensions.map((e) => e.replaceAll('.', '').toLowerCase()).toList();
      }

      final result = await FilePicker.platform.pickFiles(
        type: pickerType,
        allowedExtensions: extensionsToPass,
        withData: kIsWeb,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final picked = result.files.first;
      final rawExt = (picked.extension ?? '').trim().toLowerCase().replaceAll('.', '');
      final ext = rawExt.isEmpty ? 'dat' : rawExt;
      final isImg = isImageExtension(ext);
      final maxNonImageBytes = (maxNonImageSizeMb * 1024 * 1024).round();

      // Pre-read metadata size check for non-image files so huge files are not
      // loaded into memory before rejecting them.
      if (!isImg && picked.size > 0 && picked.size > maxNonImageBytes) {
        final shouldRePick = await _handleFileSizeExceeded(
          context: context,
          fileName: picked.name,
          fileSizeBytes: picked.size,
          maxMb: maxNonImageSizeMb,
        );
        if (shouldRePick && (context == null || context.mounted)) {
          return pickFile(
            context: context,
            mode: mode,
            imageSource: imageSource,
            maxImageSizeMb: maxImageSizeMb,
            maxNonImageSizeMb: maxNonImageSizeMb,
            allowedExtensions: allowedExtensions,
          );
        }
        return null;
      }

      Uint8List? bytes = picked.bytes;
      if (bytes == null && picked.path != null) {
        bytes = await File(picked.path!).readAsBytes();
      }

      if (bytes == null || bytes.isEmpty) {
        Statics.showToast(Statics.getLabel('FailedToReadFile', returnKey: true));
        return null;
      }

      final localFile = picked.path != null ? File(picked.path!) : null;

      // 1. Process as Image (5 MB limit with auto-compression)
      if (isImg) {
        final processed = await _processImageBytes(
          context: context,
          rawBytes: bytes,
          sourceFile: localFile,
          fileName: picked.name,
          extension: ext,
          maxImageSizeMb: maxImageSizeMb,
        );
        if (processed.shouldRePick && (context == null || context.mounted)) {
          return pickFile(
            context: context,
            mode: mode,
            imageSource: imageSource,
            maxImageSizeMb: maxImageSizeMb,
            maxNonImageSizeMb: maxNonImageSizeMb,
            allowedExtensions: allowedExtensions,
          );
        }
        return processed.file;
      }

      // 2. Fallback byte-size check for non-image files (e.g. if metadata size was 0)
      if (bytes.lengthInBytes > maxNonImageBytes) {
        final shouldRePick = await _handleFileSizeExceeded(
          context: context,
          fileName: picked.name,
          fileSizeBytes: bytes.lengthInBytes,
          maxMb: maxNonImageSizeMb,
        );
        if (shouldRePick && (context == null || context.mounted)) {
          return pickFile(
            context: context,
            mode: mode,
            imageSource: imageSource,
            maxImageSizeMb: maxImageSizeMb,
            maxNonImageSizeMb: maxNonImageSizeMb,
            allowedExtensions: allowedExtensions,
          );
        }
        return null;
      }

      return AppPickedFile(
        file: localFile ?? File(''),
        path: picked.path ?? '',
        name: picked.name,
        extension: ext,
        bytes: bytes,
        sizeInBytes: bytes.lengthInBytes,
        wasCompressed: false,
      );
    } catch (e, stack) {
      dev.log('[AppFilePicker] Error picking file: $e', stackTrace: stack);
      Statics.showToast(Statics.getLabel('ProblemMassage', returnKey: true));
      return null;
    }
  }

  /// Convenience method dedicated to picking an image (Camera or Gallery)
  static Future<AppPickedFile?> pickImage({
    BuildContext? context,
    ImageSourceChoice choice = ImageSourceChoice.prompt,
    double maxImageSizeMb = kDefaultMaxImageSizeMb,
  }) async {
    return _pickImageFile(
      context: context,
      choice: choice,
      maxImageSizeMb: maxImageSizeMb,
    );
  }

  // ---------------------------------------------------------------------------
  // INTERNAL HELPERS
  // ---------------------------------------------------------------------------

  static Future<AppPickedFile?> _pickImageFile({
    BuildContext? context,
    required ImageSourceChoice choice,
    required double maxImageSizeMb,
  }) async {
    ImageSource? source;

    if (choice == ImageSourceChoice.camera) {
      source = ImageSource.camera;
    } else if (choice == ImageSourceChoice.gallery) {
      source = ImageSource.gallery;
    } else {
      if (context != null) {
        source = await showImageSourceDialog(context);
      } else {
        source = ImageSource.gallery;
      }
    }

    if (source == null) return null;

    final xFile = await ImagePicker().pickImage(source: source);
    if (xFile == null) return null;

    final file = File(xFile.path);
    final bytes = await file.readAsBytes();
    final name = xFile.name.isNotEmpty ? xFile.name : xFile.path.split(Platform.pathSeparator).last;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : 'jpg';

    final processed = await _processImageBytes(
      context: context,
      rawBytes: bytes,
      sourceFile: file,
      fileName: name,
      extension: ext,
      maxImageSizeMb: maxImageSizeMb,
    );
    if (processed.shouldRePick && (context == null || context.mounted)) {
      return _pickImageFile(
        context: context,
        choice: choice,
        maxImageSizeMb: maxImageSizeMb,
      );
    }
    return processed.file;
  }

  static Future<({AppPickedFile? file, bool shouldRePick})> _processImageBytes({
    BuildContext? context,
    required Uint8List rawBytes,
    required File? sourceFile,
    required String fileName,
    required String extension,
    required double maxImageSizeMb,
  }) async {
    final maxSizeBytes = (maxImageSizeMb * 1024 * 1024).round();

    // If already below threshold, keep original bytes and full quality
    if (rawBytes.lengthInBytes <= maxSizeBytes) {
      return (
        file: AppPickedFile(
          file: sourceFile ?? File(''),
          path: sourceFile?.path ?? '',
          name: fileName,
          extension: extension,
          bytes: rawBytes,
          sizeInBytes: rawBytes.lengthInBytes,
          wasCompressed: false,
        ),
        shouldRePick: false,
      );
    }

    // Image is larger than limit — run compression in background isolate
    dev.log('[AppFilePicker] Image size (${(rawBytes.lengthInBytes / (1024 * 1024)).toStringAsFixed(2)} MB) > ${maxImageSizeMb} MB. Compressing in background isolate...');

    final compressed = await compute(
      _compressImageIsolate,
      _ImageCompressionParams(rawBytes, maxSizeBytes),
    );

    if (compressed == null || compressed.lengthInBytes > maxSizeBytes) {
      // Exceeds limit even after compression
      final actualBytes = compressed?.lengthInBytes ?? rawBytes.lengthInBytes;
      dev.log('[AppFilePicker] Image exceeds $maxImageSizeMb MB even after compression ($actualBytes bytes).');
      final msg = Statics.getLabel('imageCompressFailed', returnKey: true);
      final resolvedMsg = (msg.isNotEmpty && msg != 'imageCompressFailed')
          ? msg
          : 'Image exceeds ${maxImageSizeMb.toInt()} MB even after compression. Please choose a smaller image.';
      final shouldRePick = await _handleFileSizeExceeded(
        context: context,
        fileName: fileName,
        fileSizeBytes: actualBytes,
        maxMb: maxImageSizeMb,
        customMessage: resolvedMsg,
      );
      return (file: null, shouldRePick: shouldRePick);
    }

    dev.log('[AppFilePicker] Compressed successfully to ${(compressed.lengthInBytes / (1024 * 1024)).toStringAsFixed(2)} MB.');

    // Save compressed bytes back to file if possible, or create temp file
    File finalFile;
    if (sourceFile != null && await sourceFile.exists()) {
      try {
        final compressedFile = File('${sourceFile.path}_compressed.jpg');
        await compressedFile.writeAsBytes(compressed);
        finalFile = compressedFile;
      } catch (_) {
        finalFile = sourceFile;
      }
    } else {
      finalFile = File('');
    }

    return (
      file: AppPickedFile(
        file: finalFile,
        path: finalFile.path,
        name: fileName,
        extension: extension == 'png' ? 'png' : 'jpg',
        bytes: compressed,
        sizeInBytes: compressed.lengthInBytes,
        wasCompressed: true,
      ),
      shouldRePick: false,
    );
  }

  /// Shows a blocking popup dialog when [context] is mounted so the user clearly
  /// sees why the selected file was rejected and can immediately choose another.
  /// Falls back to a toast if no mounted [context] is provided.
  static Future<bool> _handleFileSizeExceeded({
    required BuildContext? context,
    required String fileName,
    required int fileSizeBytes,
    required double maxMb,
    String? customMessage,
  }) async {
    final maxLabel = maxMb % 1 == 0 ? maxMb.toInt().toString() : maxMb.toStringAsFixed(1);
    final selectedMbStr = (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2);

    if (context == null || !context.mounted) {
      if (customMessage != null && customMessage.isNotEmpty) {
        Statics.showToast(customMessage);
      } else {
        _showLargeFileToast(maxMb);
      }
      return false;
    }

    final titleRaw = Statics.getLabel('fileTooLargeTitle', returnKey: true);
    final title = (titleRaw.isNotEmpty && titleRaw != 'fileTooLargeTitle') ? titleRaw : 'File Too Large';

    String bodyText;
    if (customMessage != null && customMessage.isNotEmpty) {
      bodyText = customMessage;
    } else {
      final template = Statics.getLabel('fileSizeExceedsDetailed', returnKey: true);
      if (template.isNotEmpty && template != 'fileSizeExceedsDetailed') {
        bodyText = template
            .replaceAll('{max}', maxLabel)
            .replaceAll('{name}', fileName)
            .replaceAll('{size}', selectedMbStr);
      } else {
        bodyText = 'This app cannot let you pick files larger than $maxLabel MB.\n\nSelected file "$fileName" is $selectedMbStr MB. Please choose a smaller file.';
      }
    }

    final action = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                ),
              ),
            ],
          ),
          content: Text(
            bodyText,
            style: TextStyle(fontSize: 14, height: 1.45, color: Colors.grey.shade800),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(Statics.getLabel('Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8E24AA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(Statics.getLabel('chooseDifferent')),
            ),
          ],
        );
      },
    );

    return action == true;
  }

  static void _showLargeFileToast(double maxMb) {
    final template = Statics.getLabel('fileSizeExceedsLimit', returnKey: true);
    if (template.isNotEmpty && template != 'fileSizeExceedsLimit') {
      Statics.showToast(template.replaceAll('{max}', maxMb.toInt().toString()));
    } else {
      Statics.showToast('File size exceeds ${maxMb.toInt()} MB. Cannot be uploaded.');
    }
  }

  /// Modern modal bottom sheet allowing the user to select Camera or Gallery
  static Future<ImageSource?> showImageSourceDialog(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  Statics.getLabel('chooseFileSource', returnKey: true),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPickerOption(
                      icon: Icons.camera_alt_rounded,
                      title: Statics.getLabel('camera', returnKey: true),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                    _buildPickerOption(
                      icon: Icons.photo_library_rounded,
                      title: Statics.getLabel('gallery', returnKey: true),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildPickerOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: Colors.deepOrange),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ISOLATE IMAGE COMPRESSION
// -----------------------------------------------------------------------------

class _ImageCompressionParams {
  final Uint8List bytes;
  final int targetMaxBytes;

  _ImageCompressionParams(this.bytes, this.targetMaxBytes);
}

/// Runs on a background isolate via [compute] so the main UI thread never freezes.
Uint8List? _compressImageIsolate(_ImageCompressionParams params) {
  try {
    final original = img.decodeImage(params.bytes);
    if (original == null) return null;

    int currentWidth = original.width;
    int currentHeight = original.height;
    const maxDimension = 2048;

    // Step 1: Initial downscale if resolution is exceptionally high (> 2048px on longest side)
    if (currentWidth > maxDimension || currentHeight > maxDimension) {
      if (currentWidth >= currentHeight) {
        currentHeight = (currentHeight * (maxDimension / currentWidth)).round();
        currentWidth = maxDimension;
      } else {
        currentWidth = (currentWidth * (maxDimension / currentHeight)).round();
        currentHeight = maxDimension;
      }
    }

    img.Image currentImg =
        (currentWidth != original.width || currentHeight != original.height) ? img.copyResize(original, width: currentWidth, height: currentHeight, interpolation: img.Interpolation.linear) : original;

    int quality = 85;
    Uint8List compressed = Uint8List.fromList(img.encodeJpg(currentImg, quality: quality));

    // Step 2: Iterative quality + dimension reduction until under targetMaxBytes
    int iteration = 0;
    while (compressed.lengthInBytes > params.targetMaxBytes && iteration < 6) {
      iteration++;
      quality = (quality * 0.8).round().clamp(25, 85);
      currentWidth = (currentWidth * 0.85).round();
      currentHeight = (currentHeight * 0.85).round();
      currentImg = img.copyResize(currentImg, width: currentWidth, height: currentHeight, interpolation: img.Interpolation.linear);
      compressed = Uint8List.fromList(img.encodeJpg(currentImg, quality: quality));
    }

    return compressed;
  } catch (e) {
    dev.log('Error inside _compressImageIsolate: $e');
    return null;
  }
}
