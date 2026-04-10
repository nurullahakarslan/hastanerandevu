import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/appointment_data.dart';

class AppointmentProvider extends ChangeNotifier {
  AppointmentData data = AppointmentData();
  bool isLoading = true;

  AppointmentProvider() {
    loadDraft();
  }

  Future<void> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final String? draft = prefs.getString('appointment_draft');
    if (draft != null) {
      try {
        data = AppointmentData.fromJson(jsonDecode(draft));
      } catch (e) {
        // Handle error or ignore
      }
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appointment_draft', jsonEncode(data.toJson()));
    notifyListeners();
  }

  void updateData(AppointmentData newData) {
    data = newData;
    saveDraft();
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('appointment_draft');
    data = AppointmentData();
    notifyListeners();
  }

  // Common validators
  static String? validateTc(String? value) {
    if (value == null || value.isEmpty) return 'TC Kimlik zorunludur';
    if (value.length != 11) return '11 haneli olmalıdır';
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) return 'Sadece rakam içermelidir';
    if (value.startsWith('0')) return '0 ile başlayamaz';

    List<int> digits = value.split('').map((e) => int.parse(e)).toList();
    
    int oddSum = digits[0] + digits[2] + digits[4] + digits[6] + digits[8];
    int evenSum = digits[1] + digits[3] + digits[5] + digits[7];
    
    int tenth = (oddSum * 7 - evenSum) % 10;
    if (digits[9] != tenth) return 'Geçersiz TC Kimlik Numarası';
    
    int totalSum = 0;
    for (int i = 0; i < 10; i++) {
      totalSum += digits[i];
    }
    if (totalSum % 10 != digits[10]) return 'Geçersiz TC Kimlik Numarası';

    return null;
  }
}
