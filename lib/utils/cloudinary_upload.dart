import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

Future<String?> uploadPdfToCloudinary(
  dynamic fileData, // Can be File (Mobile) or Uint8List (Web)
  String folderPath,
) async {
  try {
    const cloudName = "dchhzqom2";
    const uploadPreset = "pyq_upload";

    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/raw/upload",
    );

    final request = http.MultipartRequest("POST", uri);

    request.fields['upload_preset'] = uploadPreset;
    request.fields['folder'] = folderPath;
    request.fields['resource_type'] = "raw";

    if (kIsWeb) {
      // Logic for Web: fileData is Uint8List
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileData as List<int>,
          filename: 'upload.pdf',
        ),
      );
    } else {
      // Logic for Mobile: fileData is File
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          (fileData as File).path,
        ),
      );
    }

    final response = await request.send();
    final resBody = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint("❌ Cloudinary error: $resBody");
      return null;
    }

    final json = jsonDecode(resBody);
    return json['secure_url'];
  } catch (e) {
    debugPrint("❌ Upload exception: $e");
    return null;
  }
}