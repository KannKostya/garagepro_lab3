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
  final String? receiptUrl;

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
    this.receiptUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'carId': carId,
      'title': title,
      'date': date,
      'mileage': mileage,
      'category': category,
      'status': status,
      'parts': parts,
      'shop': shop,
      'cost': cost,
      'receiptUrl': receiptUrl,
    };
  }

  factory ServiceRecord.fromMap(Map<String, dynamic> map, String documentId) {
    final category = map['category'] as String? ?? 'Maintenance';
    return ServiceRecord(
      id: documentId,
      carId: map['carId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      date: map['date'] as String? ?? '',
      mileage: (map['mileage'] as num?)?.toInt() ?? 0,
      category: category,
      status: map['status'] as String? ?? 'Completed',
      parts: map['parts'] as String? ?? '',
      shop: map['shop'] as String? ?? '',
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      icon: iconForCategory(category),
      receiptUrl: map['receiptUrl'] as String?,
    );
  }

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