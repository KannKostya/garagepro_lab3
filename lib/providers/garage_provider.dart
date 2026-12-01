import 'package:flutter/material.dart';
import 'package:garagepro/models/car.dart';
import 'package:garagepro/models/service_record.dart';

enum CostPeriod { thisMonth, thisYear, allTime }

class GarageProvider extends ChangeNotifier {
  // 3.3. Початкові списки даних
  List<Car> _cars = [
    const Car(
      id: '1',
      name: 'Volkswagen Tiguan',
      subtitle: 'Compact SUV • All-Wheel Drive',
      plateNumber: 'AB-1234-CE',
      mileage: 145000,
      status: 'Active',
      serviceMessage: 'Service due in 500 km',
      isServiceUrgent: true,
      imageAsset: 'assets/images/activecar1.png',
    ),
    const Car(
      id: '2',
      name: 'Honda Civic',
      subtitle: 'Sedan • 4-Cylinder',
      plateNumber: 'BA-9876-AB',
      mileage: 52100,
      status: 'Idle',
      serviceMessage: 'Inspected last month',
      isServiceUrgent: false,
      imageAsset: 'assets/images/activecar2.png',
    ),
    const Car(
      id: '3',
      name: 'BMW 3 Series',
      subtitle: 'Sports Sedan • TwinPower Turbo',
      plateNumber: 'BM-1234-MB',
      mileage: 108300,
      status: 'Active',
      serviceMessage: 'Inspected last month',
      isServiceUrgent: false,
      imageAsset: 'assets/images/activecar3.png',
    ),
  ];

  List<ServiceRecord> _records = [
    const ServiceRecord(
      id: '1',
      carId: '1',
      title: 'Brake Pad Replacement',
      date: 'Sept 10, 2023',
      mileage: 142500,
      category: 'Suspension',
      parts: 'Ceramic pads, rotors',
      shop: 'AutoShop Pro',
      cost: 280.00,
      icon: Icons.album_outlined,
    ),
    const ServiceRecord(
      id: '2',
      carId: '2',
      title: 'Tire Rotation & Balance',
      date: 'Aug 22, 2023',
      mileage: 139000,
      category: 'Maintenance',
      parts: 'Wheel weights',
      shop: 'City Tires',
      cost: 85.00,
      icon: Icons.replay,
    ),
    const ServiceRecord(
      id: '3',
      carId: '1',
      title: 'Synthetic Oil Change',
      date: 'Jun 15, 2023',
      mileage: 135000,
      category: 'Engine',
      parts: '5W-30 Oil, Filter',
      shop: 'QuickLube',
      cost: 65.00,
      icon: Icons.oil_barrel_outlined,
    ),
    const ServiceRecord(
      id: '4',
      carId: '3',
      title: 'Spark Plug Replavement',
      date: 'Apr 04, 2023',
      mileage: 128000,
      category: 'Engine',
      parts: 'Bosch Iridium (4)',
      shop: 'Apex Motors',
      cost: 120.00,
      icon: Icons.electric_bolt_sharp,
    ),
  ];
  bool _isLoading = false;

  String _selectedCategory = 'All';
  String _selectedCarId = 'All';
  String _searchQuery = '';

  List<Car> get cars => List.unmodifiable(_cars);
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get selectedCarId => _selectedCarId;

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

  Future<void> loadGarageData() async {
    // Якщо дані вже завантажені, повторно не перезатираємо зміни користувача
    if (_cars.isNotEmpty || _records.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    _cars = [
      const Car(
        id: '1',
        name: 'Volkswagen Tiguan',
        subtitle: 'Compact SUV • All-Wheel Drive',
        plateNumber: 'AB-1234-CE',
        mileage: 145000,
        status: 'Active',
        serviceMessage: 'Service due in 500 km',
        isServiceUrgent: true,
        imageAsset: 'assets/images/car1.png',
      ),
      const Car(
        id: '2',
        name: 'Honda Civic',
        subtitle: 'Sedan • 4-Cylinder',
        plateNumber: 'BA-9876-AB',
        mileage: 52100,
        status: 'Idle',
        serviceMessage: 'Inspected last month',
        isServiceUrgent: false,
        imageAsset: 'assets/images/car2.png',
      ),
      const Car(
        id: '3',
        name: 'BMW 3 Series',
        subtitle: 'Sports Sedan • TwinPower Turbo',
        plateNumber: 'BM-1234-MB',
        mileage: 108300,
        status: 'Active',
        serviceMessage: 'Inspected last month',
        isServiceUrgent: false,
        imageAsset: 'assets/images/car3.png',
      ),
    ];

    _records = [
      const ServiceRecord(
        id: '1',
        carId: '1',
        title: 'Brake Pad Replacement',
        date: 'Sept 10, 2023',
        mileage: 142500,
        category: 'Suspension',
        parts: 'Ceramic pads, rotors',
        shop: 'AutoShop Pro',
        cost: 280.00,
        icon: Icons.album_outlined,
      ),
      const ServiceRecord(
        id: '2',
        carId: '2',
        title: 'Tire Rotation & Balance',
        date: 'Aug 22, 2023',
        mileage: 139000,
        category: 'Maintenance',
        parts: 'Wheel weights',
        shop: 'City Tires',
        cost: 85.00,
        icon: Icons.replay,
      ),
      const ServiceRecord(
        id: '3',
        carId: '1',
        title: 'Synthetic Oil Change',
        date: 'Jun 15, 2023',
        mileage: 135000,
        category: 'Engine',
        parts: '5W-30 Oil, Filter',
        shop: 'QuickLube',
        cost: 65.00,
        icon: Icons.oil_barrel_outlined,
      ),
    ];

    _isLoading = false;
    notifyListeners();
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

  // 3.4. CUD авто
  void addCar(Car car) {
    _cars.add(car);
    notifyListeners();
  }

  void updateCar(Car updatedCar) {
    final index = _cars.indexWhere((c) => c.id == updatedCar.id);
    if (index != -1) {
      _cars[index] = updatedCar;
      notifyListeners();
    }
  }

  void deleteCar(String id) {
    _cars.removeWhere((c) => c.id == id);
    if (_selectedCarId == id) {
      _selectedCarId = 'All';
    }
    notifyListeners();
  }

  // 3.4. CUD записів сервісу
  void addRecord(ServiceRecord record) {
    _records.insert(0, record);
    notifyListeners();
  }

  void updateRecord(ServiceRecord updatedRecord) {
    final index = _records.indexWhere((r) => r.id == updatedRecord.id);
    if (index != -1) {
      _records[index] = updatedRecord;
      notifyListeners();
    }
  }

  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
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
}