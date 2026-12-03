import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class DatabaseService {
  final CollectionReference<Map<String, dynamic>> items =
      FirebaseFirestore.instance.collection('products');

  Stream<List<ItemModel>> getItems() {
    return items.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ItemModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> addItem(String name, int stock) async {
    await items.add({
      'name': name,
      'stock': stock,
    });
  }

  Future<void> updateStock(String id, int stock) async {
    await items.doc(id).update({
      'stock': stock,
    });
  }

  Future<void> updateItem(String id, String name, int stock) async {
    await items.doc(id).update({
      'name': name,
      'stock': stock,
    });
  }

  Future<void> deleteItem(String id) async {
    await items.doc(id).delete();
  }
}