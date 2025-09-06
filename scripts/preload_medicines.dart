import 'dart:io'; // For stdin to keep terminal open
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Firebase options for web (same as in main.dart)
const firebaseWebOptions = FirebaseOptions(
  apiKey: "AIzaSyDeCOwSw2JJqWHsjf6bJLzM6THN5EJqTUU",
  authDomain: "instamed-f253a.firebaseapp.com",
  projectId: "instamed-f253a",
  storageBucket: "instamed-f253a.firebasestorage.app",
  messagingSenderId: "305621335227",
  appId: "1:305621335227:web:46a541e4f1e9887f637d9e",
  measurementId: "G-SY04F9E711",
);

Future<void> main() async {
  print('Starting preloading script...');

  // Initialize Firebase
  try {
    await Firebase.initializeApp(options: firebaseWebOptions);
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization failed: $e');
    print('Please check your firebaseWebOptions and network connection.');
    await _keepTerminalOpen();
    return;
  }

  // List of the 100 medicines
  final medicines = [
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
    "Spironolactone",
    "Digoxin",
    "Warfarin",
    "Heparin",
    "Enoxaparin",
    "Rosuvastatin",
    "Ezetimibe",
    "Bisoprolol",
    "Carvedilol",
    "Ramipril",
    "Telmisartan",
    "Olmesartan",
    "Nifedipine",
    "Verapamil",
    "Diltiazem",
    "Loperamide",
    "Ondansetron",
    "Metoclopramide",
    "Lactulose",
    "Bisacodyl",
    "Dicyclomine",
    "Hyoscine",
    "Promethazine",
    "Chlorpheniramine",
    "Betamethasone",
    "Clotrimazole",
    "Miconazole",
    "Terbinafine",
    "Permethrin",
    "Benzoyl Peroxide",
    "Salicylic Acid",
    "Adapalene",
    "Isotretinoin",
    "Tretinoin",
    "Fexofenadine",
    "Desloratadine",
    "Levocetirizine",
    "Theophylline",
    "Beclomethasone",
    "Fluticasone"
  ];

  // List of the 3 shop UIDs (updated with provided UIDs)
  final shopUids = [
    "SB96ROas40evodHNtuNxAKYVOb62",
    "PhfpwhPdAYbpHQudE1s48Zdtmj92",
    "F03Jof1ci9VtOH3fySV40AiVvCm2",
  ];

  // Preload medicines for each shop
  for (var shopUid in shopUids) {
    print('Preloading medicines for shop: $shopUid');
    for (var medicine in medicines) {
      try {
        await FirebaseFirestore.instance
            .collection('shops')
            .doc(shopUid)
            .collection('inventory')
            .doc(
                medicine.toLowerCase()) // Use lowercase medicine name as doc ID
            .set({
          'name': medicine,
          'stock': 50, // Initial stock of 50 for each medicine
        });
        print('Added $medicine to shop $shopUid with stock 50');
      } catch (e) {
        print('Error adding $medicine to shop $shopUid: $e');
      }
    }
    print('Finished preloading for shop: $shopUid');
  }

  print('Preloading complete for all shops!');
  await _keepTerminalOpen();
}

// Function to keep the terminal open to see output
Future<void> _keepTerminalOpen() async {
  print('Press Enter to exit...');
  await stdin.first;
}
