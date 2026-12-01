import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/service_item.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _servicesCol =>
      _firestore.collection('services');

  String get _uid => _auth.currentUser?.uid ?? '';

  // CREATE
  Future<void> addServiceItem({
    required String title,
    required String description,
    required String iconCode,
  }) async {
    if (_uid.isEmpty) {
      throw StateError('No authenticated user found.');
    }
    await _servicesCol.add({
      'title': title.trim(),
      'description': description.trim(),
      'iconKey': iconCode,
      'userId': _uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // READ
  Stream<List<ServiceItem>> streamServicesForUser() {
    if (_uid.isEmpty) {
      return Stream.value(const <ServiceItem>[]);
    }
    return _servicesCol
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((doc) => ServiceItem.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // UPDATE
  Future<void> editServiceItem({
    required String docId,
    required String title,
    required String description,
    required String iconCode,
  }) async {
    await _servicesCol.doc(docId).update({
      'title': title.trim(),
      'description': description.trim(),
      'iconKey': iconCode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE
  Future<void> removeServiceItem(String docId) async {
    await _servicesCol.doc(docId).delete();
  }
}