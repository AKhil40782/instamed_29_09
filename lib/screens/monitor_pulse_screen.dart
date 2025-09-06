import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../providers/user_provider.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth/login_screen.dart';

class MonitorPulseScreen extends StatefulWidget {
  const MonitorPulseScreen({super.key});

  @override
  _MonitorPulseScreenState createState() => _MonitorPulseScreenState();
}

class _MonitorPulseScreenState extends State<MonitorPulseScreen> {
  final TextEditingController _channelController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();
  String? _errorMessage;
  double _errorOpacity = 0.0;
  Map<String, dynamic>? _pulseResult;

  Future<void> _checkPulse() async {
    final channelId = _channelController.text.trim();
    final apiKey = _apiKeyController.text.trim();

    if (channelId.isEmpty || apiKey.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both channel number and API key.';
        _errorOpacity = 1.0;
      });
      return;
    }

    // Fetch pulse data from ThingSpeak
    try {
      final url =
          'https://api.thingspeak.com/channels/$channelId/feeds.json?api_key=$apiKey&results=1';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['feeds'] == null || data['feeds'].isEmpty) {
          setState(() {
            _errorMessage = 'No pulse data found in the channel.';
            _errorOpacity = 1.0;
          });
          return;
        }

        // Extract the latest pulse rate from field1
        final pulseRate =
            int.tryParse(data['feeds'][0]['field1']?.toString() ?? '');
        if (pulseRate == null || pulseRate <= 0 || pulseRate > 300) {
          setState(() {
            _errorMessage =
                'Invalid pulse rate data. Please ensure the data is a realistic value (0-300 bpm).';
            _errorOpacity = 1.0;
          });
          return;
        }

        // Analyze pulse rate
        String status;
        String alert;
        List<String> precautions = [];

        if (pulseRate > 100) {
          status = 'Tachycardia';
          alert =
              'Alert: Your pulse rate is $pulseRate bpm, which indicates Tachycardia (high heart rate).';
          precautions = [
            'Rest and avoid strenuous activity.',
            'Stay hydrated and avoid caffeine or stimulants.',
            'Consult a doctor immediately if you feel dizzy or short of breath.',
          ];
        } else if (pulseRate < 60) {
          status = 'Bradycardia';
          alert =
              'Alert: Your pulse rate is $pulseRate bpm, which indicates Bradycardia (low heart rate).';
          precautions = [
            'Avoid sudden movements and rest for a while.',
            'Keep warm and monitor for symptoms like fainting or fatigue.',
            'Seek medical advice if symptoms persist or worsen.',
          ];
        } else {
          status = 'Normal';
          alert = 'Pulse rate is normal, no need to worry.';
          precautions = [];
        }

        setState(() {
          _pulseResult = {
            'pulseRate': pulseRate,
            'status': status,
            'alert': alert,
            'precautions': precautions,
          };
          _errorMessage = null;
          _errorOpacity = 0.0;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to fetch pulse data: ${response.statusCode}';
          _errorOpacity = 1.0;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching pulse data: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  @override
  void dispose() {
    _channelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 40.0, horizontal: 24.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 40), // Space for top buttons
                      Text(
                        'Monitor Pulse',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Check your pulse rate for arrhythmia',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Input Fields and Check Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _channelController,
                        decoration: InputDecoration(
                          labelText: 'ThingSpeak Channel Number',
                          labelStyle: GoogleFonts.poppins(
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _apiKeyController,
                        decoration: InputDecoration(
                          labelText: 'ThingSpeak API Key',
                          labelStyle: GoogleFonts.poppins(
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _checkPulse,
                        child: Text(
                          'Check Pulse',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Error Message
                      AnimatedOpacity(
                        opacity: _errorOpacity,
                        duration: const Duration(milliseconds: 300),
                        child: _errorMessage != null
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.poppins(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      // Pulse Analysis Results
                      if (_pulseResult != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pulse Analysis',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .color,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Theme.of(context).dividerColor),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pulse Rate: ${_pulseResult!['pulseRate']} bpm',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Status: ${_pulseResult!['status']}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _pulseResult!['status'] == 'Normal'
                                          ? Colors.green
                                          : Theme.of(context)
                                              .colorScheme
                                              .error, // Fixed syntax error
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _pulseResult!['alert'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                  if (_pulseResult!['precautions']
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Precautions:',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color,
                                      ),
                                    ),
                                    ..._pulseResult!['precautions']
                                        .map<Widget>((precaution) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            left: 8.0, top: 4.0),
                                        child: Text(
                                          '• $precaution',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Top Buttons Row (Logout, Back, ThemeToggle)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.logout,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                      ),
                      onPressed: () {
                        Provider.of<UserProvider>(context, listen: false)
                            .clearUser();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginScreen()),
                        );
                      },
                      tooltip: 'Logout',
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      tooltip: 'Back',
                    ),
                  ],
                ),
                const ThemeToggleButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
