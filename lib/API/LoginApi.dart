import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/j.dart';

final Dio _dio = Dio();
int? loginid;

/// Login API
Future<void> loginUser({
  required String username,
  required String password,
  required BuildContext context,
  required Function(Locale) onLanguageChanged, // REQUIRED
}) async {
  try {
    final data = FormData.fromMap({"username": username, "password": password});

    final response = await _dio.post(
      "$baseurl/api/login/", // replace with your actual endpoint
      data: data,
      options: Options(contentType: "multipart/form-data"),
    );
    print(response.data);

    String message = "Login failed";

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
      if (respData is Map<String, dynamic>) {
        message = respData['message'] ?? "Login successful";
        // You can also save token or user data here
      } else if (respData is List &&
          respData.isNotEmpty &&
          respData[0] is Map) {
        message = respData[0]['message'] ?? "Login successful";
      } else if (respData is String) {
        message = respData;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } else {
      if (respData is Map<String, dynamic>) {
        message = respData['message'] ?? "Login failed";
      } else if (respData is List &&
          respData.isNotEmpty &&
          respData[0] is Map) {
        message = respData[0]['message'] ?? "Login failed";
      } else if (respData is String) {
        message = respData;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Unexpected error: $e")));
  }
}
