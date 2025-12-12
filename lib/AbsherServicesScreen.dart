// lib/AbsherServicesScreen.dart

import 'package:flutter/material.dart';
import 'MainServiceRouter.dart';

// ==========================================
// شاشة الخدمات الرئيسية (StatelessWidget)
// ==========================================
class AbsherServicesScreen extends StatelessWidget {
  const AbsherServicesScreen({super.key});

  final List<Map<String, dynamic>> _gridServices = const [
    // الصف الأول
    {
      'title': 'تجديد جواز السفر',
      'icon': Icons.description_outlined,
      'isTracker': false,
    },
    {'title': 'تقدير', 'icon': Icons.home_work_outlined, 'isTracker': false},

    // الصف الثاني
    {
      'title': 'تسجيل المواليد',
      'icon': Icons.sentiment_satisfied_alt,
      'isTracker': false,
    },
    {
      'title': 'خدمات الهوية الوطنية',
      'icon': Icons.fingerprint_outlined,
      'isTracker': false,
    },

    // الصف الثالث
    {
      'title': 'تتبع',
      'icon': Icons.location_on_outlined,
      'isTracker': true,
    }, // الخدمة القابلة للضغط
    {
      'title': 'تجديد رخصة القيادة',
      'icon': Icons.directions_car_outlined,
      'isTracker': false,
    },

    // الصف الرابع
    {
      'title': 'خدمات سجل الأسرة',
      'icon': Icons.people_alt_outlined,
      'isTracker': false,
    },
    {
      'title': 'الإبلاغ عن فقدان',
      'icon': Icons.description_outlined,
      'isTracker': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00B075);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.crop_square_sharp, color: Colors.white, size: 28),
            const SizedBox(width: 8),
            const Text(
              'أبشر',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: const [
          Icon(Icons.settings_outlined, color: Colors.white, size: 24),
          SizedBox(width: 15),
          Icon(Icons.notifications_none, color: Colors.white, size: 24),
          SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'خدماتي',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 15),
            _buildSearchField(),
            const SizedBox(height: 25),
            _buildServicesGrid(context, primaryGreen),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context, primaryGreen),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: TextField(
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: 'ابحث باسم الخدمة...',
          hintStyle: TextStyle(color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          suffixIcon: Icon(Icons.search, color: Colors.grey[600]),
        ),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context, Color primaryGreen) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _gridServices.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        mainAxisSpacing: 15.0,
        crossAxisSpacing: 15.0,
      ),
      itemBuilder: (context, index) {
        final service = _gridServices[index];
        final bool isTracker = service['isTracker'];

        return _ServiceGridItem(
          title: service['title'],
          icon: service['icon'],
          isTracker: isTracker,
          primaryColor: primaryGreen,
          onTap: () {
            if (isTracker) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MainServiceRouter(),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'خدمة "${service['title']}" غير متوفرة حالياً.',
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildBottomNavBar(BuildContext context, Color primaryGreen) {
    return Container(
      height: 90,
      decoration: BoxDecoration(color: Colors.grey[900]),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _BottomNavItem(
              icon: Icons.grid_view,
              label: 'خدمات أخرى',
              isSelected: false,
              color: primaryGreen,
            ),
            _BottomNavItem(
              icon: Icons.work,
              label: 'عمالتي',
              isSelected: false,
              color: primaryGreen,
            ),
            _BottomNavItem(
              icon: Icons.group,
              label: 'عائلتي',
              isSelected: false,
              color: primaryGreen,
            ),
            _BottomNavItem(
              icon: Icons.person,
              label: 'خدماتي',
              isSelected: true,
              color: primaryGreen,
            ),
            _BottomNavItem(
              icon: Icons.home,
              label: 'الرئيسية',
              isSelected: false,
              color: primaryGreen,
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// ويدجت مربع الخدمة في الشبكة (StatefulWidget)
// تم التعديل لتطبيق تأثير التفاعل مع الماوس (Hover)
// ----------------------------------------------------
class _ServiceGridItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isTracker;
  final Color primaryColor;

  const _ServiceGridItem({
    required this.title,
    required this.icon,
    required this.onTap,
    required this.isTracker,
    required this.primaryColor,
    super.key,
  });

  @override
  State<_ServiceGridItem> createState() => __ServiceGridItemState();
}

class __ServiceGridItemState extends State<_ServiceGridItem> {
  // حالة تتبع مرور الماوس
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // تحديد لون الحدود بناءً على حالة الماوس
    final Color borderColor = _isHovering
        ? widget.primaryColor
        : Colors.transparent;
    // تحديد سمك الحدود
    final double borderWidth = _isHovering ? 2.0 : 0.0;
    // تحديد مقياس الأيقونة (تكبر قليلاً عند Hover)
    final double iconScale = _isHovering ? 1.1 : 1.0;
    // تحديد المدة الزمنية للانتقال (Animation Duration)
    const Duration duration = Duration(milliseconds: 200);

    return MouseRegion(
      // عند دخول الماوس إلى المنطقة
      onEnter: (event) => setState(() => _isHovering = true),
      // عند خروج الماوس من المنطقة
      onExit: (event) => setState(() => _isHovering = false),
      child: InkWell(
        onTap: widget.isTracker ? widget.onTap : () => widget.onTap(),
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          // تطبيق الحركة على حدود البطاقة
          duration: duration,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: borderColor,
              width: borderWidth,
            ), // تطبيق الحدود
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. الأيقونة (تطبيق الحركة عليها)
              AnimatedContainer(
                duration: duration,
                transform: Matrix4.identity()
                  ..scale(iconScale), // تكبير الأيقونة
                transformAlignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 30,
                    color: widget.primaryColor,
                  ),
                ),
              ),

              // 2. المسافة الثابتة بين الأيقونة والنص
              const SizedBox(height: 10),

              // 3. فاصل مرن (Spacer) لدفع النص إلى أسفل البطاقة
              const Spacer(),

              // 4. النص
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// ويدجت زر شريط التنقل السفلي (_BottomNavItem)
// ----------------------------------------------------
class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color color;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: isSelected ? color : Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? color : Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
