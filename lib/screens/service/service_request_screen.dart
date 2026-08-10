import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../data/services/api_service.dart';

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const primaryContainer = Color(0xFFCE1126);
  static const onPrimary = Colors.white;
  static const background = Color(0xFFFCF9F8);
  static const onBackground = Color(0xFF1C1B1B);
  static const surface = Color(0xFFFCF9F8);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
  static const surfaceVariant = Color(0xFFE5E2E1);
  static const surfaceContainerLow = Color(0xFFF6F3F2);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const secondary = Color(0xFF006E28);
  static const tertiary = Color(0xFF705D00);
  static const error = Color(0xFFBA1A1A);
  static const outline = Color(0xFF916F6C);
  static const outlineVariant = Color(0xFFE6BDBA);
}

class ServiceRequestScreen extends StatefulWidget {
  const ServiceRequestScreen({super.key});

  @override
  State<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _addressController = TextEditingController();
  final _passportController = TextEditingController();

  final _arrivalDateController = TextEditingController();
  final _purposeController = TextEditingController();
  final _familyCountController = TextEditingController();
  final _otherTypeController = TextEditingController();

  PhoneNumber _phoneNumber1 = PhoneNumber(isoCode: 'EG');
  PhoneNumber _phoneNumber2 = PhoneNumber(isoCode: 'EG');

  String? _maritalStatus;
  final _descriptionController = TextEditingController();

  // Checkboxes
  bool _reqLegal = false;
  bool _reqEducational = false;
  bool _reqSocial = false;
  bool _reqGuidance = false;
  bool _reqFinancial = false;
  bool _reqMedical = false;
  bool _reqTraining = false;
  bool _reqOther = false;

  bool _pledgeAccepted = false;

  List<XFile> _selectedImages = [];
  bool _isLoading = false;
  bool _isSuccess = false;
  String _transactionId = '';

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _phone1Controller.dispose();
    _phone2Controller.dispose();
    _addressController.dispose();
    _passportController.dispose();
    _arrivalDateController.dispose();
    _purposeController.dispose();
    _familyCountController.dispose();
    _otherTypeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<Uint8List?> _compressImage(File file) async {
    final filePath = file.absolute.path;
    var result = await FlutterImageCompress.compressWithFile(
      filePath,
      minWidth: 1080,
      minHeight: 1080,
      quality: 70,
    );
    return result;
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: TailwindColors.primary,
              onPrimary: Colors.white,
              onSurface: TailwindColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الرجاء التأكد من تعبئة جميع الحقول الإلزامية.',
            style: TextStyle(),
          ),
          backgroundColor: TailwindColors.error,
        ),
      );
      return;
    }

    final hasAidType =
        _reqLegal ||
        _reqEducational ||
        _reqSocial ||
        _reqGuidance ||
        _reqFinancial ||
        _reqMedical ||
        _reqTraining ||
        _reqOther;
    if (!hasAidType) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الرجاء اختيار نوع واحد على الأقل من الطلبات.',
            style: TextStyle(),
          ),
          backgroundColor: TailwindColors.error,
        ),
      );
      return;
    }

    if (_reqOther && _otherTypeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الرجاء تحديد نوع الطلب في الحقل (أخرى).',
            style: TextStyle(),
          ),
          backgroundColor: TailwindColors.error,
        ),
      );
      return;
    }

    if (!_pledgeAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى الموافقة على التعهد.', style: TextStyle()),
          backgroundColor: TailwindColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = ApiService();
      List<String> imageUrls = [];

      for (var i = 0; i < _selectedImages.length; i++) {
        final file = File(_selectedImages[i].path);
        final compressedBytes = await _compressImage(file);

        if (compressedBytes != null) {
          final fileName =
              'img_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
          final url = await apiService.uploadImage(compressedBytes, fileName);
          if (url != null) {
            imageUrls.add(url);
          }
        }
      }

      final transactionId = '${Random().nextInt(900000) + 100000}';

      String formattedPhone =
          (_phoneNumber1.phoneNumber ?? _phone1Controller.text)
              .replaceAll('+', '')
              .replaceAll('-', '')
              .replaceAll(' ', '');
      String formattedPhone2 =
          (_phoneNumber2.phoneNumber ?? _phone2Controller.text);

      final requestTypes = [];
      if (_reqLegal) requestTypes.add('قانوني');
      if (_reqEducational) requestTypes.add('تعليمي');
      if (_reqSocial) requestTypes.add('استشارة اجتماعية');
      if (_reqGuidance) requestTypes.add('إرشاد وتوجيه');
      if (_reqFinancial) requestTypes.add('مالي');
      if (_reqMedical) requestTypes.add('طبي');
      if (_reqTraining) requestTypes.add('تدريب');
      if (_reqOther) requestTypes.add('أخرى: ${_otherTypeController.text}');

      final payload = {
        'transactionId': transactionId,
        'fullName': _nameController.text,
        'phone': formattedPhone,
        'idNumber': _passportController.text.isNotEmpty
            ? _passportController.text
            : 'غير محدد',
        'city': 'مصر',
        'address': _addressController.text,
        'aidType': requestTypes.join(', '),
        'description':
            'تاريخ الميلاد: ${_dobController.text}\nتاريخ الوصول: ${_arrivalDateController.text}\nالغرض: ${_purposeController.text}\nالحالة الاجتماعية: ${_maritalStatus ?? ''}\nأفراد الأسرة: ${_familyCountController.text}\nهاتف بديل: $formattedPhone2\n\nتفاصيل الحالة:\n${_descriptionController.text}',
        'images': jsonEncode(imageUrls),
      };

      final errorMsg = await apiService.submitAidRequest(payload);

      setState(() => _isLoading = false);

      if (errorMsg != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ:\n$errorMsg', style: const TextStyle()),
              backgroundColor: TailwindColors.error,
            ),
          );
        }
        return;
      }

      // Success
      setState(() {
        _isSuccess = true;
        _transactionId = transactionId;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء الإرسال', style: TextStyle()),
            backgroundColor: TailwindColors.error,
          ),
        );
      }
    }
  }

  void _resetForm() {
    _nameController.clear();
    _dobController.clear();
    _phone1Controller.clear();
    _phone2Controller.clear();
    _addressController.clear();
    _passportController.clear();
    _arrivalDateController.clear();
    _purposeController.clear();
    _familyCountController.clear();
    _otherTypeController.clear();
    _descriptionController.clear();
    setState(() {
      _maritalStatus = null;
      _reqLegal = false;
      _reqEducational = false;
      _reqSocial = false;
      _reqGuidance = false;
      _reqFinancial = false;
      _reqMedical = false;
      _reqTraining = false;
      _reqOther = false;
      _pledgeAccepted = false;
      _selectedImages.clear();
      _isSuccess = false;
      _transactionId = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        appBar: _buildHeader(),
        body: _isSuccess ? _buildSuccessView() : _buildFormView(),
      ),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return AppBar(
      backgroundColor: TailwindColors.surface.withAlpha(220),
      elevation: 1,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black.withAlpha(10),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.transparent),
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Stack(
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: TailwindColors.onSurfaceVariant,
                size: 28,
              ),
              Positioned(
                top: 2,
                left: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: TailwindColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Image.asset('assets/images/logo.png', width: 32, height: 32),
              const SizedBox(width: 8),
              const Text(
                'طلب مساعدة',
                style: TextStyle(
                  color: TailwindColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: AssetImage('assets/images/logo.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 40),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Top Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: TailwindColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -60,
                    right: -60,
                    child: Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -60,
                    left: -60,
                    child: Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'استمارة تقديم طلب للجالية',
                        style: TextStyle(
                          color: TailwindColors.onPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'نحن هنا لمساعدتك. يرجى تعبئة البيانات بدقة ليتسنى لنا تقديم الدعم المناسب بأسرع وقت.',
                        style: TextStyle(
                          color: TailwindColors.onPrimary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Personal Info Section
            _buildSectionCard(
              title: 'البيانات الشخصية',
              icon: Icons.person_outline,
              accentColor: TailwindColors.secondary,
              children: [
                _buildInputField(
                  label: 'الاسم الكامل',
                  hint: 'الاسم كما في الجواز',
                  icon: Icons.badge_outlined,
                  controller: _nameController,
                  isRequired: true,
                ),
                _buildInputField(
                  label: 'تاريخ الميلاد',
                  hint: '',
                  icon: Icons.calendar_month_outlined,
                  controller: _dobController,
                  isRequired: true,
                  readOnly: true,
                  onTap: () => _selectDate(context, _dobController),
                ),
                _buildPhoneField(
                  label: 'رقم الهاتف 1 (واتساب)',
                  hint: '01X XXXX XXXX',
                  controller: _phone1Controller,
                  isRequired: true,
                  initialPhoneNumber: _phoneNumber1,
                  onInputChanged: (number) => _phoneNumber1 = number,
                ),
                _buildPhoneField(
                  label: 'رقم الهاتف 2',
                  hint: '01X XXXX XXXX',
                  controller: _phone2Controller,
                  isRequired: false,
                  initialPhoneNumber: _phoneNumber2,
                  onInputChanged: (number) => _phoneNumber2 = number,
                ),
                _buildInputField(
                  label: 'العنوان الحالي',
                  hint: 'المحافظة، المنطقة، الشارع، رقم العمارة',
                  icon: Icons.location_on_outlined,
                  controller: _addressController,
                  isRequired: true,
                ),
                _buildInputField(
                  label: 'رقم جواز السفر',
                  hint: 'أدخل رقم الجواز اليمني',
                  icon: Icons.badge_outlined,
                  controller: _passportController,
                  isRequired: true,
                  textDirection: ui.TextDirection.ltr,
                ),
                _buildInputField(
                  label: 'تاريخ الوصول الى مصر',
                  hint: '',
                  icon: Icons.flight_land_outlined,
                  controller: _arrivalDateController,
                  isRequired: true,
                  readOnly: true,
                  onTap: () => _selectDate(context, _arrivalDateController),
                ),
                _buildInputField(
                  label: 'الغرض من الإقامة',
                  hint: 'دراسة، علاج، الخ',
                  icon: Icons.assignment_outlined,
                  controller: _purposeController,
                  isRequired: true,
                ),
                _buildDropdownField(
                  label: 'الحالة الاجتماعية',
                  value: _maritalStatus,
                  items: const ['أعزب', 'متزوج', 'مطلق', 'أرمل'],
                  onChanged: (val) => setState(() => _maritalStatus = val),
                  isRequired: true,
                ),
                _buildInputField(
                  label: 'عدد أفراد الأسرة المتواجدين في مصر',
                  hint: '0',
                  icon: Icons.family_restroom_outlined,
                  controller: _familyCountController,
                  isRequired: true,
                  isNumber: true,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Request Details Section
            _buildSectionCard(
              title: 'تفاصيل الطلب',
              icon: Icons.list_alt_outlined,
              accentColor: TailwindColors.tertiary,
              children: [
                RichText(
                  text: const TextSpan(
                    text: 'نوع الطلب ',
                    style: TextStyle(
                      color: TailwindColors.onSurfaceVariant,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: TailwindColors.error),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildCheckbox(
                      'قانوني',
                      _reqLegal,
                      (v) => setState(() => _reqLegal = v!),
                    ),
                    _buildCheckbox(
                      'تعليمي',
                      _reqEducational,
                      (v) => setState(() => _reqEducational = v!),
                    ),
                    _buildCheckbox(
                      'استشارة اجتماعية',
                      _reqSocial,
                      (v) => setState(() => _reqSocial = v!),
                    ),
                    _buildCheckbox(
                      'إرشاد وتوجيه',
                      _reqGuidance,
                      (v) => setState(() => _reqGuidance = v!),
                    ),
                    _buildCheckbox(
                      'مالي',
                      _reqFinancial,
                      (v) => setState(() => _reqFinancial = v!),
                    ),
                    _buildCheckbox(
                      'طبي',
                      _reqMedical,
                      (v) => setState(() => _reqMedical = v!),
                    ),
                    _buildCheckbox(
                      'تدريب',
                      _reqTraining,
                      (v) => setState(() => _reqTraining = v!),
                    ),
                    _buildCheckbox(
                      'أخرى',
                      _reqOther,
                      (v) => setState(() => _reqOther = v!),
                    ),
                  ],
                ),
                if (_reqOther) ...[
                  const SizedBox(height: 16),
                  _buildInputField(
                    label: 'أخرى (يرجى التحديد)',
                    hint: 'اكتب نوع الطلب...',
                    icon: Icons.edit_outlined,
                    controller: _otherTypeController,
                    isRequired: true,
                  ),
                ],
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        text:
                            'تفاصيل إضافية حول الطلب (يرجى توضيح سبب الحاجة للمساعدة) ',
                        style: TextStyle(
                          color: TailwindColors.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: TailwindColors.error),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      style: const TextStyle(
                        fontSize: 14,
                        color: TailwindColors.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'يرجى كتابة التفاصيل بوضوح...',
                        hintStyle: TextStyle(
                          color: TailwindColors.onSurfaceVariant.withAlpha(150),
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: TailwindColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: TailwindColors.primary,
                          ),
                        ),
                      ),
                      validator: (v) => v!.trim().isEmpty ? 'مطلوب' : null,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Attachments Section
            _buildSectionCard(
              title: 'المرفقات',
              icon: Icons.upload_file_outlined,
              accentColor: TailwindColors.outline,
              children: [
                const Text(
                  'المستندات المرفقة (إذا كانت هناك مستندات تدعم الطلب).',
                  style: TextStyle(
                    fontSize: 12,
                    color: TailwindColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickImages,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 128,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: TailwindColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: TailwindColors.outlineVariant,
                        style: BorderStyle.solid,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 32,
                          color: TailwindColors.outline,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'اضغط هنا لرفع الملفات',
                          style: TextStyle(
                            color: TailwindColors.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_selectedImages.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_selectedImages.length, (index) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selectedImages[index].path),
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: InkWell(
                              onTap: () => _removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(128),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),

            // Pledge Section
            Container(
              decoration: BoxDecoration(
                color: TailwindColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: TailwindColors.primary.withAlpha(50)),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تعهد',
                    style: TextStyle(
                      color: TailwindColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: _pledgeAccepted,
                    onChanged: (v) =>
                        setState(() => _pledgeAccepted = v ?? false),
                    title: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: TailwindColors.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.6,
                        ),
                        children: [
                          const TextSpan(text: 'أقر أنا '),
                          TextSpan(
                            text: _nameController.text.isNotEmpty
                                ? _nameController.text
                                : '...................',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: TailwindColors.onSurface,
                            ),
                          ),
                          const TextSpan(
                            text:
                                ' بأن جميع المعلومات الواردة في هذه الاستمارة صحيحة وكاملة، وأتعهد بإبلاغ هيئة الجالية بأي تغييرات تطرأ على هذه المعلومات.',
                          ),
                        ],
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    activeColor: TailwindColors.primary,
                    dense: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TailwindColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: TailwindColors.onPrimary,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'إرسال الطلب',
                            style: TextStyle(
                              color: TailwindColors.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.send_outlined,
                            color: TailwindColors.onPrimary,
                            size: 20,
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'سيتم مراجعة طلبك والتواصل معك في أقرب وقت ممكن.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TailwindColors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: TailwindColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: accentColor, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        color: TailwindColors.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required bool isRequired,
    bool readOnly = false,
    bool isNumber = false,
    VoidCallback? onTap,
    ui.TextDirection? textDirection,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: TailwindColors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              children: isRequired
                  ? [
                      const TextSpan(
                        text: '*',
                        style: TextStyle(color: TailwindColors.error),
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            onTap: onTap,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            textDirection: textDirection,
            style: const TextStyle(
              fontSize: 14,
              color: TailwindColors.onSurface,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: TailwindColors.onSurfaceVariant.withAlpha(150),
                fontSize: 14,
              ),
              hintTextDirection: textDirection,
              suffixIcon: Icon(
                icon,
                color: TailwindColors.onSurfaceVariant.withAlpha(128),
              ),
              filled: true,
              fillColor: TailwindColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: TailwindColors.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (val) {
              if (controller == _nameController) setState(() {});
            },
            validator: isRequired
                ? (v) => v!.trim().isEmpty ? 'مطلوب' : null
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isRequired,
    required PhoneNumber initialPhoneNumber,
    required void Function(PhoneNumber) onInputChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: TailwindColors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              children: isRequired
                  ? [
                      const TextSpan(
                        text: '*',
                        style: TextStyle(color: TailwindColors.error),
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: InternationalPhoneNumberInput(
              onInputChanged: onInputChanged,
              selectorConfig: const SelectorConfig(
                selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                useEmoji: true,
                setSelectorButtonAsPrefixIcon: true,
                leadingPadding: 16,
                trailingSpace: false,
              ),
              ignoreBlank: !isRequired,
              autoValidateMode: AutovalidateMode.onUserInteraction,
              selectorTextStyle: const TextStyle(
                color: TailwindColors.onSurface,
              ),
              initialValue: initialPhoneNumber,
              textFieldController: controller,
              formatInput: true,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              inputDecoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: TailwindColors.onSurfaceVariant.withAlpha(150),
                  fontSize: 14,
                ),
                filled: true,
                fillColor: TailwindColors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: TailwindColors.primary),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              errorMessage: 'رقم غير صحيح',
              validator: (value) {
                if (isRequired && (value == null || value.trim().isEmpty)) {
                  return 'مطلوب';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    required bool isRequired,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: TailwindColors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              children: isRequired
                  ? [
                      const TextSpan(
                        text: '*',
                        style: TextStyle(color: TailwindColors.error),
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: value,
            style: const TextStyle(
              fontSize: 14,
              color: TailwindColors.onSurface,
            ),
            decoration: InputDecoration(
              suffixIcon: const Icon(
                Icons.arrow_drop_down,
                color: TailwindColors.onSurfaceVariant,
              ),
              filled: true,
              fillColor: TailwindColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: TailwindColors.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            hint: const Text('اختر...'),
            items: items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: onChanged,
            validator: isRequired ? (v) => v == null ? 'مطلوب' : null : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(
    String title,
    bool value,
    void Function(bool?) onChanged,
  ) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: value
              ? TailwindColors.primary.withAlpha(25)
              : TailwindColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: value ? TailwindColors.primary : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              value ? Icons.check_box : Icons.check_box_outline_blank,
              color: value
                  ? TailwindColors.primary
                  : TailwindColors.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: value
                    ? TailwindColors.primary
                    : TailwindColors.onSurface,
                fontWeight: value ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: TailwindColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: TailwindColors.secondary.withAlpha(50),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: TailwindColors.secondary.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_circle_outline,
                      color: TailwindColors.secondary,
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'تم إرسال طلبك بنجاح!',
                  style: TextStyle(
                    color: TailwindColors.secondary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'تم تسجيل استمارتك وسيقوم فريقنا بالتواصل معك قريباً على رقم الهاتف الذي أدخلته.',
                  style: TextStyle(
                    color: TailwindColors.onSurfaceVariant,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: TailwindColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: TailwindColors.outlineVariant.withAlpha(100),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'رقم المعاملة الخاص بك',
                        style: TextStyle(
                          color: TailwindColors.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _transactionId,
                        style: const TextStyle(
                          color: TailwindColors.onSurface,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _resetForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TailwindColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'تقديم طلب آخر',
                      style: TextStyle(
                        color: TailwindColors.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
