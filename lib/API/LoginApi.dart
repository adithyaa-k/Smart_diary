import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/j.dart';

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
