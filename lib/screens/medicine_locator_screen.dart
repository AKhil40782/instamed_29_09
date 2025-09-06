import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../providers/user_provider.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth/login_screen.dart';

class MedicineLocatorScreen extends StatefulWidget {
  const MedicineLocatorScreen({super.key});

  @override
  _MedicineLocatorScreenState createState() => _MedicineLocatorScreenState();
}

class _MedicineLocatorScreenState extends State<MedicineLocatorScreen> {
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  String? _errorMessage;
  double _errorOpacity = 0.0;
  List<Map<String, dynamic>> _suggestedMedicines = [];
  Map<String, bool> _checkboxStates = {};
  Map<String, dynamic>? _prescriptionResult;

  // Shop details with coordinates
  final Map<String, Map<String, dynamic>> _shops = {
    "SB96ROas40evodHNtuNxAKYVOb62": {
      "name": "Shop 1",
      "latitude": 8.959021,
      "longitude": 77.312935,
    },
    "PhfpwhPdAYbpHQudE1s48Zdtmj92": {
      "name": "Shop 2",
      "latitude": 9.538611,
      "longitude": 77.700833,
    },
    "F03Jof1ci9VtOH3fySV40AiVvCm2": {
      "name": "Shop 3",
      "latitude": 9.5121,
      "longitude": 77.6341,
    },
  };

  Future<void> _searchMedicines() async {
    final symptoms = _symptomsController.text.trim();
    if (symptoms.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your symptoms.';
        _errorOpacity = 1.0;
      });
      return;
    }

    // Call Gemini AI API
    try {
      const apiKey = 'AIzaSyBpQDSqpDM8x8wXQSz0d_8rfeKk4KxNNsI';
      const url =
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent?key=$apiKey';

      final prompt = '''
Given the following symptoms: "$symptoms", suggest the 3 most common medicines used to treat these symptoms. For each medicine, provide the name and a brief description (2-3 lines). Format the response as a JSON array of objects, each with "name" and "description" fields. Example:
[
  {"name": "Paracetamol", "description": "Used to relieve pain and reduce fever. Commonly used for headaches, muscle aches, and colds."},
  {"name": "Ibuprofen", "description": "An anti-inflammatory drug that reduces pain and swelling. Often used for arthritis, menstrual cramps, and injuries."},
  {"name": "Cetirizine", "description": "An antihistamine used to relieve allergy symptoms like sneezing, itching, and runny nose."}
]
''';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = data['candidates'][0]['content']['parts'][0]['text'];

        // Clean the response to extract JSON (remove markdown if present)
        content = content.trim();
        if (content.startsWith('```json') && content.endsWith('```')) {
          content = content.substring(7, content.length - 3).trim();
        }

        // Parse the cleaned JSON
        final medicines = jsonDecode(content) as List<dynamic>;

        // Fetch availability for each medicine
        List<Map<String, dynamic>> updatedMedicines = [];
        for (var medicine in medicines) {
          final medicineName = medicine['name'].toString().toLowerCase();
          List<Map<String, dynamic>> availability = [];

          for (var shopUid in _shops.keys) {
            final doc = await FirebaseFirestore.instance
                .collection('shops')
                .doc(shopUid)
                .collection('inventory')
                .doc(medicineName)
                .get();
            if (doc.exists && (doc.data()!['stock'] as int) > 0) {
              availability.add({
                'shopUid': shopUid,
                'shopName': _shops[shopUid]!['name'],
                'latitude': _shops[shopUid]!['latitude'],
                'longitude': _shops[shopUid]!['longitude'],
              });
            }
          }

          updatedMedicines.add({
            'name': medicine['name'],
            'description': medicine['description'],
            'availability': availability,
          });

          // Initialize checkbox state
          _checkboxStates[medicine['name']] = false;
        }

        setState(() {
          _suggestedMedicines = updatedMedicines;
          _prescriptionResult = null; // Clear prescription search results
          _errorMessage = null;
          _errorOpacity = 0.0;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to fetch medicines: ${response.statusCode}';
          _errorOpacity = 1.0;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching medicines: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  Future<void> _searchByPrescription() async {
    final medicineName = _prescriptionController.text.trim();
    if (medicineName.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a medicine name.';
        _errorOpacity = 1.0;
      });
      return;
    }

    try {
      List<Map<String, dynamic>> availability = [];
      for (var shopUid in _shops.keys) {
        final doc = await FirebaseFirestore.instance
            .collection('shops')
            .doc(shopUid)
            .collection('inventory')
            .doc(medicineName.toLowerCase())
            .get();
        if (doc.exists && (doc.data()!['stock'] as int) > 0) {
          availability.add({
            'shopUid': shopUid,
            'shopName': _shops[shopUid]!['name'],
            'latitude': _shops[shopUid]!['latitude'],
            'longitude': _shops[shopUid]!['longitude'],
          });
        }
      }

      setState(() {
        _prescriptionResult = {
          'name': medicineName,
          'availability': availability,
        };
        _suggestedMedicines = []; // Clear symptoms search results
        _errorMessage = null;
        _errorOpacity = 0.0;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error searching for medicine: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  Future<void> _openGoogleMaps(double latitude, double longitude) async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      setState(() {
        _errorMessage = 'Could not open Google Maps.';
        _errorOpacity = 1.0;
      });
    }
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _prescriptionController.dispose();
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
                        'Find Medicine',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your symptoms or medicine name',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Symptoms Input and Search
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Symptoms Search Section
                      Text(
                        'Search by Symptoms',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _symptomsController,
                        decoration: InputDecoration(
                          labelText: 'Enter your symptoms',
                          labelStyle: GoogleFonts.poppins(
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _searchMedicines,
                        child: Text(
                          'Search',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Note: If you have a prescription, it is okay to use these medicines. If there isn’t any prescription, kindly contact a doctor.',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Prescription Search Section
                      Text(
                        'Search by Prescription',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _prescriptionController,
                        decoration: InputDecoration(
                          labelText: 'Enter medicine name',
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
                        onPressed: _searchByPrescription,
                        child: Text(
                          'Search by Prescription',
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
                      // Suggested Medicines (from Symptoms)
                      if (_suggestedMedicines.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Suggested Medicines',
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
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _suggestedMedicines.length,
                              itemBuilder: (context, index) {
                                final medicine = _suggestedMedicines[index];
                                final name = medicine['name'];
                                final description = medicine['description'];
                                final availability =
                                    medicine['availability'] as List<dynamic>;

                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color:
                                              Theme.of(context).dividerColor),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Checkbox(
                                              value: _checkboxStates[name] ??
                                                  false,
                                              onChanged: (bool? value) {
                                                setState(() {
                                                  _checkboxStates[name] =
                                                      value ?? false;
                                                });
                                              },
                                            ),
                                            Expanded(
                                              child: Text(
                                                name,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge!
                                                      .color,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          description,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        if (availability.isNotEmpty) ...[
                                          Text(
                                            'Available at:',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .color,
                                            ),
                                          ),
                                          Wrap(
                                            spacing: 8.0,
                                            children: availability.map((shop) {
                                              return GestureDetector(
                                                onTap: () => _openGoogleMaps(
                                                  shop['latitude'],
                                                  shop['longitude'],
                                                ),
                                                child: Text(
                                                  shop['shopName'],
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    color: Colors.blue,
                                                    decoration: TextDecoration
                                                        .underline,
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ] else ...[
                                          Text(
                                            'Not available in any shop.',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .error,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      // Prescription Search Results
                      if (_prescriptionResult != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Prescription Search Results',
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
                                    _prescriptionResult!['name'],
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
                                  if (_prescriptionResult!['availability']
                                      .isNotEmpty) ...[
                                    Text(
                                      'Available at:',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color,
                                      ),
                                    ),
                                    Wrap(
                                      spacing: 8.0,
                                      children:
                                          (_prescriptionResult!['availability']
                                                  as List<dynamic>)
                                              .map((shop) {
                                        return GestureDetector(
                                          onTap: () => _openGoogleMaps(
                                            shop['latitude'],
                                            shop['longitude'],
                                          ),
                                          child: Text(
                                            shop['shopName'],
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Colors.blue,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ] else ...[
                                    Text(
                                      'Not available in any shop.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color:
                                            Theme.of(context).colorScheme.error,
                                      ),
                                    ),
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
