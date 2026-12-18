import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/service_record.dart';

abstract class ServiceRecordsRepository {
  Stream<List<ServiceRecord>> watchRecords();
  Future<List<ServiceRecord>> getRecords();
  Future<void> addRecord(ServiceRecord record);
  Future<void> updateRecord(ServiceRecord record);
  Future<void> deleteRecord(String id);
  Future<void> deleteRecordsByCarId(String carId);
}

class FirestoreServiceRecordsRepository implements ServiceRecordsRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FirestoreServiceRecordsRepository({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _recordsCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Користувач не авторизований');
    }
    return _db.collection('users').doc(uid).collection('service_records');
  }

  @override
  Stream<List<ServiceRecord>> watchRecords() {
    return _recordsCollection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => ServiceRecord.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<List<ServiceRecord>> getRecords() async {
    final snapshot = await _recordsCollection.get();
    return snapshot.docs
        .map((doc) => ServiceRecord.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> addRecord(ServiceRecord record) async {
    await _recordsCollection.add(record.toMap());
  }

  @override
  Future<void> updateRecord(ServiceRecord record) async {
    await _recordsCollection.doc(record.id).update(record.toMap());
  }

  @override
  Future<void> deleteRecord(String id) async {
    await _recordsCollection.doc(id).delete();
  }

  @override
  Future<void> deleteRecordsByCarId(String carId) async {
    final querySnapshot =
        await _recordsCollection.where('carId', isEqualTo: carId).get();
    final batch = _db.batch();
    for (final doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}