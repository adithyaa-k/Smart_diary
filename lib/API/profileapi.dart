import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart'; // for baseurl and loginid

// 🌍 Global ValueNotifiers for user data
ValueNotifier<String> userNameNotifier = ValueNotifier<String>('Traveler');
ValueNotifier<String> userEmailNotifier = ValueNotifier<String>('');
ValueNotifier<String> userPhoneNotifier = ValueNotifier<String>('');
ValueNotifier<String> userAddressNotifier = ValueNotifier<String>('');
ValueNotifier<String> userGenderNotifier = ValueNotifier<String>('Male');

final Dio _dio = Dio();

/// 🌍 Fetch profile globally and update notifiers
Future<void> fetchProfileGlobally() async {
  try {
    final response = await _dio.get('$baseurl/api/profile/$loginid');
    if (response.statusCode == 200) {
      final data = response.data;

      userNameNotifier.value = data['FullName'] ?? 'Traveler';
      userEmailNotifier.value = data['Email'] ?? '';
      userPhoneNotifier.value = data['Phone'].toString();
      userAddressNotifier.value = data['Address'] ?? '';
      userGenderNotifier.value = data['Gender'] ?? 'Male';

      debugPrint("✅ Profile fetched globally for ${userNameNotifier.value}");
    } else {
      debugPrint("⚠️ Failed to fetch profile: ${response.statusMessage}");
    }
  } catch (e) {
    debugPrint("❌ Error fetching profile globally: $e");
  }
}
