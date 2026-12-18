import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/car.dart';

abstract class CarsRepository {
  Stream<List<Car>> watchCars();
  Future<List<Car>> getCars();
  Future<void> addCar(Car car);
  Future<void> updateCar(Car car);
  Future<void> deleteCar(String id);
}

class FirestoreCarsRepository implements CarsRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FirestoreCarsRepository({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _carsCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Користувач не авторизований');
    }
    return _db.collection('users').doc(uid).collection('cars');
  }

  @override
  Stream<List<Car>> watchCars() {
    return _carsCollection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Car.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<List<Car>> getCars() async {
    final snapshot = await _carsCollection.get();
    return snapshot.docs
        .map((doc) => Car.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> addCar(Car car) async {
    await _carsCollection.add(car.toMap());
  }

  @override
  Future<void> updateCar(Car car) async {
    await _carsCollection.doc(car.id).update(car.toMap());
  }

  @override
  Future<void> deleteCar(String id) async {
    await _carsCollection.doc(id).delete();
  }
}