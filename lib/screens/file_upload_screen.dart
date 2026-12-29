import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/file_upload_service.dart';

class FileUploadScreen extends StatefulWidget {
  const FileUploadScreen({super.key});

  @override
  State<FileUploadScreen> createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  final FileUploadService _uploadService = FileUploadService();

  PlatformFile? _selectedFile;
  bool _isUploading = false;

  Future<void> _selectFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: false,
      );

      if (!mounted || result == null || result.files.isEmpty) {
        return;
      }

      setState(() {
        _selectedFile = result.files.single;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select file: $e')));
    }
  }

  Future<void> _uploadSelectedFile() async {
    final file = _selectedFile;

    if (file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file first.')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      await _uploadService.uploadFile(file);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'File uploaded to Cloudinary and link saved successfully!',
          ),
        ),
      );

      setState(() => _selectedFile = null);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('File upload failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _selectedFile;

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Any File')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.cloud_upload_outlined, size: 76),

            const SizedBox(height: 16),

            const Text(
              'Select any file from your device and upload it to Cloudinary.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: _isUploading ? null : _selectFile,
              icon: const Icon(Icons.attach_file),
              label: const Text('Choose File'),
            ),

            if (file != null) ...[
              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.insert_drive_file),
                  title: Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${(file.size / 1024).toStringAsFixed(1)} KB'),
                  trailing: IconButton(
                    tooltip: 'Remove selected file',
                    onPressed:
                        _isUploading
                            ? null
                            : () => setState(() => _selectedFile = null),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed:
                  _isUploading || file == null ? null : _uploadSelectedFile,
              icon:
                  _isUploading
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.upload),
              label: Text(
                _isUploading ? 'Uploading...' : 'Upload to Cloudinary',
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'After uploading, the download URL is saved in Firebase Realtime Database under the "links" node.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
