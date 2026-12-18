import 'package:flutter/material.dart';
import 'package:garagepro/screens/home/add_record_screen.dart';
import 'package:garagepro/screens/home/edit_record_screen.dart';
import 'package:garagepro/screens/home/service_screen.dart';
import '../../core/widgets/custom_button.dart';
import '../main_screen.dart';
import 'garage_screen.dart';
import '../../core/widgets/compact_service_record_tile.dart';
import 'package:provider/provider.dart';
import '../../providers/garage_provider.dart';
import 'package:garagepro/models/car.dart';

class HomeScreen extends StatefulWidget {
  final String? carId;
  
  const HomeScreen({
    super.key,
    this.carId,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _periods = [
    'This Month',
    'This Year',
    'All Time',
  ];

  String _selectedPeriod = 'All Time';
  String? _selectedCarId;

  @override
  void initState() {
    super.initState();
    _selectedCarId = widget.carId;
  }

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

      backgroundColor: const Color.fromARGB(255, 247, 249, 252),

      body: Consumer<GarageProvider>(
        builder: (context, garage, child) {
          if (garage.isLoading){
            return const Center(child: CircularProgressIndicator());
          }
        
        final cars = garage.cars;
        final car;
        if (getCarById(_selectedCarId, cars) != null){
          car = getCarById(_selectedCarId, cars);
        }
        else {
          car = cars[0];
        }
        final carRecords = garage.getRecordsForCar(car.id);

        final totalCost = context.watch<GarageProvider>().getTotalCostByLabel(
          carId: car.id,
          periodLabel: _selectedPeriod,
        );
        
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      child:
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'ACTIVE VEHICLE',
                                style: TextStyle(
                                  color: Color(0xFF43474C),
                                  fontSize: 11,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

                                decoration: BoxDecoration(
                                  color: Color(0xFFAFD2FD),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_outlined,
                                      color: Color(0xFF375A7F), 
                                      size: 16,
                                    ),
                                    
                                    const SizedBox(width: 4),
                                    
                                    Text(
                                      car.plateNumber,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.normal,
                                        color: Color(0xFF375A7F),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          
                          Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              car.name,
                              style: TextStyle(
                                color: Color(0xFF03192A),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                // 1. Фонове зображення автомобіля
                                buildCarImage(
                                  car.imageAsset,
                                  width: 326,
                                  height: 176,
                                ),
                                /*Image.asset(
                                  car.imageAsset,
                                  width: 326,
                                  height: 176,
                                  fit: BoxFit.cover,
                                ),*/

                                // 2. Легке затемнення знизу, щоб білий текст пробігу чітко читався на будь-якому фото
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.45),
                                        ],
                                        stops: const [0.55, 1.0],
                                      ),
                                    ),
                                  ),
                                ),

                                // 3. Нижній рядок із бейджем "Mileage" зліва та значенням пробігу справа
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 12,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      // Темний бейдж "Mileage"
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1A2E40).withValues(alpha: 0.9),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'Mileage',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),

                                      // Значення пробігу праворуч
                                      Text(
                                        '${car.formattedMileage}', // або ваш форматований геттер пробігу
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'Log Service',
                                  icon: Icons.verified_outlined,
                                  bgColor: Color(0xFF03192A),
                                  textColor: Color(0xFFFFFFFF),
                                  isIconOnEnd: false,
                                  onPressed: () {
                                    MainScreen.of(context)?.navigateToServiceWithScreen(
                                      AddRecordScreen(showBackButton: true),
                                    );

                                  },
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: CustomButton(
                                  text: 'To Garage',
                                  icon: Icons.arrow_back,
                                  bgColor: Color(0xFFE6E8EB),
                                  textColor: Color(0xFF03192A),
                                  isIconOnEnd: false,
                                  onPressed: () {
                                    
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(builder: (_) => const GarageScreen()),
                                    );
                                    
                                  },
                                ),
                              ),
                            ],
                          ),

                        ], 
                      ), 
                    ),

                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            height: 144, 
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F4F7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD6E4F0),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.payments_outlined,
                                        color: Color(0xFF1D3557),
                                        size: 22,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [

                                        DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: _selectedPeriod,
                                            isDense: true,
                                            icon: const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 18,
                                              color: Color(0xFF64748B),
                                            ),
                                            dropdownColor: Colors.white,
                                            borderRadius: BorderRadius.circular(14),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF333333),
                                            ),
                                            items: _periods.map((String period) {
                                              return DropdownMenuItem<String>(
                                                value: period,
                                                child: Text(period),
                                              );
                                            }).toList(),
                                            onChanged: (String? newValue) {
                                              if (newValue != null) {
                                                setState(() {
                                                  _selectedPeriod = newValue;
                                                });
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                const Text(
                                  'Total Expenses',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF555555),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // Головне значення
                                Text(
                                  '\$${totalCost.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F1E2E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Container(
                            //height: 144, 
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F4F7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: car.isServiceUrgent
                                            ? const Color(0xFFF9EAE1)
                                            : const Color(0xFFE3F2FD),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        car.isServiceUrgent
                                            ? Icons.car_repair_rounded
                                            : Icons.check_circle_outline_rounded,
                                        color: car.isServiceUrgent
                                            ? const Color(0xFF6B4210)
                                            : const Color(0xFF1E4E79),
                                        size: 22,
                                      ),
                                    ),
                                    Text(
                                      car.isServiceUrgent ? 'Due Soon' : 'Up to Date',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: car.isServiceUrgent
                                            ? const Color(0xFFC77728)
                                            : const Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                const Text(
                                  'Service Status',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF555555),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                
                                Text(
                                  car.serviceMessage,
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F1E2E),
                                  ),
                                ),
                              ]
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        const Text(
                          'Recent Service Records',
                          style: TextStyle(
                            color: Color(0xFF03192A),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        
                        TextButton(
                          onPressed: () {
                            context.read<GarageProvider>().setCarFilter(car.id);
                            MainScreen.of(context)?.navigateToServiceWithScreen(
                              ServiceScreen(showBackButton: false,),
                            );
                          },
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3E6186),
                            ),
                          ),
                        ),

                      ],
                    ),
                    
                    const SizedBox(height: 16),
                  ]
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: carRecords.isEmpty
                  ? SliverToBoxAdapter(
                      child: Container(
                        //padding: const EdgeInsets.symmetric(vertical: 24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'No service records for this vehicle yet',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SliverList.separated(
                      itemCount: carRecords.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final record = carRecords[index];

                        return CompactServiceRecordTile(
                          record: record,
                          onTap: () {
                            MainScreen.of(context)?.navigateToServiceWithScreen(
                              EditRecordScreen(record: record),
                            );
                          },
                        );
                      },
                    ),
            ),
          ]);
        }
      )
    );
  }

  Car? getCarById(String? id, List<Car> cars) {
    final index = cars.indexWhere((car) => car.id == id);
    return index != -1 ? cars[index] : null;
  }

  Widget buildCarImage(String imagePath, {double? height, double? width}) {
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        height: height,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/car1.png',
          height: height,
          width: width,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      imagePath,
      height: height,
      width: width,
      fit: BoxFit.cover,
    );
  }
}