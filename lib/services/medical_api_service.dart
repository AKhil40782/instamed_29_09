import 'dart:convert';
import 'package:http/http.dart' as http;

class MedicalApiService {
  final String apiKey =
      '86502da7ae7685cd6a97594ab23548d7'; // Replace with your API key
  final String appId = '44e550fa'; // Replace with your app ID

  Future<List<String>> getMedicationSuggestions(String symptoms) async {
    final response = await http.post(
      Uri.parse('https://api.infermedica.com/v3/parse'),
      headers: {
        'App-Id': appId,
        'App-Key': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'text': symptoms}),
    );

    if (response.statusCode == 200) {
      // Simplified response; actual parsing depends on API response structure
      return ['Paracetamol', 'Ibuprofen']; // Mock response for now
    } else {
      throw Exception('Failed to fetch medication suggestions');
    }
  }
}
