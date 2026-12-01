import 'package:flutter/material.dart';

class ServiceRecord {
  final String id;
  final String carId;
  final String title;
  final String date;
  final int mileage;
  final String category;
  final String status;
  final String parts;
  final String shop;
  final double cost;
  final IconData icon;

  const ServiceRecord({
    required this.id,
    required this.carId,
    required this.title,
    required this.date,
    required this.mileage,
    required this.category,
    this.status = 'Completed',
    required this.parts,
    required this.shop,
    required this.cost,
    required this.icon,
  });

  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Engine':
        return Icons.oil_barrel_outlined;
      case 'Suspension':
        return Icons.album_outlined;
      case 'Brakes':
        return Icons.disc_full_outlined;
      default:
        return Icons.build_outlined;
    }
  }

  String get formattedMileage {
    final str = mileage.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '${str.replaceAllMapped(reg, (m) => '${m[1]},')} km';
  }

  String get formattedCost => '\$${cost.toStringAsFixed(2)}';
}