import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class AiImageApiServices {
  Future<Uint8List> removeBgApi(String imagePath) async {
    final uri = Uri.parse("https://api.remove.bg/v1.0/removebg");
    const apiKey = String.fromEnvironment("REMOVE_IMAGE_BG_API_KEY");

    if (apiKey.isEmpty) {
      throw Exception("API key is not set. Use --dart-define=REMOVE_IMAGE_BG_API_KEY=your_key");
    }

    final imageFile = File(imagePath);
    if (!await imageFile.exists()) {
      throw Exception("Image not found at path: $imagePath");
    }

    final request = http.MultipartRequest("POST", uri)
      ..headers.addAll({
        "X-API-Key": apiKey,
        "Connection": "close",
      })
      ..files.add(await http.MultipartFile.fromPath("image_file", imagePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    log("AI Response: ${response.statusCode}");
    
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception("Error occurred with response ${response.body}");
    }
  }
}
