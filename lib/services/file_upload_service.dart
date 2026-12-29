import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class FileUploadService {
  // Cloudinary configuration
  static const String cloudName = 'izmstqbu';
  static const String uploadPreset = 'product_catalog_files';

  // Existing Firebase Realtime Database
  static const String databaseUrl =
      'https://mini-product-catalog-default-rtdb.firebaseio.com/';

  final DatabaseReference _linksRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  ).ref('links');

  Future<String> uploadFile(PlatformFile file) async {
    final localPath = file.path;

    if (localPath == null) {
      throw Exception('The selected file does not have a local file path.');
    }

    // Cloudinary automatically detects the file type.
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/auto/upload',
    );

    final request = http.MultipartRequest('POST', uri);

    // Use the unsigned upload preset.
    request.fields['upload_preset'] = uploadPreset;

    // Attach the selected file.
    request.files.add(await http.MultipartFile.fromPath('file', localPath));

    // Send the upload request.
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    // Check Cloudinary's response.
    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      final errorMessage =
          responseData['error']?['message'] ??
          'Unknown Cloudinary upload error';

      throw Exception('Cloudinary upload failed: $errorMessage');
    }

    // Retrieve the uploaded file information.
    final downloadUrl = responseData['secure_url'] as String;
    final publicId = responseData['public_id'] as String;
    final resourceType = responseData['resource_type'] as String;

    // Save the download URL and file details in Firebase.
    final newLinkReference = _linksRef.push();

    await newLinkReference.set({
      'name': file.name,
      'url': downloadUrl,
      'publicId': publicId,
      'resourceType': resourceType,
      'provider': 'Cloudinary',
      'sizeBytes': file.size,
      'uploadedAt': ServerValue.timestamp,
    });

    return newLinkReference.key!;
  }
}
