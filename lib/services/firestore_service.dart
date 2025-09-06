import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shop_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addShop(Shop shop) async {
    await _firestore.collection('shops').doc(shop.id).set(shop.toMap());
  }

  Future<List<Shop>> getShopkeeperShops() async {
    QuerySnapshot snapshot = await _firestore.collection('shops').get();
    return snapshot.docs
        .map(
          (doc) => Shop(
            id: doc['id'],
            name: doc['name'],
            location: doc['location'],
            medicines: List<String>.from(doc['medicines']),
            latitude: doc['latitude'],
            longitude: doc['longitude'],
          ),
        )
        .toList();
  }
}
