import 'package:flutter/material.dart';
import '../main_screen.dart';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';
import '../../core/widgets/service_record_card.dart';
import 'edit_record_screen.dart';
import 'add_record_screen.dart';

import 'package:provider/provider.dart';
import '../../providers/garage_provider.dart';

class ServiceScreen extends StatefulWidget {
  final bool showBackButton;
  final Function(String selectedCategory)? onCategorySelected;

  const ServiceScreen({
    super.key,
    this.showBackButton = false,
    this.onCategorySelected,
  });

    @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen>{
  bool _showFilters = true;

  final List<String> _categories = [
    'All',
    'Maintenance',
    'Engine',
    'Suspension',
    'Brakes'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,

				backgroundColor: Colors.transparent,
				
        title: Row(

          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

                Image.asset(
                  'assets/images/Logo.png',
                  width: 32,
                  height: 32
                ),
                
                const SizedBox(width: 8),

                const Text('GaragePro',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                  )
                ),

              ],
            ),

            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap:() => {
                  MainScreen.of(context)?.setIndex(3),
                },

                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF03192A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              ),
            ),

          ],
        ),

				flexibleSpace: Container(
					decoration: BoxDecoration(
						color: Colors.white,
						boxShadow: [
							BoxShadow(
								color: Color.fromARGB(4, 0, 0, 0),
								offset: const Offset(0, 1),
								blurRadius: 8,
							),
						]
					)
				),
      ),
      
      body: Consumer<GarageProvider>(
      builder: (context, garage, child) {
      if (garage.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      final records = garage.filteredRecords;
      
      return CustomScrollView(
        slivers: [
          // 1. Верхня частина екрана (шапка, пошук, фільтри)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Шапка екрана
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                      if (widget.showBackButton) ...[
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              MainScreen.of(context)?.setIndex(0);
                            },
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: Color(0xFFECEEF1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Color(0xFF0F2439),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Service History',
                            style: TextStyle(
                              color: Color(0xFF03192A),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Track all repairs and routine maintenance',
                            style: TextStyle(
                              color: Color(0xFF43474C),
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          MainScreen.of(context)?.navigateToServiceWithScreen(
                            AddRecordScreen(showBackButton: true, initialCarId: '1',),
                          );
                        },
                        icon: const Icon(
                          Icons.add,
                          size: 15,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Log Service',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF03192A),
                          elevation: 4,
                          shadowColor: Color.fromARGB(10, 0, 0, 0),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          shape: const StadiumBorder(),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Рядок пошуку
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFECEEF1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        context.read<GarageProvider>().setSearchQuery(value);
                      },
                      style: const TextStyle(
                        color: Color(0xFF0F2439),
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFECEEF1),
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF74777D),
                          size: 22,
                        ),
                        hintText: 'Type a service record title...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF74777D),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.tune,
                            color: Color(0xFF74777D),
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _showFilters = !_showFilters;
                            });
                          },
                        ),
                      ),
                    ),
                  ),

                  // Горизонтальний список фільтрів категорій
                  if (_showFilters) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 34, // Фіксована висота для горизонтального ListView
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final bool isSelected = garage.selectedCategory == category;

                            return GestureDetector(
                              onTap: () {
                                garage.setCategory(category);
                                widget.onCategorySelected?.call(category);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF03192A)
                                      : const Color(0xFFE6E8EB),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Center(
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF43474C),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Фільтр за автомобілями (аналогічний до фільтра за категоріями)
                    SizedBox(
                      height: 34,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          // +1 для пункту 'All'
                          itemCount: garage.cars.length + 1,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final bool isAll = index == 0;
                            final String carId = isAll ? 'All' : garage.cars[index - 1].id;
                            final String label =
                                isAll ? 'All Vehicles' : garage.cars[index - 1].name;
                            final bool isSelected = garage.selectedCarId == carId;

                            return GestureDetector(
                              onTap: () => garage.setCarFilter(carId),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF03192A)
                                      : const Color(0xFFE6E8EB),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Center(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected ? Colors.white : const Color(0xFF43474C),
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.separated(
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final record = records[index];
                return ServiceRecordCard(
                  record: record,
                  carName: garage.getCarNameById(record.carId),
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditRecordScreen(record: record),
                      ),
                    );
                  },
                  onDelete: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Service Record'),
                        content: Text(
                          'Are you sure you want to delete "${record.title}"?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Color(0xFFBA1A1A)),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      context.read<GarageProvider>().deleteRecord(record.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${record.title} deleted')),
                      );
                    }
                  },
                  onDownloadReceipt: () async {
                    final urlString = record.receiptUrl;

                    if (urlString == null || urlString.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No receipt attached to this record'),
                        ),
                      );
                      return;
                    }

                    final uri = Uri.tryParse(urlString);
                    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not open receipt link'),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
          
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'All records verified and synced with GaragePro Cloud.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: Color(0xFF74777D),
                    )
                  )
                ],
              )
            ),
          ),
        ],
      );
      }
      ),
    );
  }
}