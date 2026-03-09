import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {

  static const String cloudName = "dchhzqom2";
  static const String uploadPreset = "flutter_unsigned";

  static Future<String?> uploadReceipt(File imageFile) async {

    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );

    final request = http.MultipartRequest("POST", uri);

    request.fields['upload_preset'] = uploadPreset;
    request.fields['folder'] = "payment_receipts";

    request.files.add(
      await http.MultipartFile.fromPath(
        "file",
        imageFile.path,
      ),
    );

    final response = await request.send();
    final res = await http.Response.fromStream(response);

    if (response.statusCode == 200) {

      final data = jsonDecode(res.body);

      return data['secure_url'];
    }

    return null;
  }
}