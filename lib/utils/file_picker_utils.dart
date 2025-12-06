import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class FilePickerUtils {
  // Singleton pattern
  FilePickerUtils._privateConstructor();
  static final FilePickerUtils _instance = FilePickerUtils._privateConstructor();
  static FilePickerUtils get instance => _instance;

  // Pick single file
  static Future<PlatformFile?> pickSingleFile({
    List<String>? allowedExtensions,
    String? dialogTitle,
    bool withData = false,
    FileType type = FileType.custom,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions ?? AppConstants.allowedFileTypes,
        allowMultiple: false,
        withData: withData,
        dialogTitle: dialogTitle ?? 'Sélectionner un fichier',
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }
      return null;
    } catch (e) {
      _logError('Error picking single file', e);
      return null;
    }
  }

  // Pick multiple files
  static Future<List<PlatformFile>?> pickMultipleFiles({
    List<String>? allowedExtensions,
    String? dialogTitle,
    bool withData = false,
    FileType type = FileType.custom,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions ?? AppConstants.allowedFileTypes,
        allowMultiple: true,
        withData: withData,
        dialogTitle: dialogTitle ?? 'Sélectionner des fichiers',
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files;
      }
      return null;
    } catch (e) {
      _logError('Error picking multiple files', e);
      return null;
    }
  }

  // Pick single file and return File object
  static Future<File?> pickSingleFileAsFile({
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    final platformFile = await pickSingleFile(
      allowedExtensions: allowedExtensions,
      dialogTitle: dialogTitle,
    );

    if (platformFile != null && platformFile.path != null) {
      return File(platformFile.path!);
    }
    return null;
  }

  // Pick multiple files and return List<File>
  static Future<List<File>?> pickMultipleFilesAsFiles({
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    final platformFiles = await pickMultipleFiles(
      allowedExtensions: allowedExtensions,
      dialogTitle: dialogTitle,
    );

    if (platformFiles != null && platformFiles.isNotEmpty) {
      return platformFiles
          .where((file) => file.path != null)
          .map((file) => File(file.path!))
          .toList();
    }
    return null;
  }

  // File size formatting
  static String formatFileSize(int bytes, {bool short = false}) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    if (bytes <= 0) return short ? '0' : '0 Bytes';
    
    const digitGroups = 0;
    final i = (log(bytes) / log(1024)).floor();
    final size = bytes / pow(1024, i);
    
    if (short) {
      return '${size.toStringAsFixed(1)} ${units[i]}';
    } else {
      return '${size.toStringAsFixed(digitGroups)} ${units[i]}';
    }
  }

  // Get file extension
  static String getFileExtension(String fileName) {
    final parts = fileName.split('.');
    if (parts.length > 1) {
      return parts.last.toLowerCase();
    }
    return '';
  }

  // Get file name without extension
  static String getFileNameWithoutExtension(String fileName) {
    final extension = getFileExtension(fileName);
    if (extension.isNotEmpty) {
      return fileName.substring(0, fileName.length - extension.length - 1);
    }
    return fileName;
  }

  // File type validation
  static bool isFileTypeAllowed(String fileName, {List<String>? allowedTypes}) {
    final extension = getFileExtension(fileName);
    final types = allowedTypes ?? AppConstants.allowedFileTypes;
    return types.contains(extension);
  }

  static bool isFileSizeValid(int fileSize, {double? maxSizeMB}) {
    final maxSize = (maxSizeMB ?? AppConstants.maxFileSizeMB) * 1024 * 1024;
    return fileSize <= maxSize;
  }

  static Future<bool> validateFile(PlatformFile file, {
    List<String>? allowedTypes,
    double? maxSizeMB,
  }) async {
    // Check file type
    if (!isFileTypeAllowed(file.name, allowedTypes: allowedTypes)) {
      return false;
    }

    // Check file size
    if (!isFileSizeValid(file.size, maxSizeMB: maxSizeMB)) {
      return false;
    }

    // Additional validation could be added here
    // (e.g., virus scanning, content validation, etc.)

    return true;
  }

  // File icon and color utilities
  static IconData getFileIcon(String fileName) {
    final extension = getFileExtension(fileName);
    
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'txt':
        return Icons.text_snippet;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.archive;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'wmv':
      case 'mkv':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'ogg':
      case 'flac':
        return Icons.audio_file;
      default:
        return Icons.insert_drive_file;
    }
  }

  static Color getFileIconColor(String fileName) {
    final extension = getFileExtension(fileName);
    
    switch (extension) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'ppt':
      case 'pptx':
        return Colors.orange;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'txt':
        return Colors.grey;
      case 'zip':
      case 'rar':
      case '7z':
        return Colors.amber;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.purple;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'wmv':
      case 'mkv':
        return Colors.redAccent;
      case 'mp3':
      case 'wav':
      case 'ogg':
      case 'flac':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  // Get MIME type
  static String? getMimeType(String fileName) {
    final extension = getFileExtension(fileName);
    
    final mimeTypes = {
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'ppt': 'application/vnd.ms-powerpoint',
      'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'xls': 'application/vnd.ms-excel',
      'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'txt': 'text/plain',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'mp4': 'video/mp4',
      'mp3': 'audio/mpeg',
      'zip': 'application/zip',
    };
    
    return mimeTypes[extension];
  }

  // Helper methods
  static void _logError(String message, Object? error) {
    debugPrint('FilePickerUtils Error: $message');
    if (error != null) {
      debugPrint('Error details: $error');
    }
  }
}

// Extension methods for File class
extension FileExtension on File {
  String get name => path.split('/').last;
  String get extension => FilePickerUtils.getFileExtension(name);
  String get nameWithoutExtension => FilePickerUtils.getFileNameWithoutExtension(name);
  String get formattedSize => FilePickerUtils.formatFileSize(lengthSync());
  IconData get icon => FilePickerUtils.getFileIcon(name);
  Color get iconColor => FilePickerUtils.getFileIconColor(name);
  String? get mimeType => FilePickerUtils.getMimeType(name);
  
  Future<bool> validate({
    List<String>? allowedTypes,
    double? maxSizeMB,
  }) async {
    return FilePickerUtils.validateFile(
      PlatformFile(
        name: name,
        size: lengthSync(),
        path: path,
      ),
      allowedTypes: allowedTypes,
      maxSizeMB: maxSizeMB,
    );
  }
}