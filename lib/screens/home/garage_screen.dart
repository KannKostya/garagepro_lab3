import 'package:flutter/material.dart';
import 'edit_car_screen.dart';
import 'home_screen.dart';
import '../main_screen.dart';
import '../../core/widgets/car_card.dart';

import 'package:provider/provider.dart';
import '../../providers/garage_provider.dart';


class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {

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

          if (garage.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (garage.errorMessage != null) {
            return Center(child: Text(garage.errorMessage!));
          }

          return CustomScrollView(
          slivers: [

            //Верхня частина
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Garage',
                          style: TextStyle(
                            color: Color(0xFF03192A),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          '${cars.length} vehicles currently registered',
                          style: TextStyle(
                            color: Color(0xFF43474C),
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),

                    ElevatedButton.icon(
                      onPressed: () {
                        MainScreen.of(context)?.setIndex(2);
                      },
                      icon: const Icon(
                        Icons.add,
                        size: 17,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Add Car',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF03192A),
                        elevation: 4,
                        shadowColor: Color.fromARGB(10, 0, 0, 0),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: const StadiumBorder(),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              )
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: cars.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final car = cars[index];
                  return CarCard(
                    car: car,
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => HomeScreen(carId: car.id,)),
                      );
                    },
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditCarScreen(car: car),
                        ),
                      );
                    },
                    onDelete: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Car'),
                          content: Text('Remove ${car.name} (${car.plateNumber}) from your garage?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete', style: TextStyle(color: Color(0xFFBA1A1A))),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true && context.mounted) {
                        context.read<GarageProvider>().deleteCar(car.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Car successfully deleted!')),
                        );
                      }
                    },
                  );
                },
              ),
            ),

            //Нижня частина
            SliverPadding(
              padding: EdgeInsetsGeometry.fromLTRB(16, 24, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  
                  decoration: BoxDecoration(
                    color: Color(0xFFF2F4F7),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [

                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE2E7EC),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline,
                          color: Color(0xFF03192A),
                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 24),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const Text(
                            'Garage Tip',
                            style: TextStyle(
                              color: Color(0xFF03192A),
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                            ),
                          ),

                          const Text(
                            'Keep your mileage up to date to get precise oil',
                            style: TextStyle(
                              color: Color(0xFF43474C),
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),

                          const Text(
                            'change forecasts.',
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
                ),
              )
            ),
          ],
          );
        }
      ),
    );
  }
}