import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:talkive_mobile/config.dart';

class ChatbotService {
  static const String baseUrl = '${AppConfig.baseUrl}/api';

  Future<String> sendMessage({
    required String message,
    required String mode,
    required String language,
    int? userId,
    int? tutorId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': message,
        'mode': mode,
        'language': language,
        'userId': userId,
        'tutorId': tutorId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['reply'] ?? 'Tidak ada balasan.';
    } else {
      throw Exception('Gagal menghubungi server');
    }
  }

  Future<List<Map<String, dynamic>>> fetchHistory({
    int? userId,
    int? tutorId,
  }) async {
    String url = '$baseUrl/chat/history?';
    if (userId != null) url += 'userId=$userId';
    if (tutorId != null) url += 'tutorId=$tutorId';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data
          .map(
            (e) => {
              'sender': e['sender'] == 'USER' ? 'user' : 'bot',
              'text': e['message'] ?? '',
            },
          )
          .toList();
    } else {
      throw Exception('Gagal memuat histori');
    }
  }

  Future<bool> clearHistory({int? userId, int? tutorId}) async {
    String url = '$baseUrl/chat/history?';
    if (userId != null) url += 'userId=$userId';
    if (tutorId != null) url += 'tutorId=$tutorId';

    final response = await http.delete(Uri.parse(url));
    return response.statusCode == 200;
  }
}
