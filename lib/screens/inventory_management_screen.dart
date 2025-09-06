import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // For Google Maps redirection
import '../providers/user_provider.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth/login_screen.dart'; // For logout navigation

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  _InventoryManagementScreenState createState() =>
      _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  final TextEditingController _newMedicineController = TextEditingController();
  final TextEditingController _initialStockController = TextEditingController();
  String? _errorMessage;
  double _errorOpacity = 0.0;
  final Random _random = Random();

  @override
  void dispose() {
    _newMedicineController.dispose();
    _initialStockController.dispose();
    super.dispose();
  }

  Future<void> _updateStock(
      String medicineId, int currentStock, bool increment) async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    int newStock = increment ? currentStock + 1 : currentStock - 1;
    if (newStock < 0) newStock = 0;

    try {
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(user.uid)
          .collection('inventory')
          .doc(medicineId)
          .update({'stock': newStock});
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to update stock: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  Future<void> _addNewMedicine() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    final medicineName = _newMedicineController.text.trim();
    final stockText = _initialStockController.text.trim();

    if (medicineName.isEmpty || stockText.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a medicine name and initial stock.';
        _errorOpacity = 1.0;
      });
      return;
    }

    final stock = int.tryParse(stockText);
    if (stock == null || stock < 0) {
      setState(() {
        _errorMessage = 'Please enter a valid stock number.';
        _errorOpacity = 1.0;
      });
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(user.uid)
          .collection('inventory')
          .doc(medicineName.toLowerCase())
          .set({
        'name': medicineName,
        'stock': stock,
      });
      _newMedicineController.clear();
      _initialStockController.clear();
      setState(() {
        _errorMessage = null;
        _errorOpacity = 0.0;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to add medicine: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  Future<void> _preloadMedicines() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    final commonMedicines = [
      "Paracetamol",
      "Ibuprofen",
      "Amoxicillin",
      "Azithromycin",
      "Ciprofloxacin",
      "Metronidazole",
      "Omeprazole",
      "Pantoprazole",
      "Ranitidine",
      "Domperidone",
      "Cetirizine",
      "Loratadine",
      "Montelukast",
      "Salbutamol",
      "Budesonide",
      "Aspirin",
      "Clopidogrel",
      "Atorvastatin",
      "Simvastatin",
      "Metformin",
      "Glimepiride",
      "Sitagliptin",
      "Amlodipine",
      "Losartan",
      "Atenolol",
      "Hydrochlorothiazide",
      "Enalapril",
      "Diclofenac",
      "Tramadol",
      "Codeine",
      "Morphine",
      "Alprazolam",
      "Diazepam",
      "Fluoxetine",
      "Sertraline",
      "Paroxetine",
      "Escitalopram",
      "Levothyroxine",
      "Methotrexate",
      "Prednisolone",
      "Hydrocortisone",
      "Dexamethasone",
      "Insulin",
      "Gliclazide",
      "Doxycycline",
      "Cephalexin",
      "Clarithromycin",
      "Erythromycin",
      "Fluconazole",
      "Itraconazole",
      "Acyclovir",
      "Valacyclovir",
      "Albendazole",
      "Mebendazole",
      "Ivermectin",
      "Chloroquine",
      "Hydroxychloroquine",
      "Artemether",
      "Lumefantrine",
      "Furosemide",
      "Amiodarone",
      "Sotalol",
      "Flecainide",
      "Propafenone",
      "Digoxin",
      "Verapamil",
      "Metoprolol",
      "Carvedilol",
      "Esmolol",
      "Diltiazem",
      "Acetaminophen",
      "Naproxen",
      "Mefenamic Acid",
      "Aspirin Low Dose",
      "Paracetamol 500mg",
      "Paracetamol 650mg",
      "Paracetamol Syrup",
      "Paracetamol IV",
      "Paracetamol + Caffeine",
      "Paracetamol + Codeine",
      "Paracetamol Chewable",
      "Paracetamol Effervescent",
      "Paracetamol Suppository",
      "Pioglitazone",
      "Dapagliflozin",
      "Liraglutide",
      "Telmisartan",
      "Bisoprolol",
      "Nifedipine",
      "Rosuvastatin",
      "Isosorbide Mononitrate",
      "Warfarin",
      "Apixaban",
      "Ipratropium",
      "Tiotropium",
      "Fluticasone",
      "Levofloxacin",
      "Ceftriaxone",
      "Oseltamivir",
      "Amphotericin B",
      "Tamoxifen",
      "Cyclophosphamide",
      "Azathioprine",
      "Levodopa",
      "Carbamazepine",
      "Lisinopril",
      "Spironolactone",
      "Allopurinol",
      "Prednisone",
      "Rivaroxaban",
      "Montelukast Sodium",
      "Terbinafine",
      "Mupirocin",
      "Clotrimazole",
    ];

    final uniqueMedicinesShop1 = [
      "Aspirin Plus",
      "Cough Syrup",
      "Vitamin D3",
      "Antacid Gel",
      "Zinc Tablets",
      "Eye Drops",
      "Throat Lozenges",
      "Antiseptic Cream",
      "Burn Ointment",
      "Nasal Spray",
      "Calcium Tablets",
      "Iron Supplement",
      "Mouthwash",
      "Skin Moisturizer",
      "Lip Balm",
      "Hand Sanitizer",
      "Bandages",
      "Gauze Pads",
      "Medical Tape",
      "Thermometer",
      "Glucose Monitor",
      "BP Monitor",
      "Pulse Oximeter",
      "Nebulizer",
      "Inhaler Spacer",
      "Sanitary Pads",
      "Diapers",
      "Baby Wipes",
      "Diaper Rash Cream",
      "Baby Powder",
      "Cotton Swabs",
      "Cotton Balls",
      "Alcohol Swabs",
      "First Aid Kit",
      "Hot Water Bag",
      "Cold Pack",
      "Heating Pad",
      "Orthopedic Brace",
      "Knee Support",
      "Wrist Support",
      "Paracetamol Chewable",
      "Adenosine",
      "Fever Cooling Patch",
      "Metoprolol",
      "Insulin Pen",
      "Nebulizer Solution",
      "Multivitamin Drops",
      "Oral Rehydration Solution",
      "Antihistamine Syrup",
      "Ear Wax Remover",
      "Foot Powder",
    ];

    final uniqueMedicinesShop2 = [
      "Vitamin C",
      "Multivitamin",
      "Probiotic",
      "Digestive Enzyme",
      "Laxative Syrup",
      "Anti-Diarrheal",
      "Motion Sickness Pills",
      "Allergy Eye Drops",
      "Ear Drops",
      "Wound Dressing",
      "Antifungal Powder",
      "Anti-Itch Cream",
      "Sunscreen",
      "Aloe Vera Gel",
      "Foot Cream",
      "Dental Floss",
      "Toothache Gel",
      "Gum Paint",
      "Teething Gel",
      "Oral Rehydration Salts",
      "Electrolyte Powder",
      "Energy Drink Mix",
      "Protein Powder",
      "Fish Oil",
      "Omega-3 Capsules",
      "Herbal Tea",
      "Cough Drops",
      "Vapor Rub",
      "Chest Rub",
      "Menthol Inhaler",
      "Face Mask",
      "Gloves",
      "Disinfectant Spray",
      "Surface Cleaner",
      "Hand Wash",
      "Shampoo",
      "Conditioner",
      "Body Wash",
      "Soap Bar",
      "Deodorant",
      "Paracetamol Effervescent",
      "Lidocaine",
      "Fever Reducer Gel",
      "Carvedilol",
      "Glucose Tablets",
      "Inhaler Refill",
      "Vitamin B12",
      "Magnesium Supplement",
      "Antacid Tablets",
      "Sinus Rinse",
      "Muscle Rub",
    ];

    final uniqueMedicinesShop3 = [
      "Collagen Supplement",
      "Biotin",
      "Hair Growth Oil",
      "Scalp Tonic",
      "Anti-Dandruff Shampoo",
      "Acne Face Wash",
      "Face Scrub",
      "Moisturizing Mask",
      "Lip Scrub",
      "Body Scrub",
      "Massage Oil",
      "Essential Oil",
      "Aromatherapy Diffuser",
      "Sleep Aid",
      "Stress Relief Pills",
      "Herbal Pain Balm",
      "Joint Pain Gel",
      "Muscle Relaxant",
      "Back Support",
      "Ankle Support",
      "Compression Socks",
      "Walking Stick",
      "Crutches",
      "Wheelchair Cushion",
      "Hearing Aid Batteries",
      "Eye Mask",
      "Ear Plugs",
      "Neck Pillow",
      "Travel Sickness Bands",
      "Anti-Slip Mat",
      "Shaving Cream",
      "Razor Blades",
      "Aftershave",
      "Hair Removal Cream",
      "Wax Strips",
      "Nail Clippers",
      "Foot File",
      "Pumice Stone",
      "Cuticle Cream",
      "Nail Polish Remover",
      "Paracetamol Suppository",
      "Diltiazem",
      "Fever Relief Spray",
      "Esmolol",
      "Blood Sugar Test Strips",
      "Asthma Spacer",
      "Hair Serum",
      "Exfoliating Scrub",
      "Lip Balm SPF",
      "Eye Cream",
      "Arthritis Cream",
    ];

    try {
      // Preload Common Medicines
      for (var medicine in commonMedicines) {
        final stock = 20 + _random.nextInt(61); // Stock between 20 and 80
        await FirebaseFirestore.instance
            .collection('shops')
            .doc(user.uid)
            .collection('inventory')
            .doc(medicine.toLowerCase())
            .set({
          'name': medicine,
          'stock': stock,
        });
      }

      // Preload Unique Medicines Based on Shop
      List<String> uniqueMedicines;
      if (user.uid == "SB96ROas40evodHNtuNxAKYVOb62") {
        uniqueMedicines = uniqueMedicinesShop1;
      } else if (user.uid == "PhfpwhPdAYbpHQudE1s48Zdtmj92") {
        uniqueMedicines = uniqueMedicinesShop2;
      } else if (user.uid == "F03Jof1ci9VtOH3fySV40AiVvCm2") {
        uniqueMedicines = uniqueMedicinesShop3;
      } else {
        uniqueMedicines = [];
      }

      for (var medicine in uniqueMedicines) {
        final stock = 10 + _random.nextInt(41); // Stock between 10 and 50
        await FirebaseFirestore.instance
            .collection('shops')
            .doc(user.uid)
            .collection('inventory')
            .doc(medicine.toLowerCase())
            .set({
          'name': medicine,
          'stock': stock,
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicines preloaded successfully!')),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to preload medicines: $e';
        _errorOpacity = 1.0;
      });
    }
  }

  // Function to open Google Maps with shop coordinates
  Future<void> _openMapForShop(String uid) async {
    double latitude, longitude;
    switch (uid) {
      case "SB96ROas40evodHNtuNxAKYVOb62": // Shop1
        latitude = 8.959021;
        longitude = 77.312935;
        break;
      case "PhfpwhPdAYbpHQudE1s48Zdtmj92": // Shop2
        latitude = 9.538611;
        longitude = 77.700833;
        break;
      case "F03Jof1ci9VtOH3fySV40AiVvCm2": // Shop3
        latitude = 9.5121;
        longitude = 77.6341;
        break;
      default:
        return; // No coordinates for unknown UID
    }

    final url =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        print('Could not launch $url');
        // Fallback to geo URI
        final geoUri = 'geo:$latitude,$longitude';
        if (await canLaunchUrl(Uri.parse(geoUri))) {
          await launchUrl(Uri.parse(geoUri));
        } else {
          print('Could not launch $geoUri');
        }
      }
    } catch (e) {
      print('Error launching URL: $e');
    }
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
                // Header with Logo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 20.0, horizontal: 24.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      // Logo
                      Image.asset(
                        'assets/images/logo.png',
                        height: 80,
                        width: 80,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.error,
                              size: 80, color: Colors.red);
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Manage Inventory',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.shopName ?? 'Medical Shop',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Temporary Preload Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: ElevatedButton(
                    onPressed: _preloadMedicines,
                    child: Text(
                      'Preload Medicines (Temporary)',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Medicine List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('shops')
                        .doc(user.uid)
                        .collection('inventory')
                        .orderBy('name')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text('Error loading inventory'));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final medicines = snapshot.data!.docs;

                      return Column(
                        children: [
                          // Medicine List
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: medicines.length,
                            itemBuilder: (context, index) {
                              final medicine = medicines[index];
                              final name = medicine['name'] as String;
                              final stock = medicine['stock'] as int;

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: InkWell(
                                  onTap: () => _openMapForShop(user.uid),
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
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .color,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              stock.toString(),
                                              style: GoogleFonts.poppins(
                                                fontSize: 16,
                                                color: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge!
                                                    .color,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: const Icon(Icons.remove),
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                              onPressed: () => _updateStock(
                                                  medicine.id, stock, false),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.add),
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                              onPressed: () => _updateStock(
                                                  medicine.id, stock, true),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          // Add New Medicine Section
                          Text(
                            'Add New Medicine',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _newMedicineController,
                            decoration: InputDecoration(
                              labelText: 'Medicine Name',
                              labelStyle: GoogleFonts.poppins(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                              ),
                            ),
                            style: GoogleFonts.poppins(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _initialStockController,
                            decoration: InputDecoration(
                              labelText: 'Initial Stock',
                              labelStyle: GoogleFonts.poppins(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.poppins(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          AnimatedOpacity(
                            opacity: _errorOpacity,
                            duration: const Duration(milliseconds: 300),
                            child: _errorMessage != null
                                ? Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 16.0),
                                    child: Text(
                                      _errorMessage!,
                                      style: GoogleFonts.poppins(
                                        color:
                                            Theme.of(context).colorScheme.error,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          ElevatedButton(
                            onPressed: _addNewMedicine,
                            child: Text(
                              'Add Medicine',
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
                        ],
                      );
                    },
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
                    // Logout Button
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
                    // Back Button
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
