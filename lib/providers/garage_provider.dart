import 'package:image_picker/image_picker.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/car.dart';
import '../models/service_record.dart';
import '../repositories/cars_repository.dart';
import '../repositories/service_records_repository.dart';
import '../repositories/storage_repository.dart';

enum CostPeriod { thisMonth, thisYear, allTime }

class GarageProvider extends ChangeNotifier {
  final CarsRepository _carsRepository;
  final ServiceRecordsRepository _recordsRepository;
  final StorageRepository _storageRepository;

  GarageProvider({
    required CarsRepository carsRepository,
    required ServiceRecordsRepository recordsRepository,
    required StorageRepository storageRepository,
  })  : _carsRepository = carsRepository,
        _storageRepository = storageRepository,
        _recordsRepository = recordsRepository {
    _initStreams();
  }

  List<Car> _cars = [];
  List<ServiceRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<List<Car>>? _carsSubscription;
  StreamSubscription<List<ServiceRecord>>? _recordsSubscription;

  void _initStreams() {
    _isLoading = true;
    notifyListeners();

    _carsSubscription = _carsRepository.watchCars().listen(
      (carsList) {
        _cars = carsList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Помилка завантаження автомобілів: $error';
        notifyListeners();
      },
    );

    _recordsSubscription = _recordsRepository.watchRecords().listen(
      (recordsList) {
        _records = recordsList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Помилка завантаження сервісних записів: $error';
        notifyListeners();
      },
    );
  }

  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _carsRepository.getCars(),
        _recordsRepository.getRecords(),
      ]);
      _cars = results[0] as List<Car>;
      _records = results[1] as List<ServiceRecord>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _carsSubscription?.cancel();
    _recordsSubscription?.cancel();
    super.dispose();
  }

  String _selectedCategory = 'All';
  String _selectedCarId = 'All';
  String _searchQuery = '';

  List<Car> get cars => List.unmodifiable(_cars);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get selectedCarId => _selectedCarId;

  String? _currentUid;

  void onAuthChanged(String? uid) {
    if (_currentUid == uid) return; // Нічого не змінилось
    _currentUid = uid;

    _carsSubscription?.cancel();
    _recordsSubscription?.cancel();

    if (uid == null) {
      // Користувач вийшов — очищаємо списки в пам'яті
      _cars = [];
      _records = [];
      _isLoading = false;
      notifyListeners();
    } else {
      // Користувач увійшов — підписуємося на його колекції у Firestore
      _initStreams();
    }
  }

  // Допоміжний метод для отримання назви авто за carId (для відображення в картці)
  String getCarNameById(String carId) {
    final index = _cars.indexWhere((c) => c.id == carId);
    return index != -1 ? _cars[index].name : 'Unknown Vehicle';
  }

  // Допоміжний парсер для рядків типу "Sept 10, 2023" або "Oct 24, 2026"
  DateTime? _parseRecordDate(String dateStr) {
    try {
      const monthMap = {
        'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
        'Jul': 7, 'Aug': 8, 'Sept': 9, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
      };
      // Розбиваємо рядок "Sept 10, 2023" -> ["Sept", "10,", "2023"]
      final parts = dateStr.trim().split(RegExp(r'\s+'));
      if (parts.length == 3) {
        final month = monthMap[parts[0]];
        final day = int.tryParse(parts[1].replaceAll(',', ''));
        final year = int.tryParse(parts[2]);
        if (month != null && day != null && year != null) {
          return DateTime(year, month, day);
        }
      }
      // Запасний варіант, якщо дата в ISO форматі (напр. "2026-12-01")
      return DateTime.tryParse(dateStr);
    } catch (_) {
      return null;
    }
  }

  // Відфільтрований список сервісних записів
  List<ServiceRecord> get filteredRecords {
    return _records.where((record) {
      final matchesCategory =
          _selectedCategory == 'All' || record.category == _selectedCategory;
      final matchesCar =
          _selectedCarId == 'All' || record.carId == _selectedCarId;
      final matchesSearch = record.title
          .toLowerCase()
          .contains(_searchQuery.trim().toLowerCase());
      return matchesCategory && matchesCar && matchesSearch;
    }).toList();
  }

  double getTotalCostByLabel({
    String? carId,
    required String periodLabel,
  }) {
    final CostPeriod period = switch (periodLabel) {
      'This Month' => CostPeriod.thisMonth,
      'This Year' => CostPeriod.thisYear,
      _ => CostPeriod.allTime, // 'All Time' або будь-яке інше значення
    };

    return getTotalCost(carId: carId, period: period);
  }

  // Фільтрування та пошук
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setCarFilter(String carId) {
    _selectedCarId = carId;
    notifyListeners();
  }

  List<ServiceRecord> getRecordsForCar(String carId) {
    return _records.where((record) => record.carId == carId).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  double getTotalCost({
    String? carId,
    CostPeriod period = CostPeriod.allTime,
  }) {
    final now = DateTime.now();

    return _records.where((record) {
      // 1. Фільтр за автомобілем
      if (carId != null && record.carId != carId) {
        return false;
      }

      // 2. Якщо період All Time — беремо всі підходящі записи
      if (period == CostPeriod.allTime) {
        return true;
      }

      // 3. Перевірка дати для This Month та This Year
      final parsedDate = _parseRecordDate(record.date);
      if (parsedDate == null) return false;

      if (period == CostPeriod.thisYear) {
        return parsedDate.year == now.year;
      }

      if (period == CostPeriod.thisMonth) {
        return parsedDate.year == now.year && parsedDate.month == now.month;
      }

      return true;
    }).fold(0.0, (sum, record) => sum + record.cost);
  }

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  // Керування автомобілями
  Future<bool> addCar({
    required Car car,
    XFile? imageFile,
  }) async {
    return _executeMutation(() async {
      String imageUrl = car.imageAsset;

      if (imageFile != null) {
        final nameParts = imageFile.name.split('.');
        final ext = nameParts.length > 1 ? nameParts.last : 'jpg';
        final path = 'cars/${DateTime.now().millisecondsSinceEpoch}.$ext';

        imageUrl = await _storageRepository.uploadFile(
          file: imageFile,
          path: path,
        );
      }

      final carToSave = Car(
        id: car.id,
        name: car.name,
        subtitle: car.subtitle,
        plateNumber: car.plateNumber,
        mileage: car.mileage,
        status: car.status,
        serviceMessage: car.serviceMessage,
        isServiceUrgent: car.isServiceUrgent,
        imageAsset: imageUrl, // зберігаємо публічний URL з Supabase у це ж поле
      );

      await _carsRepository.addCar(carToSave);
    });
  }

  Future<bool> updateCar({
    required Car car,
    XFile? newImageFile,
  }) async {
    return _executeMutation(() async {
      String imageUrl = car.imageAsset;

      if (newImageFile != null) {
        final nameParts = newImageFile.name.split('.');
        final ext = nameParts.length > 1 ? nameParts.last : 'jpg';
        final path = 'cars/${DateTime.now().millisecondsSinceEpoch}.$ext';

        imageUrl = await _storageRepository.uploadFile(
          file: newImageFile,
          path: path,
        );
      }

      final updatedCar = Car(
        id: car.id,
        name: car.name,
        subtitle: car.subtitle,
        plateNumber: car.plateNumber,
        mileage: car.mileage,
        status: car.status,
        serviceMessage: car.serviceMessage,
        isServiceUrgent: car.isServiceUrgent,
        imageAsset: imageUrl,
      );

      await _carsRepository.updateCar(updatedCar);
    });
  }

  Future<bool> deleteCar(String carId) async {
    return _executeMutation(() async {
      await _recordsRepository.deleteRecordsByCarId(carId);
      await _carsRepository.deleteCar(carId);
    });
  }

  // Керування сервісними записами
  Future<bool> addRecord({
    required ServiceRecord record,
    XFile? receiptFile,
  }) async {
    return _executeMutation(() async {
      String? receiptUrl = record.receiptUrl;

      if (receiptFile != null) {
        final ext = receiptFile.path.split('.').last;
        final fileName = 'receipts/${DateTime.now().millisecondsSinceEpoch}.$ext';
        receiptUrl = await _storageRepository.uploadFile(
          file: receiptFile,
          path: fileName,
        );
      }

      final recordToSave = ServiceRecord(
        id: record.id,
        carId: record.carId,
        title: record.title,
        date: record.date,
        mileage: record.mileage,
        category: record.category,
        status: record.status,
        parts: record.parts,
        shop: record.shop,
        cost: record.cost,
        icon: record.icon,
        receiptUrl: receiptUrl,
      );

      await _recordsRepository.addRecord(recordToSave);
    });
  }

  Future<bool> updateRecord({
    required ServiceRecord record,
    XFile? newReceiptFile,
    bool removeExisting = false,
  }) async {
    return _executeMutation(() async {
      String? receiptUrl = removeExisting ? null : record.receiptUrl;

      if (newReceiptFile != null) {
        final nameParts = newReceiptFile.name.split('.');
        final ext = nameParts.length > 1 ? nameParts.last : 'jpg';
        final fileName = 'receipts/${DateTime.now().millisecondsSinceEpoch}.$ext';

        receiptUrl = await _storageRepository.uploadFile(
          file: newReceiptFile,
          path: fileName,
        );
      }

      final updatedRecord = ServiceRecord(
        id: record.id,
        carId: record.carId,
        title: record.title,
        date: record.date,
        mileage: record.mileage,
        category: record.category,
        status: record.status,
        parts: record.parts,
        shop: record.shop,
        cost: record.cost,
        icon: record.icon,
        receiptUrl: receiptUrl,
      );

      await _recordsRepository.updateRecord(updatedRecord);
    });
  }

  Future<bool> deleteRecord(String recordId) async {
    return _executeMutation(() => _recordsRepository.deleteRecord(recordId));
  }

  // Спільна обгортка для обробки стану збереження та помилок
  Future<bool> _executeMutation(Future<void> Function() action) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}