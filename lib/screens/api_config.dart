import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class ApiConfig {
  static String baseUrl = "";

  static Future<void> init() async {
    String ip;

    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;

      if (androidInfo.isPhysicalDevice == false) {
        ip = "10.0.2.2";
      } else {
        ip = "192.168.1.171";
      }
    } else if (Platform.isIOS) {
      ip = "127.0.0.1";
    } else {
      ip = "localhost";
    }

    baseUrl = "http://$ip:8080/api";
  }
}
