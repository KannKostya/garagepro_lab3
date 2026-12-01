import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/car.dart';
import '../../providers/garage_provider.dart';
import '../main_screen.dart';

class EditCarScreen extends StatefulWidget {
  final Car car;

  const EditCarScreen({
    super.key,
    required this.car,
  });

  @override
  State<EditCarScreen> createState() => _EditCarScreenState();
}

class _EditCarScreenState extends State<EditCarScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _bodyStyleController;
  late final TextEditingController _drivetrainController;
  late final TextEditingController _plateController;
  late final TextEditingController _mileageController;
  late final TextEditingController _serviceMessageController;

  late String _selectedStatus;
  late bool _isServiceUrgent;
  bool _isSubmitted = false;
  late String _selectedImage;

  final List<String> _availableImages = [
    'assets/images/activecar1.png',
    'assets/images/activecar2.png',
    'assets/images/activecar3.png',
  ];

  @override
  void initState() {
    super.initState();
    final car = widget.car;

    // Розділяємо subtitle ('Compact SUV • All-Wheel Drive') назад на два поля
    final subtitleParts = car.subtitle.split('•');
    final initialBodyStyle =
        subtitleParts.isNotEmpty ? subtitleParts[0].trim() : '';
    final initialDrivetrain =
        subtitleParts.length > 1 ? subtitleParts[1].trim() : '';

    _nameController = TextEditingController(text: car.name);
    _bodyStyleController = TextEditingController(text: initialBodyStyle);
    _drivetrainController = TextEditingController(text: initialDrivetrain);
    _plateController = TextEditingController(text: car.plateNumber);
    _mileageController = TextEditingController(text: car.mileage.toString());
    _serviceMessageController = TextEditingController(text: car.serviceMessage);

    _selectedStatus = car.status;
    _isServiceUrgent = car.isServiceUrgent;
    _selectedImage = _availableImages.contains(car.imageAsset)
        ? car.imageAsset
        : _availableImages.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bodyStyleController.dispose();
    _drivetrainController.dispose();
    _plateController.dispose();
    _mileageController.dispose();
    _serviceMessageController.dispose();
    super.dispose();
  }

  void _updateCar() {
    setState(() => _isSubmitted = true);
    if (!_formKey.currentState!.validate()) return;

    final cleanedMileage =
        _mileageController.text.replaceAll(RegExp(r'[\s,]'), '');

    final bodyStyle = _bodyStyleController.text.trim();
    final drivetrain = _drivetrainController.text.trim();
    final combinedSubtitle = [
      if (bodyStyle.isNotEmpty) bodyStyle,
      if (drivetrain.isNotEmpty) drivetrain,
    ].join(' • ');

    final updatedCar = Car(
      id: widget.car.id, // Зберігаємо оригінальний id автомобіля
      name: _nameController.text.trim(),
      subtitle: combinedSubtitle,
      plateNumber: _plateController.text.trim().toUpperCase(),
      mileage: int.parse(cleanedMileage),
      status: _selectedStatus,
      serviceMessage: _serviceMessageController.text.trim().isEmpty
          ? 'Inspected recently'
          : _serviceMessageController.text.trim(),
      isServiceUrgent: _isServiceUrgent,
      imageAsset: _selectedImage,
    );

    context.read<GarageProvider>().updateCar(updatedCar);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${updatedCar.name} updated successfully!'),
      ),
    );

    Navigator.pop(context);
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
                  height: 32,
                ),
                const SizedBox(width: 8),
                const Text(
                  'GaragePro',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  Navigator.pop(context);
                  MainScreen.of(context)?.setIndex(3);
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
                ),
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color.fromARGB(4, 0, 0, 0),
                offset: Offset(0, 1),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            children: [
              // Заголовок екрана з кнопкою повернення
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Edit Car',
                          style: TextStyle(
                            color: Color(0xFF03192A),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Update details for ${widget.car.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF43474C),
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Блок вибору зображення автомобіля
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(5, 0, 0, 0),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.asset(
                      _selectedImage,
                      height: 85,
                      width: 120,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Select Vehicle Preview',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF03192A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _availableImages.map((imgPath) {
                        final isSelected = _selectedImage == imgPath;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedImage = imgPath),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF03192A)
                                    : const Color(0xFFE0E3E6),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Image.asset(
                              imgPath,
                              width: 48,
                              height: 36,
                              fit: BoxFit.contain,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Картка 1: Vehicle Identity
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(5, 0, 0, 0),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          color: Color(0xFF3E6186),
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Vehicle Identity',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF03192A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel('Vehicle Name *'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _nameController,
                      label: 'e.g. Volkswagen Tiguan',
                      prefixIcon: Icons.precision_manufacturing_outlined,
                      bgColor: const Color(0xFFF2F4F7),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if(!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter vehicle make and model';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Body Style *'),
                              const SizedBox(height: 4),
                              CustomTextField(
                                controller: _bodyStyleController,
                                label: 'e.g. Compact SUV',
                                bgColor: const Color(0xFFF2F4F7),
                                onChanged: (text) {
                                  if (_isSubmitted) {
                                    setState(() => _isSubmitted = false);
                                  }
                                },
                                validator: (value) {
                                  if(!_isSubmitted) return null;
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Drivetrain *'),
                              const SizedBox(height: 4),
                              CustomTextField(
                                controller: _drivetrainController,
                                label: 'e.g. All-Wheel Drive',
                                bgColor: const Color(0xFFF2F4F7),
                                onChanged: (text) {
                                  if (_isSubmitted) {
                                    setState(() => _isSubmitted = false);
                                  }
                                },
                                validator: (value) {
                                  if(!_isSubmitted) return null;
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    _buildFieldLabel('Vehicle Status *'),
                    const SizedBox(height: 6),
                    Row(
                      children: ['Active', 'Idle'].map((status) {
                        final isSelected = _selectedStatus == status;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: status == 'Active' ? 8 : 0,
                            ),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedStatus = status),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF03192A)
                                      : const Color(0xFFF2F4F7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF43474C),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Картка 2: Specs & Service Status
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(5, 0, 0, 0),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          color: Color(0xFF3E6186),
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Specs & Service Status',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF03192A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel('License Plate *'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _plateController,
                      label: 'e.g. AB-1234-CE',
                      prefixIcon: Icons.grid_3x3,
                      bgColor: const Color(0xFFF2F4F7),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if(!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter license plate number';
                        }
                        if (value.trim().length < 4) {
                          return 'License plate is too short';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    _buildFieldLabel('Current Odometer (km) *'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _mileageController,
                      label: 'e.g. 145000',
                      prefixIcon: Icons.speed,
                      bgColor: const Color(0xFFF2F4F7),
                      keyboardType: TextInputType.number,
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if(!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter current mileage';
                        }
                        final parsed = int.tryParse(
                          value.replaceAll(RegExp(r'[\s,]'), ''),
                        );
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid positive number';
                        }
                        if (parsed > 999999999) {
                          return 'Enter an actual mileage';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    _buildFieldLabel('Service Status Note'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _serviceMessageController,
                      label: 'e.g. Service due in 500 km',
                      prefixIcon: Icons.build_circle_outlined,
                      bgColor: const Color(0xFFF2F4F7),
                    ),

                    const SizedBox(height: 8),

                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        title: const Text(
                          'Urgent Service Required',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF03192A),
                          ),
                        ),
                        subtitle: const Text(
                          'Highlight maintenance reminder in orange',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF43474C),
                          ),
                        ),
                        activeThumbColor: const Color(0xFFD38033),
                        value: _isServiceUrgent,
                        onChanged: (val) =>
                            setState(() => _isServiceUrgent = val),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              CustomButton(
                text: 'Save Changes',
                icon: Icons.check_circle_outline,
                isIconOnEnd: false,
                onPressed: _updateCar,
                bgColor: const Color(0xFF03192A),
                textColor: Colors.white,
              ),

              const SizedBox(height: 10),

              const Text(
                'Changes will immediately update your garage overview.',
                style: TextStyle(
                  color: Color(0xFF74777D),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: Color(0xFF43474C),
      ),
    );
  }
}