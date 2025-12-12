// lib/TrackingSetupScreen.dart

import 'package:flutter/material.dart';
import 'TripDataEntryScreen.dart';
import 'contact_model.dart';
import 'MainServiceRouter.dart'; // للوصول إلى GlobalData

// ملاحظة: يُفترض وجود تعريف لـ Contact و GlobalData و TripDataEntryScreen
// وتفاصيلهم غير موجودة هنا، لكن الكود يعتمد على وجودهم.

class TrackingSetupScreen extends StatefulWidget {
  final List<Contact> emergencyContacts;

  const TrackingSetupScreen({super.key, required this.emergencyContacts});

  @override
  State<TrackingSetupScreen> createState() => _TrackingSetupScreenState();
}

class _TrackingSetupScreenState extends State<TrackingSetupScreen> {
  final int minSelection = 3;
  late List<bool> _selectedContacts;

  // عند التهيئة، يجب أن نبدأ بقيمة GlobalData المحفوظة
  DateTime? _returnDate = GlobalData.savedReturnDate;

  String? _returnTimePeriod;
  String? _returnTimeSlot = GlobalData.savedReturnTimeSlot;

  // استخدام GlobalData مباشرة في البداية
  final TextEditingController _notesController = TextEditingController(
    text: GlobalData.savedNotes ?? '',
  );

  // **** تم حذف متحكم البيانات الطبية ****

  final TextEditingController _startPointController = TextEditingController(
    text: GlobalData.savedStartPoint ?? 'الموقع الحالي (الرياض، السعودية)',
  );
  final TextEditingController _endPointController = TextEditingController(
    text: GlobalData.savedEndPoint ?? 'إلى أين تريد الذهاب؟',
  );

  bool _showActivationSuccess = false;
  bool _showDeactivationSuccess = false;

  final List<String> _morningSlots = ['12:00 - 05:59', '06:00 - 11:59'];
  final List<String> _eveningSlots = ['12:00 - 05:59', '06:00 - 11:59'];

  static const Duration _flashDuration = Duration(
    seconds: 1,
  ); // مدة ظهور رسالة النجاح/الفشل (1 ثانية)

  @override
  void initState() {
    super.initState();
    _selectedContacts = List<bool>.filled(
      widget.emergencyContacts.length,
      false,
    );
    // عند التحميل، إذا كانت الخدمة مفعلة، قم بتحديد جهات الاتصال المختارة سابقًا.
    if (GlobalData.isTrackingActive) {
      for (int i = 0; i < widget.emergencyContacts.length; i++) {
        final contact = widget.emergencyContacts[i];
        if (GlobalData.selectedTrackingContacts.any(
          (c) => c.phone == contact.phone,
        )) {
          _selectedContacts[i] = true;
        }
      }
    }

    // يجب إعادة تعيين هذه القيم لتكون 'null' لتبدأ الشاشة بحالة غير محددة
    if (!GlobalData.isTrackingActive) {
      _returnDate = null;
      _returnTimeSlot = null;
    }

    // تعيين الفترة الافتراضية (صباحاً) لتبدأ منها الاختيارات
    _returnTimePeriod = _returnTimeSlot == null
        ? 'AM'
        : (_morningSlots.contains(_returnTimeSlot) ? 'AM' : 'PM');

    // يجب التأكد أن حقول النصوص تبدأ بالقيمة المحفوظة
    _notesController.text = GlobalData.savedNotes ?? '';
    // **** تم حذف تهيئة متحكم البيانات الطبية ****
    _startPointController.text =
        GlobalData.savedStartPoint ?? 'الموقع الحالي (الرياض، السعودية)';
    _endPointController.text =
        GlobalData.savedEndPoint ?? 'إلى أين تريد الذهاب؟';
  }

  @override
  void dispose() {
    _startPointController.dispose();
    _endPointController.dispose();
    _notesController.dispose();
    // **** تم حذف التخلص من متحكم البيانات الطبية ****
    super.dispose();
  }

  // دالة موحدة للتفعيل والإلغاء
  void _toggleServiceActivation() {
    if (GlobalData.isTrackingActive) {
      // إلغاء تفعيل الخدمة
      GlobalData.isTrackingActive = false;

      // ** إعادة تعيين حالة الواجهة إلى حالة غير محددة (كما طلب) **
      setState(() {
        _showDeactivationSuccess = true;

        // 1. إلغاء تحديد جهات الاتصال في واجهة المستخدم
        _selectedContacts = List<bool>.filled(
          widget.emergencyContacts.length,
          false,
        );

        // 2. إلغاء تحديد التاريخ والوقت في واجهة المستخدم (يعود فارغًا)
        // ومسحها من GlobalData
        GlobalData.savedReturnDate = null;
        GlobalData.savedReturnTimeSlot = null;

        _returnDate = null;
        _returnTimeSlot = null;
        _returnTimePeriod = 'AM';

        // 3. إعادة تعيين حقول النصوص إلى القيم المحفوظة في GlobalData
        GlobalData.savedMedicalInfo =
            null; // إعادة تعيين البيانات الطبية في GlobalData
        _notesController.text = GlobalData.savedNotes ?? '';
        _startPointController.text =
            GlobalData.savedStartPoint ?? 'الموقع الحالي (الرياض، السعودية)';
        _endPointController.text =
            GlobalData.savedEndPoint ?? 'إلى أين تريد الذهاب؟';
      });

      Future.delayed(_flashDuration, () {
        if (mounted) {
          setState(() {
            _showDeactivationSuccess = false;
          });
        }
      });
      return;
    }

    // --- التفعيل ---
    int selectedCount = _selectedContacts.where((b) => b).length;

    if (selectedCount < minSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء تحديد 3 جهات اتصال على الأقل لتفعيل الخدمة.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_returnDate == null || _returnTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء تحديد تاريخ ووقت العودة المتوقع.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // حفظ البيانات
    GlobalData.savedNotes = _notesController.text;
    // **** تم حذف حفظ البيانات الطبية ****
    GlobalData.savedStartPoint = _startPointController.text;
    GlobalData.savedEndPoint = _endPointController.text;
    GlobalData.savedReturnDate = _returnDate;
    GlobalData.savedReturnTimeSlot = _returnTimeSlot;

    // حفظ جهات الاتصال المحددة حالياً
    GlobalData.selectedTrackingContacts = [];
    for (int i = 0; i < widget.emergencyContacts.length; i++) {
      if (_selectedContacts[i]) {
        GlobalData.selectedTrackingContacts.add(widget.emergencyContacts[i]);
      }
    }

    GlobalData.isTrackingActive = true;

    setState(() {
      _showActivationSuccess = true;
    });

    Future.delayed(_flashDuration, () {
      if (mounted) {
        setState(() {
          _showActivationSuccess = false;
        });
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _returnDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
    );
    if (picked != null && picked != _returnDate) {
      setState(() {
        _returnDate = picked;
        // عند اختيار تاريخ، يجب التأكد أن هناك فترة زمنية محددة.
        if (_returnTimeSlot == null) {
          _returnTimePeriod = 'AM';
          _returnTimeSlot = _morningSlots[1]; // تحديد قيمة افتراضية صالحة
        }
      });
    }
  }

  Widget _buildActivationButton(BuildContext context) {
    bool isActive = GlobalData.isTrackingActive;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16.0,
        16.0,
        16.0,
        16.0 + MediaQuery.of(context).padding.bottom,
      ),
      color: Colors.black,
      child: ElevatedButton(
        onPressed: _toggleServiceActivation,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 55),
          // اللون أخضر للتفعيل وأحمر للإلغاء
          backgroundColor: isActive ? Colors.red : const Color(0xFF00B075),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          isActive ? 'إلغاء تفعيل الخدمة' : 'تفعيل الخدمة',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // تم التعديل على مدة الظهور والخلفية
  Widget _buildSuccessMessage(BuildContext context) {
    String message;
    IconData icon;
    Color color;

    if (_showActivationSuccess) {
      message = 'تم تفعيل الخدمة بنجاح';
      icon = Icons.check_circle_outline;
      color = const Color(0xFF00B075);
    } else if (_showDeactivationSuccess) {
      message = 'تم إلغاء تفعيل الخدمة بنجاح';
      icon = Icons.cancel_outlined;
      color = Colors.red;
    } else {
      return const SizedBox.shrink(); // لا شيء لعرضه
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              // خلفية المربع رمادي غامق
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 60),
                const SizedBox(height: 10),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 20,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int selectedCount = _selectedContacts.where((b) => b).length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إعدادات خدمة التتبع'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0), // زيادة المسافة
              child: OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TripDataEntryScreen(),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  // اللون الرمادي لزر تعديل الإعدادات
                  foregroundColor: Colors.grey[400],
                  side: BorderSide(
                    color: Colors.grey[600]!, // حدود رمادية
                    width: 1.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // تصغير padding لتقليل حجم الزر
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'تعديل الإعدادات',
                  style: TextStyle(fontSize: 13), // تصغير الخط
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildActivationButton(context),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLocationFields(),
                  const SizedBox(height: 30),
                  _buildContactSelection(selectedCount),
                  const SizedBox(height: 30),
                  // **** تم حذف استدعاء قسم البيانات الطبية ****
                  _buildReturnTimeSettings(),
                  const SizedBox(height: 120),
                ],
              ),
            ),

            // رسالة النجاح/الإلغاء الموحدة
            _buildSuccessMessage(context),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // دوال بناء المكونات المساعدة
  // ----------------------------------------------------

  Widget _buildLocationFields() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Column(
            children: [
              const Icon(Icons.circle, color: Color(0xFF00B075), size: 12),
              SizedBox(
                height: 35,
                child: VerticalDivider(color: Colors.grey[700], thickness: 2),
              ),
              const Icon(Icons.location_on, color: Colors.red, size: 20),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              children: [
                _LocationBarItem(
                  controller: _startPointController,
                  hintText: 'الموقع الحالي',
                  isStartPoint: true,
                  onTapped: () {},
                ),
                const Divider(height: 1, color: Colors.grey),
                _LocationBarItem(
                  controller: _endPointController,
                  hintText: 'إلى أين تريد الذهاب؟',
                  isStartPoint: false,
                  onTapped: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // **** تم حذف دالة _buildMedicalInfoSection() ****

  Widget _buildContactSelection(int selectedCount) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
        // **** إضافة الظل للتجميل ****
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
        // ***************************
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. العنوان الرئيسي
          Row(
            children: [
              const Icon(Icons.location_on, color: Color(0xFF00B075), size: 20),
              const SizedBox(width: 8),
              const Text(
                'جهات اتصال الطوارئ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00B075),
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
          const SizedBox(height: 5),

          // 2. النص الفرعي
          const Text(
            'سيتم إرسال رسالة تنبيه لهذه الجهات في حين حان وقت العودة ولم يتم تأكيد الوصول.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 15),

          // 3. قائمة جهات الاتصال بتصميم الصورة
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.emergencyContacts.length,
            itemBuilder: (context, index) {
              final contact = widget.emergencyContacts[index];
              return Column(
                // استخدام عمود لتضمين الفاصل
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10.0,
                    ), // مسافة عمودية
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // أيقونة التحديد (Checkbox)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedContacts[index] =
                                  !_selectedContacts[index];
                            });
                          },
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                // إطار خارجي (دائري)
                                color: _selectedContacts[index]
                                    ? const Color(
                                        0xFF00B075,
                                      ) // أخضر عند التحديد
                                    : Colors
                                          .grey[600]!, // رمادي عند عدم التحديد
                                width: 2,
                              ),
                              color: Colors.transparent,
                            ),
                            // يظهر دائرة خضراء صغيرة داخل الإطار لتأكيد التحديد
                            child: _selectedContacts[index]
                                ? Center(
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF00B075),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 15),
                        // تفاصيل جهة الاتصال
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                              ),
                              const SizedBox(height: 2),
                              // خط تحت الاسم (حسب تصميم الصورة)
                              Container(
                                height: 1,
                                width:
                                    contact.name.length *
                                    10.0, // تقدير عرض الخط
                                color: Colors.grey[700],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                // عكس الترتيب ليظهر الرقم أولاً ثم الصلة
                                '${contact.phone} - ${contact.relation}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                textDirection:
                                    TextDirection.ltr, // لترتيب الرقم
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // **** إضافة فاصل بين العناصر (للتجميل) ****
                  if (index < widget.emergencyContacts.length - 1)
                    Divider(height: 1, color: Colors.grey[700]),
                  // ******************************************
                ],
              );
            },
          ),

          const SizedBox(height: 15),

          // 4. عداد التحديد المطلوب
          Text(
            '$selectedCount محدد (مطلوب 3 على الأقل)',
            style: TextStyle(
              fontSize: 14,
              color: selectedCount < minSelection
                  ? Colors
                        .red // أحمر إذا كان العدد أقل من 3
                  : const Color(0xFF00B075), // أخضر إذا كان العدد 3 أو أكثر
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }

  Widget _buildReturnTimeSettings() {
    void updateTimePeriod(String period, String defaultSlot) {
      setState(() {
        _returnTimePeriod = period;
        final currentPeriodSlots = _returnTimePeriod == 'AM'
            ? _morningSlots
            : _eveningSlots;

        // عند تغيير الفترة، يجب تحديث نطاق الوقت إذا كان غير محدد أو ينتمي للفترة السابقة
        if (_returnTimeSlot == null ||
            !currentPeriodSlots.contains(_returnTimeSlot)) {
          _returnTimeSlot = defaultSlot;
        }
      });
      GlobalData.savedReturnTimeSlot = _returnTimeSlot;
    }

    void updateTimeSlot(String slot) {
      setState(() {
        _returnTimeSlot = slot;
      });
      GlobalData.savedReturnTimeSlot = slot;
    }

    // عكس الترتيب ليظهر "11:59 – 6:00" قبل "5:59 – 12:00" كما في الصورة
    final Map<String, String> timeSlotsDisplay = {
      '12:00 - 05:59': '5:59 – 12:00',
      '06:00 - 11:59': '11:59 – 6:00',
    };

    final List<String> currentSlots = _returnTimePeriod == 'AM'
        ? _morningSlots
        : _eveningSlots;

    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. عنوان القسم
          Row(
            children: [
              const Icon(
                Icons.access_time_filled,
                color: Color(0xFF00B075),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'موعد العودة المتوقع',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00B075),
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
          const SizedBox(height: 15),

          // 2. حقل التاريخ
          const Text(
            'تاريخ العودة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 5),

          GestureDetector(
            onTap: () => _selectDate(context),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _returnDate == null
                        ? 'اختر تاريخ العودة'
                        : MaterialLocalizations.of(
                            context,
                          ).formatShortDate(_returnDate!),
                    style: TextStyle(
                      color: _returnDate == null
                          ? Colors.grey[400]
                          : Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF00B075),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 3. اختيار الوقت
          const Text(
            'وقت العودة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 5),

          // الصف العلوي (صباحاً/مساءً)
          Row(
            children: [
              _TimeSelectionButton(
                label: 'مساءً (PM)',
                timeRange: timeSlotsDisplay[_eveningSlots[1]]!,
                // يكون محددًا فقط إذا كانت الفترة الحالية مساءً وكان _returnTimeSlot غير null
                isSelected:
                    _returnTimePeriod == 'PM' && _returnTimeSlot != null,
                onPressed: () => updateTimePeriod('PM', _eveningSlots[1]),
                onSlotPressed: () => updateTimeSlot(_eveningSlots[1]),
                isTopRow: true,
              ),
              const SizedBox(width: 4),
              _TimeSelectionButton(
                label: 'صباحاً (AM)',
                timeRange: timeSlotsDisplay[_morningSlots[1]]!,
                // يكون محددًا فقط إذا كانت الفترة الحالية صباحاً وكان _returnTimeSlot غير null
                isSelected:
                    _returnTimePeriod == 'AM' && _returnTimeSlot != null,
                onPressed: () => updateTimePeriod('AM', _morningSlots[1]),
                onSlotPressed: () => updateTimeSlot(_morningSlots[1]),
                isTopRow: true,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // الصف السفلي لنطاقات الوقت الفعلي
          Row(
            children: [
              _TimeSelectionButton(
                label: timeSlotsDisplay[currentSlots[0]]!,
                timeRange: '',
                // يكون محددًا فقط إذا كان هو _returnTimeSlot الحالي
                isSelected: _returnTimeSlot == currentSlots[0],
                onPressed: () => updateTimeSlot(currentSlots[0]),
                onSlotPressed: () => updateTimeSlot(currentSlots[0]),
                isTopRow: false,
              ),
              const SizedBox(width: 4),

              _TimeSelectionButton(
                label: timeSlotsDisplay[currentSlots[1]]!,
                timeRange: '',
                // يكون محددًا فقط إذا كان هو _returnTimeSlot الحالي
                isSelected: _returnTimeSlot == currentSlots[1],
                onPressed: () => updateTimeSlot(currentSlots[1]),
                onSlotPressed: () => updateTimeSlot(currentSlots[1]),
                isTopRow: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// ويدجت مساعدة (Helper Widgets)
// ----------------------------------------------------

class _LocationBarItem extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isStartPoint;
  final VoidCallback onTapped;

  const _LocationBarItem({
    required this.controller,
    required this.hintText,
    required this.isStartPoint,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        color: Colors.transparent,
        child: TextField(
          controller: controller,
          readOnly: true,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: isStartPoint ? Colors.white70 : Colors.white,
            fontSize: 16,
            fontWeight: isStartPoint ? FontWeight.normal : FontWeight.bold,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.grey[600]),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
            suffixIcon: isStartPoint
                ? null
                : const Icon(Icons.search, color: Color(0xFF00B075), size: 24),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeSelectionButton extends StatelessWidget {
  final String label;
  final String timeRange;
  final bool isSelected;
  final VoidCallback onPressed;
  final VoidCallback onSlotPressed;
  final bool isTopRow;

  // تعريف الألوان كـ static const
  static const Color activeColor = Color(0xFF38B2AC);
  static const Color darkBackgroundColor = Color(0xFF2C2C2C);
  static const Color inactiveBorderColor = Color(0xFF3C3C3C);

  const _TimeSelectionButton({
    required this.label,
    required this.timeRange,
    required this.isSelected,
    required this.onPressed,
    required this.onSlotPressed,
    required this.isTopRow,
  });

  @override
  Widget build(BuildContext context) {
    // اللون الأخضر (#00B075) يستخدم لـ AM/PM عند التحديد
    // اللون السماوي (#38B2AC) يستخدم لنطاق الوقت عند التحديد
    final Color selectedColor = isTopRow
        ? const Color(0xFF00B075) // أخضر لـ AM/PM
        : activeColor; // سماوي لنطاق الوقت

    final Color finalBackgroundColor = isSelected
        ? selectedColor
        : Colors.grey[800]!; // الرمادي الداكن للخلفية

    final Color textColor = isSelected
        ? Colors
              .black // أسود عند التحديد
        : Colors.white; // أبيض عند عدم التحديد

    // بناء الحدود
    Border border = isSelected
        ? Border.all(color: selectedColor, width: 0.5)
        : Border.all(color: Colors.grey[700]!, width: 1);

    // النص الفرعي (يظهر فقط للصف العلوي AM/PM)
    final Widget subText = isTopRow
        ? Text(
            timeRange,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? Colors.black54 : Colors.grey,
            ),
            textAlign: TextAlign.center,
          )
        : const SizedBox.shrink(); // لا شيء للصف السفلي

    return Expanded(
      child: GestureDetector(
        // عند الضغط، يتم تنفيذ الـ onPressed الخاص بالفترة أو الـ onSlotPressed الخاص بنطاق الوقت
        onTap: isTopRow ? onPressed : onSlotPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
          // تم دمج الحدود و BorderRadius هنا
          decoration: BoxDecoration(
            color: finalBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: border,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTopRow ? 18 : 14, // خط أكبر لـ AM/PM
                  fontWeight: isTopRow ? FontWeight.bold : FontWeight.w500,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              if (isTopRow) const SizedBox(height: 2),
              subText,
            ],
          ),
        ),
      ),
    );
  }
}
