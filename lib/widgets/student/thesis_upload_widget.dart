import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ThesisUploadWidget extends StatefulWidget {
  final String? currentFilePath;
  final String? currentFileName;
  final double? currentFileSize;
  final Function(PlatformFile)? onFileSelected;
  final VoidCallback? onFileRemoved;
  final VoidCallback? onFileView;
  final double maxFileSizeMB;
  final List<String> allowedExtensions;
  final bool showFileInfo;
  final bool showActions;
  final String? title;
  final String? description;
  final Color? primaryColor;
  final Color? errorColor;
  final bool readOnly;

  const ThesisUploadWidget({
    super.key,
    this.currentFilePath,
    this.currentFileName,
    this.currentFileSize,
    this.onFileSelected,
    this.onFileRemoved,
    this.onFileView,
    this.maxFileSizeMB = 10.0,
    this.allowedExtensions = const ['pdf', 'doc', 'docx'],
    this.showFileInfo = true,
    this.showActions = true,
    this.title,
    this.description,
    this.primaryColor,
    this.errorColor,
    this.readOnly = false,
  });

  @override
  State<ThesisUploadWidget> createState() => _ThesisUploadWidgetState();
}

class _ThesisUploadWidgetState extends State<ThesisUploadWidget> {
  PlatformFile? _selectedFile;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadExistingFile();
  }

  void _loadExistingFile() {
    if (widget.currentFileName != null) {
      _selectedFile = PlatformFile(
        name: widget.currentFileName!,
        size: widget.currentFileSize ?? 0,
        path: widget.currentFilePath,
      );
    }
  }

  Future<void> _pickFile() async {
    if (widget.readOnly) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: widget.allowedExtensions,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Validation du fichier
        final validationResult = await _validateFile(file);
        if (!validationResult.isValid) {
          setState(() {
            _errorMessage = validationResult.errorMessage;
          });
          return;
        }

        setState(() {
          _selectedFile = file;
          _errorMessage = null;
        });

        widget.onFileSelected?.call(file);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: ${e.toString()}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<FileValidationResult> _validateFile(PlatformFile file) async {
    // Vérification de la taille
    final maxSize = widget.maxFileSizeMB * 1024 * 1024;
    if (file.size > maxSize) {
      return FileValidationResult(
        isValid: false,
        errorMessage:
            'Le fichier dépasse la taille maximale de ${widget.maxFileSizeMB}MB',
      );
    }

    // Vérification de l'extension
    final extension = file.name.split('.').last.toLowerCase();
    if (!widget.allowedExtensions.contains(extension)) {
      return FileValidationResult(
        isValid: false,
        errorMessage:
            'Type de fichier non autorisé. Formats acceptés: ${widget.allowedExtensions.join(', ').toUpperCase()}',
      );
    }

    // Vérification du nom de fichier
    if (file.name.isEmpty || file.name.length > 255) {
      return FileValidationResult(
        isValid: false,
        errorMessage: 'Nom de fichier invalide',
      );
    }

    return const FileValidationResult(isValid: true);
  }

  void _removeFile() {
    if (widget.readOnly) return;

    setState(() {
      _selectedFile = null;
      _errorMessage = null;
    });

    widget.onFileRemoved?.call();
  }

  void _viewFile() {
    if (_selectedFile?.path != null && widget.onFileView != null) {
      widget.onFileView!();
    }
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'txt':
        return Icons.text_fields;
      case 'zip':
      case 'rar':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileIconColor(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'txt':
        return Colors.green;
      case 'zip':
      case 'rar':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getFileSizeString(int size) {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  String _getFileExtension(String fileName) {
    return fileName.split('.').last.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = widget.primaryColor ?? theme.primaryColor;
    final errorColor = widget.errorColor ?? Colors.red;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            Row(
              children: [
                Icon(Icons.cloud_upload, color: primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title ?? 'Dépôt du mémoire',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Description
            if (widget.description != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  widget.description!,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ),

            // Zone de dépôt
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _errorMessage != null
                      ? errorColor
                      : Colors.grey.withOpacity(0.3),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
                color: widget.readOnly
                    ? Colors.grey[100]
                    : Colors.transparent,
              ),
              child: _selectedFile == null
                  ? _buildEmptyState(theme, primaryColor)
                  : _buildFileInfo(theme, primaryColor),
            ),

            // Message d'erreur
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: errorColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: errorColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: errorColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Informations sur les formats
            if (!widget.readOnly && _selectedFile == null) ...[
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informations :',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Formats acceptés : ${widget.allowedExtensions.join(', ').toUpperCase()}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '• Taille maximale : ${widget.maxFileSizeMB} MB',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_upload_outlined,
            size: 64,
            color: widget.readOnly ? Colors.grey : primaryColor.withOpacity(0.5),
          ),

          const SizedBox(height: 16),

          Text(
            widget.readOnly ? 'Aucun fichier' : 'Déposez votre fichier ici',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          if (!widget.readOnly)
            ElevatedButton(
              onPressed: _isLoading ? null : _pickFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Sélectionner un fichier'),
            ),
        ],
      ),
    );
  }

  Widget _buildFileInfo(ThemeData theme, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Informations du fichier
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getFileIconColor(_selectedFile!.name).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getFileIcon(_selectedFile!.name),
                  size: 28,
                  color: _getFileIconColor(_selectedFile!.name),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedFile!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getFileExtension(_selectedFile!.name),
                            style: TextStyle(
                              fontSize: 11,
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    if (widget.showFileInfo) ...[
                      Text(
                        'Taille : ${_getFileSizeString(_selectedFile!.size)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),

                      if (_selectedFile!.path != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          _selectedFile!.path!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Actions
          if (widget.showActions && !widget.readOnly) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.swap_horiz, size: 18),
                    label: const Text('Remplacer'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _removeFile,
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Supprimer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      foregroundColor: Colors.red,
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),

                if (widget.onFileView != null) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: _viewFile,
                    icon: const Icon(Icons.visibility, size: 24),
                    tooltip: 'Voir le fichier',
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class FileValidationResult {
  final bool isValid;
  final String? errorMessage;

  const FileValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}