// lib/MainServiceRouter.dart (الكود المصحح والكامل)

import 'package:flutter/material.dart';
import 'TripDataEntryScreen.dart';
import 'TrackingSetupScreen.dart';
import 'contact_model.dart';

// ======================================================
// مركز البيانات العالمي (Global Data Center) - مصحح
// ======================================================
class GlobalData {
  static bool hasCompletedDataEntry = false;

  // 1. بيانات TripDataEntryScreen المحفوظة
  static List<Contact> savedContacts = [];
  static String? savedCity;
  static String? savedBloodType;
  static String? savedChronicDiseases;

  // 💡 المتغير المضاف لحل مشكلة 'undefined_setter'
  static String? savedMedicalInfo;

  // 2. بيانات TrackingSetupScreen المحفوظة (إعدادات الرحلة)
  static String? savedStartPoint;
  static String? savedEndPoint;
  static DateTime? savedReturnDate;
  static String? savedReturnTimeSlot;
  static List<Contact> selectedTrackingContacts =
      []; // جهات الاتصال المحددة للتتبع الفعلي

  // *** تم إضافة المتغير المطلوب هنا (savedNotes) وهو صحيح ***
  static String? savedNotes;

  // 3. حالة الخدمة
  static bool isTrackingActive = false;

  // 💡 دالة مساعدة لمسح جميع البيانات (إضافة مفيدة)
  static void clearAllData() {
    savedContacts = [];
    savedCity = null;
    savedBloodType = null;
    savedChronicDiseases = null;
    savedMedicalInfo = null;
    savedStartPoint = null;
    savedEndPoint = null;
    savedReturnDate = null;
    savedReturnTimeSlot = null;
    selectedTrackingContacts = [];
    savedNotes = null;
    isTrackingActive = false;
    hasCompletedDataEntry = false;
  }
}

// ======================================================
// موجه الخدمات الرئيسي (MainServiceRouter)
// ======================================================
class MainServiceRouter extends StatelessWidget {
  const MainServiceRouter({super.key});

  @override
  Widget build(BuildContext context) {
    if (GlobalData.hasCompletedDataEntry &&
        GlobalData.savedContacts.isNotEmpty) {
      // نذهب إلى شاشة إعدادات التتبع ونمرر جهات الاتصال المحفوظة
      return TrackingSetupScreen(emergencyContacts: GlobalData.savedContacts);
    } else {
      // نذهب إلى شاشة إدخال البيانات لأول مرة
      return const TripDataEntryScreen();
    }
  }
}
