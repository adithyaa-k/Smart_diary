// lib/API/RegisterApi.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smartdiary/Login.dart';

final Dio _dio = Dio();
String baseurl = "";

Future<void> register({
  required String username,
  required String email,
  required String password,
  required String phone,
  required String address,
  required String gender,
  required String name,
  required BuildContext context,
  required Function(Locale) onLanguageChanged, // ADD THIS
}) async {
  try {
    final data = FormData.fromMap({
      "Username": email,
      "FullName": name,
      "Email": email,
      "Password": password,
      "Phone": phone,
      "Address": address,
      "Gender": gender,
    });

    final response = await _dio.post(
      "$baseurl/api/usereg/",
      data: data,
      options: Options(contentType: "multipart/form-data"),
    );

    print(response.data);

    String message = "Registration failed";

    if (response.statusCode == 200 || response.statusCode == 201) {
      final respData = response.data;

      // Navigate with onLanguageChanged
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              JournalLoginPage(onLanguageChanged: onLanguageChanged),
        ),
      );

      if (respData is Map<String, dynamic>) {
        message = respData['message'] ?? "Registered successfully";
      } else if (respData is List &&
          respData.isNotEmpty &&
          respData[0] is Map) {
        message = respData[0]['message'] ?? "Registered successfully";
      } else if (respData is String) {
        message = respData;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    } else {
      // Handle error
      final respData = response.data;
      if (respData is Map<String, dynamic>) {
        message = respData['message'] ?? "Registration failed";
      } else if (respData is List &&
          respData.isNotEmpty &&
          respData[0] is Map) {
        message = respData[0]['message'] ?? "Registration failed";
      } else if (respData is String) {
        message = respData;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  } on DioException catch (e) {
    String msg = "API error";
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      msg = data['message'] ?? msg;
    } else if (data is List && data.isNotEmpty && data[0] is Map) {
      msg = data[0]['message'] ?? msg;
    } else if (data is String) {
      msg = data;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Unexpected error: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}
