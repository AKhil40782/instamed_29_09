import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_model.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../providers/user_provider.dart';

class ShopkeeperDashboard extends StatefulWidget {
  const ShopkeeperDashboard({super.key});

  @override
  _ShopkeeperDashboardState createState() => _ShopkeeperDashboardState();
}

class _ShopkeeperDashboardState extends State<ShopkeeperDashboard> {
  final _shopNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _medicinesController = TextEditingController();
  final _firestoreService = FirestoreService();
  final _locationService = LocationService();

  void _addShop() async {
    try {
      final position = await _locationService.getCurrentLocation();
      final shop = Shop(
        id: Provider.of<UserProvider>(context, listen: false).user!.uid,
        name: _shopNameController.text,
        location: _locationController.text,
        medicines: _medicinesController.text
            .split(',')
            .map((e) => e.trim())
            .toList(),
        latitude: position.latitude,
        longitude: position.longitude,
      );
      await _firestoreService.addShop(shop);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Shop added successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopkeeper Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CustomTextField(
              label: 'Shop Name',
              controller: _shopNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Location (e.g., 123 Main St)',
              controller: _locationController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Medicines (comma-separated)',
              controller: _medicinesController,
            ),
            const SizedBox(height: 16),
            CustomButton(text: 'Add Shop', onPressed: _addShop),
          ],
        ),
      ),
    );
  }
}

