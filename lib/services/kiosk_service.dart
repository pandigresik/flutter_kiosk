import 'package:flutter/services.dart';

class KioskService {
  static const MethodChannel _channel = MethodChannel('com.example.antrian_kiosk/kiosk');
  
  static Future<bool> enableKioskMode() async {
    try {
      final bool result = await _channel.invokeMethod('enableKioskMode');
      return result;
    } catch (e) {
      print('Error enabling kiosk mode: $e');
      return false;
    }
  }
  
  static Future<bool> disableKioskMode() async {
    try {
      final bool result = await _channel.invokeMethod('disableKioskMode');
      return result;
    } catch (e) {
      print('Error disabling kiosk mode: $e');
      return false;
    }
  }
  
  static Future<bool> isKioskModeEnabled() async {
    try {
      final bool result = await _channel.invokeMethod('isKioskModeEnabled');
      return result;
    } catch (e) {
      print('Error checking kiosk mode status: $e');
      return false;
    }
  }
}