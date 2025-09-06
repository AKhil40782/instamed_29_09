import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pulse_data.dart';

class IoTService {
  final String apiKey =
      '7WZVQ7XY5D7KVB5J'; // Replace with your ThingSpeak API key
  final String channelId = '2729935'; // Replace with your ThingSpeak channel ID

  Stream<PulseData> getPulseData() async* {
    while (true) {
      try {
        final response = await http.get(
          Uri.parse(
            'https://api.thingspeak.com/channels/$channelId/feeds/last.json?api_key=$apiKey',
          ),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          // Assuming field1 is pulse and field2 is temperature (adjust based on your ThingSpeak setup)
          int pulse = int.parse(data['field1'].toString());
          double temperature = double.parse(data['field2'].toString());
          yield PulseData(
            pulse: pulse,
            temperature: temperature,
            timestamp: DateTime.now(),
          );
        } else {
          throw Exception('Failed to fetch data from ThingSpeak');
        }
      } catch (e) {
        print('Error fetching ThingSpeak data: $e');
        yield PulseData(
          pulse: 0,
          temperature: 0,
          timestamp: DateTime.now(),
        ); // Fallback data in case of error
      }
      await Future.delayed(const Duration(seconds: 5)); // Poll every 5 seconds
    }
  }
}
