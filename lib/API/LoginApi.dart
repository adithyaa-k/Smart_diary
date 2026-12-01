import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/j.dart';
import 'package:smartdiary/Login.dart';

final Dio _dio = Dio();
int? loginid;

/// Send OTP to Email
Future<bool> sendOTP(String email) async {
  try {
    final response = await _dio.post(
      "$baseurl/api/login/", // Placeholder endpoint
      data: {"username": email},
    );
    print("response.data: ${response.data}");
    loginid = response.data["login_id"];
    return response.statusCode == 200 || response.statusCode == 201;
  } catch (e) {
    print("Send OTP Error: $e");
    return false;
  }
}

/// Login API with OTP
Future<void> loginUser({
  required String email,
  required String otp,
  required BuildContext context,
  required Function(Locale) onLanguageChanged,
}) async {
  try {
    final data = FormData.fromMap({
      "email": email,
      "otp": otp,
      "login_id": loginid,
    });

    final response = await _dio.post("$baseurl/api/verify_otp/", data: data);
    print(response.data);

    final respData = response.data;
    
if (response.statusCode == 200 || response.statusCode == 201) {
  loginid = respData["login_id"];

  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('login_id', loginid!);

  final userType = (respData["UserType"] ?? "")
      .toString()
      .trim()
      .toLowerCase();

  if (userType == "user") {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HomeScreennn(onLanguageChanged: onLanguageChanged),
      ),
      (route) => false,
    );
  } else if (userType == "admin") {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Admin login detected. The Flutter admin screen has not been identified yet.",
        ),
      ),
    );
  } else {
    await prefs.remove('login_id');
    loginid = null;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Unable to identify account type. Please try again."),
      ),
    );
  }
}

      // Save loginid to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('login_id', loginid!);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              HomeScreennn(onLanguageChanged: onLanguageChanged),
        ),
        (route) => false,
      );
    } else {
      String message = "Login failed";
      if (respData is Map<String, dynamic>) {
        message = respData['message'] ?? message;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  } on DioException catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("API Error: ${e.message}")));
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Unexpected error: $e")));
  }
}

Future<void> logoutUser(
  BuildContext context,
  Function(Locale) onLanguageChanged,
) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('login_id');
  loginid = null;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) =>
          JournalLoginPage(onLanguageChanged: onLanguageChanged),
    ),
    (route) => false,
  );
}
