import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../models/service_record.dart';
import '../../providers/garage_provider.dart';
import '../main_screen.dart';

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  _DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.dash = 5.0,
    this.gap = 3.0,
    this.radius = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double len =
            (distance + dash < metric.length) ? dash : metric.length - distance;
        dashedPath.addPath(
          metric.extractPath(distance, distance + len),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap ||
      oldDelegate.radius != radius;
}

class AddRecordScreen extends StatefulWidget {
  final bool showBackButton;
  final String? initialCarId;

  const AddRecordScreen({
    super.key,
    this.showBackButton = false,
    this.initialCarId,
  });

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _mileageController = TextEditingController();
  final _costController = TextEditingController();
  final _dateController = TextEditingController();
  final _shopController = TextEditingController();
  final _partsController = TextEditingController();

  String? _selectedCategory;
  String? _categoryError;

  String? _selectedCarId;
  String? _carError;

  bool _isSubmitted = false;
  String _selectedStatus = 'Completed';

  XFile? _selectedReceiptFile;
  Uint8List? _selectedReceiptBytes;

  Future<void> _pickReceiptImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    const int maxBytes = 10 * 1024 * 1024; // 10 МБ
    final int fileSize = await picked.length();

    if (fileSize > maxBytes) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('File is too large. Maximum allowed size is 10 MB.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final bytes = await picked.readAsBytes();
    if (!mounted) return;

    setState(() {
      _selectedReceiptFile = picked;
      _selectedReceiptBytes = bytes;
    });
  }

  void _removeReceiptImage() {
    setState(() {
      _selectedReceiptFile = null;
      _selectedReceiptBytes = null;
    });
  }

  @override
  void initState() {
    super.initState();
    //_selectedCarId = widget.initialCarId;
    if (widget.initialCarId != null){
      _selectedCarId = widget.initialCarId;
    }
  }
  
  @override
  void didUpdateWidget(covariant AddRecordScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Оновлюємо вибір, якщо екран перевідкрили з іншим initialCarId
    if (widget.initialCarId != oldWidget.initialCarId &&
        widget.initialCarId != null) {
      setState(() {
        _selectedCarId = widget.initialCarId;
        _carError = null;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mileageController.dispose();
    _costController.dispose();
    _dateController.dispose();
    _shopController.dispose();
    _partsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'
      ];
      _dateController.text =
          '${months[picked.month - 1]} ${picked.day}, ${picked.year}';
    }
  }

  Future<void> _saveRecord() async {
    setState(() => _isSubmitted = true);
    final isFormValid = _formKey.currentState!.validate();
    setState(() {
      _carError = _selectedCarId == null ? 'Please select a vehicle' : null;
      _categoryError =
          _selectedCategory == null ? 'Please select a category' : null;
    });

    if (!isFormValid || _selectedCarId == null || _selectedCategory == null) {
      return;
    }

    final garage = context.read<GarageProvider>();
    if (garage.isSaving) return;

    final cleanedMileage =
        _mileageController.text.replaceAll(RegExp(r'[\s,.]'), '');
    final cleanedCost = _costController.text.trim().replaceAll(',', '.');

    final newRecord = ServiceRecord(
      id: '', // Firestore згенерує ID документа автоматично
      carId: _selectedCarId!,
      title: _titleController.text.trim(),
      date: _dateController.text.trim(),
      mileage: int.parse(cleanedMileage),
      category: _selectedCategory!,
      status: _selectedStatus,
      parts: _partsController.text.trim().isEmpty
          ? 'Standard consumables'
          : _partsController.text.trim(),
      shop: _shopController.text.trim(),
      cost: double.parse(cleanedCost),
      icon: ServiceRecord.iconForCategory(_selectedCategory!),
      receiptUrl: null,
    );

    // Якщо підключено завантаження чеків (пункт 8) — використовуємо addRecordWithReceipt:
    final success = await garage.addRecord(
      record: newRecord,
      receiptFile: _selectedReceiptFile, // File? вибраний через ImagePicker (або null)
    );
    // Якщо без файлу — можна викликати: final success = await garage.addRecord(newRecord);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(garage.errorMessage ?? 'Failed to add service record'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // Очищення форми лише після успішного збереження у Firestore
    _formKey.currentState!.reset();
    _titleController.clear();
    _mileageController.clear();
    _costController.clear();
    _dateController.clear();
    _shopController.clear();
    _partsController.clear();
    setState(() {
      _isSubmitted = false;
      _selectedCategory = null;
      _categoryError = null;
      _carError = null;
      _selectedStatus = 'Completed';
      _selectedReceiptFile = null; // скидаємо прикріплене фото чека
      _selectedReceiptBytes = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newRecord.title} added to service history!'),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (MainScreen.of(context) != null) {
        MainScreen.of(context)!.setIndex(1);
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<GarageProvider>().isSaving;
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
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (widget.showBackButton) ...[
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
                  ],
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Service Record',
                        style: TextStyle(
                          color: Color(0xFF03192A),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Log your recent maintenance or repair',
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

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Vehicle *'),
                    const SizedBox(height: 4),
                    Consumer<GarageProvider>(
                      builder: (context, garage, _) {
                        final cars = garage.cars;
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            return DropdownMenu<String>(
                              width: constraints.maxWidth,
                              initialSelection: cars.any((c) => c.id == _selectedCarId)
                                  ? _selectedCarId
                                  : null,
                              hintText: cars.isEmpty ? 'No cars in garage' : 'Select vehicle',
                              errorText: _carError,
                              leadingIcon: const Padding(
                                padding: EdgeInsets.only(left: 4.0),
                                child: Icon(
                                  Icons.directions_car_outlined,
                                  color: Color(0xFF64748B),
                                  size: 22,
                                ),
                              ),
                              trailingIcon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF64748B),
                                size: 24,
                              ),
                              selectedTrailingIcon: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                color: Color(0xFF64748B),
                                size: 24,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF191C1E),
                                fontWeight: FontWeight.normal,
                              ),
                              inputDecorationTheme: InputDecorationTheme(
                                filled: true,
                                fillColor: const Color(0xFFFFFFFF),
                                hintStyle: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF191C1E),
                                  fontWeight: FontWeight.w500,
                                ),
                                hoverColor: Color(0xFFFFFFFF),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                              menuStyle: MenuStyle(
                                backgroundColor: WidgetStateProperty.all(Colors.white),
                                elevation: WidgetStateProperty.all(8),
                                shape: WidgetStateProperty.all(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              dropdownMenuEntries: cars
                                  .map(
                                    (car) => DropdownMenuEntry<String>(
                                      value: car.id,
                                      label: '${car.name} (${car.plateNumber})',
                                    ),
                                  )
                                  .toList(),
                              onSelected: (String? value) {
                                setState(() {
                                  _selectedCarId = value;
                                  _carError = null;
                                  _isSubmitted = false;
                                });
                              },
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    
                    // 1. Repair Title *
                    _buildFieldLabel('Repair Title *'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _titleController,
                      label: 'e.g. Brake Pad Replacement',
                      prefixIcon: Icons.precision_manufacturing_outlined,
                      bgColor: const Color(0xFFFFFFFF),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                          _categoryError = null;
                          _carError = null;
                          setState(() => _carError = null);
                        }
                      },
                      validator: (value) {
                        if(!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter repair or service title';
                        }
                        if (value.trim().length < 3) {
                          return 'Title must be at least 3 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // 2. Work Category *
                    _buildFieldLabel('Work Category *'),
                    const SizedBox(height: 4),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return DropdownMenu<String>(
                          width: constraints.maxWidth,
                          initialSelection: _selectedCategory,
                          hintText: 'Select category',
                          errorText: _categoryError,
                          leadingIcon: const Padding(
                            padding: EdgeInsets.only(left: 4.0),
                            child: Icon(
                              Icons.category_outlined,
                              color: Color(0xFF64748B),
                              size: 22,
                            ),
                          ),
                          trailingIcon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF64748B),
                            size: 24,
                          ),
                          selectedTrailingIcon: const Icon(
                            Icons.keyboard_arrow_up_rounded,
                            color: Color(0xFF64748B),
                            size: 24,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF191C1E),
                            fontWeight: FontWeight.normal,
                          ),
                          inputDecorationTheme: InputDecorationTheme(
                            filled: true,
                            fillColor: const Color(0xFFFFFFFF),
                            hintStyle: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF191C1E),
                              fontWeight: FontWeight.w500,
                            ),
                            hoverColor: Color(0xFFFFFFFF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                          ),
                          menuStyle: MenuStyle(
                            backgroundColor: WidgetStateProperty.all(Colors.white),
                            elevation: WidgetStateProperty.all(8),
                            shape: WidgetStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          dropdownMenuEntries: const [
                            DropdownMenuEntry(
                                value: 'Maintenance', label: 'Maintenance'),
                            DropdownMenuEntry(
                                value: 'Engine', label: 'Engine'),
                            DropdownMenuEntry(
                                value: 'Suspension', label: 'Suspension'),
                            DropdownMenuEntry(
                                value: 'Brakes', label: 'Brakes'),
                          ],
                          onSelected: (String? value) {
                            setState(() {
                              _selectedCategory = value;
                              _categoryError = null;
                              _carError = null;
                              _isSubmitted = false;
                            });
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // 3. Service Status *
                    _buildFieldLabel('Service Status *'),
                    const SizedBox(height: 6),
                    Row(
                      children: ['Completed', 'Scheduled'].map((status) {
                        final isSelected = _selectedStatus == status;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: status == 'Completed' ? 8 : 0,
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
                                      : const Color(0xFFFFFFFF),
                                  borderRadius: BorderRadius.circular(8),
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

                    const SizedBox(height: 16),

                    // 4. Current Mileage & Total Cost
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Current Mileage *'),
                              const SizedBox(height: 4),
                              CustomTextField(
                                controller: _mileageController,
                                label: '145000',
                                bgColor: const Color(0xFFFFFFFF),
                                prefixIcon: Icons.speed,
                                keyboardType: TextInputType.number,
                                onChanged: (text) {
                                  if (_isSubmitted) {
                                    setState(() => _isSubmitted = false);
                                    setState(() => _categoryError = null);
                                    setState(() => _carError = null);
                                  }
                                },
                                validator: (value) {
                                  if(!_isSubmitted) return null;
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final parsed = int.tryParse(
                                    value.replaceAll(RegExp(r'[\s,.]'), ''),
                                  );
                                  if (parsed == null || parsed < 0) {
                                    return 'Invalid km';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Total Cost *'),
                              const SizedBox(height: 4),
                              CustomTextField(
                                controller: _costController,
                                label: '0.00',
                                prefixIcon: Icons.money,
                                bgColor: const Color(0xFFFFFFFF),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                onChanged: (text) {
                                  if (_isSubmitted) {
                                    setState(() => _isSubmitted = false);
                                    setState(() => _categoryError = null);
                                    setState(() => _carError = null);
                                  }
                                },
                                validator: (value) {
                                  if(!_isSubmitted) return null;
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final parsed = double.tryParse(
                                    value.trim().replaceAll(',', '.'),
                                  );
                                  if (parsed == null || parsed < 0) {
                                    return 'Invalid cost';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 5. Service Date *
                    _buildFieldLabel('Service Date *'),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: CustomTextField(
                          controller: _dateController,
                          label: 'Nov 25, 2026',
                          prefixIcon: Icons.calendar_today_outlined,
                          bgColor: const Color(0xFFFFFFFF),
                          onChanged: (text) {
                            if (_isSubmitted) {
                              setState(() => _isSubmitted = false);
                              setState(() => _categoryError = null);
                              setState(() => _carError = null);
                            }
                          },
                          validator: (value) {
                            if(!_isSubmitted) return null;
                            if (value == null || value.trim().isEmpty) {
                              return 'Select service date';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 6. Service Shop / Mechanic *
                    _buildFieldLabel('Service Shop / Mechanic *'),
                    const SizedBox(height: 4),
                    CustomTextField(
                      controller: _shopController,
                      label: 'e.g. AutoShop Pro',
                      prefixIcon: Icons.store_mall_directory_outlined,
                      bgColor: const Color(0xFFFFFFFF),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                          setState(() => _categoryError = null);
                          setState(() => _carError = null);
                        }
                      },
                      validator: (value) {
                        if(!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter service shop or mechanic name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // 7. Parts Used *
                    _buildFieldLabel('Parts Used *'),
                    const SizedBox(height: 4),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextFormField(
                        controller: _partsController,
                        maxLines: 4,
                        minLines: 2,
                        keyboardType: TextInputType.multiline,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF0F2439),
                          fontWeight: FontWeight.w500,
                        ),
                        onChanged: (text) {
                          if (_isSubmitted) {
                            setState(() => _isSubmitted = false);
                            setState(() => _categoryError = null);
                            setState(() => _carError = null);
                          }
                        },
                        validator: (value) {
                          if(!_isSubmitted) return null;
                          if (value == null || value.trim().isEmpty) {
                            return 'List parts or materials used';
                          }
                          return null;
                        },
                        decoration: const InputDecoration(
                          filled: false,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          prefixIcon: Padding(
                            padding:
                                EdgeInsets.only(left: 4, right: 8, top: 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.settings_suggest_outlined,
                                  color: Color(0xFF64748B),
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                          prefixIconConstraints: BoxConstraints(
                            minWidth: 46,
                            minHeight: 46,
                          ),
                          hintText:
                              'e.g. Ceramic pads, front rotors,\n5W-30 synthetic oil...',
                          hintStyle: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildFieldLabel('Receipt / Repair Bill'),
                    const SizedBox(height: 4),

                    if (_selectedReceiptBytes != null)
                      Stack(
                        children: [
                          GestureDetector(
                            onTap: _pickReceiptImage,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: double.infinity,
                                height: 200,
                                color: Colors.white,
                                child: Image.memory(
                                  _selectedReceiptBytes!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Row(
                              children: [
                                Material(
                                  color: const Color(0xFF03192A).withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: _pickReceiptImage,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.edit,
                                              color: Colors.white, size: 14),
                                          SizedBox(width: 4),
                                          Text(
                                            'Change',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Material(
                                  color: Colors.red.shade700.withValues(alpha: 0.9),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: _removeReceiptImage,
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: _pickReceiptImage,
                        child: CustomPaint(
                          foregroundPainter: _DashedRectPainter(
                            color: const Color(0xFFC3C7CD),
                            strokeWidth: 1.5,
                            radius: 16.0,
                            gap: 5.0,
                            dash: 6.0,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFFFF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE2E8F0),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Color(0xFF0F2439),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Attach receipt or repair bill photo',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F2439),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Supports PNG, JPG, or PDF up to 10MB',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: isSaving ? 'Saving...' : 'Save record',
                icon: Icons.garage_outlined,
                isIconOnEnd: false,
                onPressed: isSaving ? () {} :_saveRecord,
                bgColor: const Color(0xFF03192A),
                textColor: Colors.white,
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