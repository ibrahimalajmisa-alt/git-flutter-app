// lib/TripDataEntryScreen.dart

import 'package:flutter/material.dart';
import 'TrackingSetupScreen.dart';
import 'MainServiceRouter.dart'; // للوصول إلى GlobalData
import 'contact_model.dart'; // استيراد نموذج Contact الموحد

// ===================================================
// الشاشة الرئيسية (TripDataEntryScreen)
// ===================================================
class TripDataEntryScreen extends StatefulWidget {
  const TripDataEntryScreen({super.key});

  @override
  State<TripDataEntryScreen> createState() => _TripDataEntryScreenState();
}

class _TripDataEntryScreenState extends State<TripDataEntryScreen> {
  // 1. بيانات السكن (City Selection)
  String? _selectedCity = GlobalData.savedCity;
  final List<String> _cities = [
    'الرياض',
    'جدة',
    'الدمام',
    'مكة المكرمة',
    'المدينة المنورة',
  ];

  // 2. جهات الاتصال (Contacts List)
  late List<Contact> _emergencyContacts;
  final int _maxContacts = 5;

  // 3. المعلومات الطبية (Medical Info)
  String? _selectedBloodType = GlobalData.savedBloodType;
  final List<String> _bloodTypes = [
    '+A',
    '-A',
    '+B',
    '-B',
    '+AB',
    '-AB',
    '+O',
    '-O',
  ];

  // متحكمات المعلومات الطبية الإضافية
  final TextEditingController _chronicDiseasesController =
      TextEditingController(text: GlobalData.savedChronicDiseases);

  @override
  void initState() {
    super.initState();
    // تهيئة جهات الاتصال: إذا كانت GlobalData تحتوي على بيانات، نستخدمها.
    // وإلا، نستخدم قائمة افتراضية.
    if (GlobalData.savedContacts.isNotEmpty) {
      _emergencyContacts = List<Contact>.from(
        GlobalData.savedContacts.map(
          (c) => Contact(name: c.name, relation: c.relation, phone: c.phone),
        ),
      );
    } else {
      _emergencyContacts = [
        Contact(name: 'الاسم الكامل 1', relation: 'أب', phone: '05xxxxxxxx'),
        Contact(name: 'الاسم الكامل 2', relation: 'أخ', phone: '05xxxxxxxx'),
        Contact(name: 'الاسم الكامل 3', relation: 'صديق', phone: '05xxxxxxxx'),
      ];
    }
  }

  @override
  void dispose() {
    _chronicDiseasesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // تطبيق اتجاه النص من اليمين لليسار (RTL) على مستوى الشاشة
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إعدادات بيانات المستخدم'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===================================
              // القسم 1: بيانات السكن
              // ===================================
              const _SectionTitle(title: 'بيانات السكن'),
              const SizedBox(height: 10),
              _buildCityDropdown(),

              const SizedBox(height: 30),

              // ===================================
              // القسم 2: جهات الاتصال للطوارئ
              // ===================================
              const _SectionTitle(title: 'جهات الاتصال للطوارئ (3-5)'),
              const SizedBox(height: 10),
              _buildContactsSection(),

              const SizedBox(height: 30),

              // ===================================
              // القسم 3: المعلومات الطبية (اختياري)
              // ===================================
              const _SectionTitle(title: 'المعلومات الطبية (اختياري)'),
              const SizedBox(height: 10),
              _buildMedicalInfoSection(),

              const SizedBox(height: 40),

              // ===================================
              // زر المتابعة (لحفظ البيانات والانتقال)
              // ===================================
              ElevatedButton(
                onPressed: () {
                  if (_emergencyContacts.length < 3) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'الرجاء إدخال 3 جهات اتصال للطوارئ على الأقل.',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // ===================================
                  // *** نقطة حفظ البيانات في GlobalData ***
                  // ===================================
                  GlobalData.hasCompletedDataEntry = true;
                  GlobalData.savedContacts = List<Contact>.from(
                    _emergencyContacts,
                  );
                  GlobalData.savedCity = _selectedCity;
                  GlobalData.savedBloodType = _selectedBloodType;
                  GlobalData.savedChronicDiseases =
                      _chronicDiseasesController.text;

                  // استخدام pushReplacement للانتقال إلى شاشة التتبع
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrackingSetupScreen(
                        emergencyContacts: GlobalData.savedContacts,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'متابعة إلى إعدادات الخدمة',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // دوال بناء المكونات المساعدة
  // ----------------------------------------------------

  Widget _buildCityDropdown() {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(hintText: 'اختر المدينة'),
      value: _selectedCity,
      items: _cities.map((String city) {
        return DropdownMenuItem<String>(value: city, child: Text(city));
      }).toList(),
      onChanged: (String? newValue) {
        setState(() => _selectedCity = newValue);
      },
    );
  }

  Widget _buildMedicalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropDownField(
          label: 'فصيلة الدم',
          items: _bloodTypes,
          hint: 'اختياري',
          currentValue: _selectedBloodType,
          onChanged: (newValue) =>
              setState(() => _selectedBloodType = newValue),
        ),
        const SizedBox(height: 20),
        const Text(
          'الأمراض المزمنة',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          textAlign: TextAlign.right,
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _chronicDiseasesController,
          decoration: const InputDecoration(hintText: 'سكري، ضغط، ...'),
          maxLines: 3,
          textAlign: TextAlign.right,
        ),
      ],
    );
  }

  Widget _buildContactsSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._emergencyContacts
              .asMap()
              .entries
              .map(
                (entry) => _ContactInputItem(
                  index: entry.key,
                  contact: entry.value,
                  onNameChanged: (name) => entry.value.name = name,
                  onRelationChanged: (relation) =>
                      entry.value.relation = relation,
                  onPhoneChanged: (phone) => entry.value.phone = phone,
                  onDelete: () {
                    if (_emergencyContacts.length > 3) {
                      setState(() {
                        _emergencyContacts.removeAt(entry.key);
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('الحد الأدنى 3 جهات اتصال.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                ),
              )
              .toList(),

          if (_emergencyContacts.length < _maxContacts) ...[
            const Divider(height: 20, color: Colors.grey),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _emergencyContacts.add(
                    Contact(name: '', relation: '', phone: ''),
                  );
                });
              },
              icon: const Icon(
                Icons.add_circle_outline,
                color: Color(0xFF00B075),
              ),
              label: const Text(
                'أضف جهة اتصال',
                style: TextStyle(color: Color(0xFF00B075)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropDownField({
    required String label,
    required List<String> items,
    required String hint,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          textAlign: TextAlign.right,
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
          ),
          value: currentValue,
          items: items.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ----------------------------------------------------
// ويدجت الإدخال لجهات الاتصال
// ----------------------------------------------------

class _ContactInputItem extends StatelessWidget {
  final int index;
  final Contact contact;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onRelationChanged;
  final ValueChanged<String> onPhoneChanged;
  final VoidCallback onDelete;

  final TextEditingController _nameController;
  final TextEditingController _relationController;
  final TextEditingController _phoneController;

  _ContactInputItem({
    required this.index,
    required this.contact,
    required this.onNameChanged,
    required this.onRelationChanged,
    required this.onPhoneChanged,
    required this.onDelete,
    super.key,
  }) : _nameController = TextEditingController(text: contact.name),
       _relationController = TextEditingController(text: contact.relation),
       _phoneController = TextEditingController(text: contact.phone);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'جهة الاتصال ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 8),

          _ContactTextField(
            label: 'الاسم',
            controller: _nameController,
            onChanged: onNameChanged,
            hint: 'الاسم الكامل',
            keyboardType: TextInputType.text,
            isPhoneNumber: false,
          ),
          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _ContactTextField(
                  label: 'صلة القرابة',
                  controller: _relationController,
                  onChanged: onRelationChanged,
                  hint: 'أخ، أب، صديق...',
                  keyboardType: TextInputType.text,
                  isPhoneNumber: false,
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: _ContactTextField(
                  label: 'رقم الجوال',
                  controller: _phoneController,
                  onChanged: onPhoneChanged,
                  hint: '05xxxxxxxx',
                  keyboardType: TextInputType.phone,
                  // يجب أن يكون اتجاه الأرقام من اليسار لليمين حتى في سياق RTL
                  isPhoneNumber: true,
                ),
              ),
            ],
          ),

          const Divider(height: 25, color: Colors.grey),
        ],
      ),
    );
  }
}

class _ContactTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final bool isPhoneNumber;

  const _ContactTextField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.keyboardType,
    required this.isPhoneNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
          textAlign: TextAlign.right,
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          // اتجاه النص يكون LTR للأرقام (الهاتف) و RTL للنصوص (الأسماء)
          textDirection: isPhoneNumber ? TextDirection.ltr : TextDirection.rtl,
          textAlign: isPhoneNumber ? TextAlign.left : TextAlign.right,
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------
// ويدجت مساعدة (Helper Widgets)
// ----------------------------------------------------

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Color(0xFF00B075),
      ),
      textAlign: TextAlign.right,
    );
  }
}
