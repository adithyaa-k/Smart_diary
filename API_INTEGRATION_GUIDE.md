# Smart Diary - API Integration Guide & Specifications

## Critical Questions for Backend Team

This document covers 5 essential questions that must be clarified with your backend team before full API integration. Each section includes the question, why it matters, and recommended patterns.

---

## 1. Base URL and API Versioning

### Question
**"What is the Base URL and API Versioning?"**

### Why This Matters
- Your Dio HTTP client needs to know where to send requests
- API versioning prevents breaking changes when APIs evolve
- Users may deploy on different servers/environments
- Without clear versioning, frontend can break with backend updates

### Recommended Answer & Implementation

#### Backend Response:
```
Base URL: http://{server_ip}:8000/api/v1/
Example: http://192.168.1.100:8000/api/v1/

Versioning Strategy: URI-based (/api/v1/, /api/v2/)
- v1: Current version (supports endpoints listed below)
- v2: Future version (backward compatible migration)
```

#### Frontend Implementation - [lib/API/ipscreen.dart](lib/API/ipscreen.dart)

```dart
// Global config file - lib/constants/api_config.dart (NEW FILE)
// ============================================
class ApiConfig {
  static const String BASE_API_PATH = '/api/v1';
  
  // Full endpoints
  static String buildUrl(String endpoint) => '$baseurl$BASE_API_PATH$endpoint';
  
  // Endpoints
  static const String LOGIN = '/login/';
  static const String VERIFY_OTP = '/verify_otp/';
  static const String REGISTER = '/register/';
  static const String ENTRIES = '/entries/';
  static const String REMINDERS = '/reminders/';
  static const String TRANSACTIONS = '/transactions/';
  static const String PROFILE = '/profile/';
  static const String COMPLAINTS = '/complaints/';
  static const String FEEDBACK = '/feedback/';
}

// Usage in API calls:
final response = await _dio.post(
  ApiConfig.buildUrl(ApiConfig.LOGIN),
  data: {"username": email},
);

// Or shorter:
final response = await _dio.post(
  '$baseurl/api/v1/login/',
  data: {"username": email},
);
```

#### Server Configuration (IPConfigScreen)
```dart
// User enters: 192.168.1.100:8000 or http://192.168.1.100:8000
// App converts to: http://192.168.1.100:8000
// Then uses: http://192.168.1.100:8000/api/v1/login/

String normalizeBaseUrl(String input) {
  String clean = input.trim();
  
  // If no protocol, add http
  if (!clean.startsWith('http://') && !clean.startsWith('https://')) {
    clean = 'http://$clean';
  }
  
  // Remove trailing slash
  if (clean.endsWith('/')) {
    clean = clean.substring(0, clean.length - 1);
  }
  
  return clean;
}

baseurl = normalizeBaseUrl(_ipController.text);
// Result: baseurl = "http://192.168.1.100:8000"
```

#### Version Handling Example
```dart
// If backend updates to v2, handle both versions:

class ApiService {
  String getVersion() {
    // Check remote config or hardcode
    return '/api/v1'; // or '/api/v2'
  }
  
  Future<void> migrateToV2() async {
    // When v2 is available, update all endpoints
    // Test v2 compatibility first
  }
}
```

---

## 2. Auth Scheme (JWT vs. Session)

### Question
**"What is the Auth Scheme (JWT vs. Session)?"**

### Why This Matters
- Determines how you store & send authentication tokens
- JWT requires "Bearer" prefix, Sessions use cookies
- Affects token refresh strategy
- Critical for secure user authentication

### Recommended Answer & Implementation

#### Backend Response:
```
Auth Scheme: JWT (JSON Web Tokens)
Token Type: Bearer Token
Header Format: "Authorization: Bearer {access_token}"

Token Details:
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
  "expires_in": 3600,  // seconds (1 hour)
  "token_type": "Bearer",
  "user_id": 123,
  "email": "user@example.com"
}

Refresh Endpoint: POST /api/v1/token/refresh/
```

#### Frontend Implementation - Create Auth Service

```dart
// lib/services/auth_service.dart (NEW FILE)
// ================================================

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smartdiary/j.dart';

class AuthService {
  final Dio _dio = Dio();
  static const String _tokenKey = 'jwt_token';
  static const String _refreshTokenKey = 'jwt_refresh_token';
  static const String _expiryKey = 'token_expiry';
  
  final _storage = const FlutterSecureStorage();
  
  String? _accessToken;
  String? _refreshToken;
  
  /// Initialize auth on app start
  Future<void> initAuth() async {
    _accessToken = await _storage.read(key: _tokenKey);
    _refreshToken = await _storage.read(key: _refreshTokenKey);
    
    // Check if token expired
    if (_accessToken != null && _isTokenExpired()) {
      await refreshToken();
    }
  }
  
  /// Save tokens after login
  Future<void> saveTokens({
    required String accessToken,
    required String? refreshToken,
    required int expiresIn,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    
    await _storage.write(key: _tokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
    
    // Store expiry time
    final expiryTime = DateTime.now().add(Duration(seconds: expiresIn));
    await _storage.write(key: _expiryKey, value: expiryTime.toIso8601String());
  }
  
  /// Get authorization header
  Map<String, String> getAuthHeaders() {
    if (_accessToken == null) return {};
    return {'Authorization': 'Bearer $_accessToken'};
  }
  
  /// Check if token is expired
  bool _isTokenExpired() {
    // Simple check - can be improved with JWT decoding
    return _accessToken == null;
  }
  
  /// Refresh access token
  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;
    
    try {
      final response = await _dio.post(
        '$baseurl/api/v1/token/refresh/',
        data: {'refresh': _refreshToken},
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        await saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
          expiresIn: data['expires_in'] ?? 3600,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Token refresh failed: $e');
      return false;
    }
  }
  
  /// Clear tokens on logout
  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _expiryKey);
  }
  
  /// Get current access token
  String? getAccessToken() => _accessToken;
}

// Create singleton instance
final authService = AuthService();
```

#### Update Dio with Interceptor

```dart
// lib/services/dio_service.dart (NEW FILE)
// ================================================

import 'package:dio/dio.dart';
import 'package:smartdiary/services/auth_service.dart';
import 'package:smartdiary/j.dart';

class DioService {
  late Dio _dio;
  
  DioService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: '$baseurl/api/v1',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: Headers.jsonContentType,
      ),
    );
    
    // Add interceptors
    _dio.interceptors.add(AuthInterceptor());
    _dio.interceptors.add(LoggingInterceptor());
    _dio.interceptors.add(ErrorInterceptor());
  }
  
  Dio get dio => _dio;
}

// Auth Interceptor - Adds Bearer token to every request
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = authService.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 - token expired
    if (err.response?.statusCode == 401) {
      // Token expired - try to refresh
      // This is tricky in interceptor, better handled in service
    }
    handler.next(err);
  }
}

// Logging Interceptor - Log requests/responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('🔵 REQUEST: ${options.method} ${options.path}');
    print('📋 Body: ${options.data}');
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('🟢 RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('🔴 ERROR: ${err.response?.statusCode} ${err.message}');
    handler.next(err);
  }
}

// Error Interceptor - Handle common errors
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired - logout user
      authService.logout();
      // Navigate to login screen
    }
    handler.next(err);
  }
}
```

#### Update LoginApi.dart to use AuthService

```dart
// lib/API/LoginApi.dart (UPDATED)
// ================================================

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

    final response = await _dio.post(
      "$baseurl/api/v1/verify_otp/",
      data: data,
    );

    final respData = response.data;
    if (response.statusCode == 200 || response.statusCode == 201) {
      // Save tokens using AuthService
      await authService.saveTokens(
        accessToken: respData["access_token"],
        refreshToken: respData["refresh_token"],
        expiresIn: respData["expires_in"] ?? 3600,
      );
      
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  } on DioException catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("API Error: ${e.message}")));
  }
}
```

---

## 3. JSON Schemas for Dashboard

### Question
**"Can I get the JSON schemas for the Dashboard?"**

### Why This Matters
- Need sample data to build fl_chart widgets correctly
- Must know data structure for statistics/analytics
- Prevents app crashes from unexpected data format
- Allows frontend to design UI before backend is complete

### Recommended Answer & Implementation

#### Backend Response - Sample Dashboard Data

```json
// GET /api/v1/entries/statistics/
{
  "success": true,
  "data": {
    "total_entries": 45,
    "entries_this_month": 12,
    "entries_this_week": 3,
    "mood_distribution": {
      "happy": 20,
      "sad": 5,
      "angry": 3,
      "neutral": 10,
      "excited": 7
    },
    "entries_by_date": [
      {
        "date": "2026-01-12",
        "count": 2,
        "mood": "happy"
      },
      {
        "date": "2026-01-11",
        "count": 1,
        "mood": "neutral"
      }
    ],
    "trending_tags": [
      {"tag": "work", "count": 15},
      {"tag": "personal", "count": 12},
      {"tag": "health", "count": 8}
    ]
  },
  "message": "Statistics fetched successfully"
}
```

```json
// GET /api/v1/transactions/summary/?month=1&year=2026
{
  "success": true,
  "data": {
    "total_income": 50000.00,
    "total_expense": 15000.00,
    "net_balance": 35000.00,
    "income_by_category": [
      {"category": "Salary", "amount": 45000.00, "percentage": 90.0},
      {"category": "Freelance", "amount": 5000.00, "percentage": 10.0}
    ],
    "expense_by_category": [
      {"category": "Food", "amount": 5000.00, "percentage": 33.3},
      {"category": "Transport", "amount": 3000.00, "percentage": 20.0},
      {"category": "Entertainment", "amount": 4000.00, "percentage": 26.7},
      {"category": "Utilities", "amount": 3000.00, "percentage": 20.0}
    ],
    "daily_balance": [
      {"date": "2026-01-01", "amount": 1000.00},
      {"date": "2026-01-02", "amount": 1500.00},
      {"date": "2026-01-03", "amount": 2000.00}
    ]
  },
  "message": "Summary fetched successfully"
}
```

#### Frontend Implementation - Data Models

```dart
// lib/models/dashboard_models.dart (NEW FILE)
// ================================================

class DashboardStatistics {
  final int totalEntries;
  final int entriesThisMonth;
  final int entriesThisWeek;
  final Map<String, int> moodDistribution;
  final List<EntryByDate> entriesByDate;
  final List<TrendingTag> trendingTags;

  DashboardStatistics({
    required this.totalEntries,
    required this.entriesThisMonth,
    required this.entriesThisWeek,
    required this.moodDistribution,
    required this.entriesByDate,
    required this.trendingTags,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      totalEntries: json['total_entries'] ?? 0,
      entriesThisMonth: json['entries_this_month'] ?? 0,
      entriesThisWeek: json['entries_this_week'] ?? 0,
      moodDistribution: Map<String, int>.from(json['mood_distribution'] ?? {}),
      entriesByDate: (json['entries_by_date'] as List?)
              ?.map((e) => EntryByDate.fromJson(e))
              .toList() ??
          [],
      trendingTags: (json['trending_tags'] as List?)
              ?.map((e) => TrendingTag.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class EntryByDate {
  final String date;
  final int count;
  final String mood;

  EntryByDate({
    required this.date,
    required this.count,
    required this.mood,
  });

  factory EntryByDate.fromJson(Map<String, dynamic> json) {
    return EntryByDate(
      date: json['date'] ?? '',
      count: json['count'] ?? 0,
      mood: json['mood'] ?? '',
    );
  }
}

class TrendingTag {
  final String tag;
  final int count;

  TrendingTag({required this.tag, required this.count});

  factory TrendingTag.fromJson(Map<String, dynamic> json) {
    return TrendingTag(
      tag: json['tag'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class TransactionSummary {
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final List<CategoryAmount> incomeByCategory;
  final List<CategoryAmount> expenseByCategory;
  final List<DailyBalance> dailyBalance;

  TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.incomeByCategory,
    required this.expenseByCategory,
    required this.dailyBalance,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      totalIncome: (json['total_income'] ?? 0).toDouble(),
      totalExpense: (json['total_expense'] ?? 0).toDouble(),
      netBalance: (json['net_balance'] ?? 0).toDouble(),
      incomeByCategory: (json['income_by_category'] as List?)
              ?.map((e) => CategoryAmount.fromJson(e))
              .toList() ??
          [],
      expenseByCategory: (json['expense_by_category'] as List?)
              ?.map((e) => CategoryAmount.fromJson(e))
              .toList() ??
          [],
      dailyBalance: (json['daily_balance'] as List?)
              ?.map((e) => DailyBalance.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CategoryAmount {
  final String category;
  final double amount;
  final double percentage;

  CategoryAmount({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  factory CategoryAmount.fromJson(Map<String, dynamic> json) {
    return CategoryAmount(
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}

class DailyBalance {
  final String date;
  final double amount;

  DailyBalance({required this.date, required this.amount});

  factory DailyBalance.fromJson(Map<String, dynamic> json) {
    return DailyBalance(
      date: json['date'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}
```

#### Use with fl_chart

```dart
// lib/widgets/charts/mood_chart.dart (NEW FILE)
// ================================================

class MoodDistributionChart extends StatelessWidget {
  final Map<String, int> moodDistribution;

  const MoodDistributionChart({
    required this.moodDistribution,
  });

  @override
  Widget build(BuildContext context) {
    final moodColors = {
      'happy': Colors.yellow,
      'sad': Colors.blue,
      'angry': Colors.red,
      'neutral': Colors.grey,
      'excited': Colors.pink,
    };

    final sections = moodDistribution.entries
        .map((e) => PieChartSectionData(
          value: e.value.toDouble(),
          color: moodColors[e.key] ?? Colors.grey,
          title: e.key,
        ))
        .toList();

    return PieChart(
      PieChartData(sections: sections),
    );
  }
}

// lib/widgets/charts/expense_chart.dart (NEW FILE)
// ================================================

class ExpenseBarChart extends StatelessWidget {
  final List<DailyBalance> dailyBalance;

  const ExpenseBarChart({required this.dailyBalance});

  @override
  Widget build(BuildContext context) {
    final spots = dailyBalance
        .asMap()
        .entries
        .map((e) => FlSpot(
          e.key.toDouble(),
          e.value.amount,
        ))
        .toList();

    return LineChart(
      LineChartData(
        spots: spots,
        isCurved: true,
        barData: BarChartGroupData(x: 0),
      ),
    );
  }
}
```

---

## 4. Audio Upload Handling

### Question
**"How will we handle Audio Uploads?"**

### Why This Matters
- Audio files from reminders/voice entries need to be uploaded to backend
- Determines how to encode/send data (Multipart vs Base64)
- Multipart is better for large files (audio can be 100MB+)
- Affects backend storage strategy

### Recommended Answer & Implementation

#### Backend Response:
```
Audio Upload Method: Multipart Form Data
Supported Formats: .wav, .m4a, .mp3
Max File Size: 50MB per file
Endpoint: POST /api/v1/reminders/ (with audio_file field)
          POST /api/v1/entries/ (with media_files field)

Example Response:
{
  "success": true,
  "data": {
    "reminder_id": 123,
    "audio_url": "https://cdn.example.com/audio/reminder_123.wav",
    "duration": 45.5,  // seconds
    "transcribed_text": "Remember to call mom"
  }
}
```

#### Frontend Implementation - Audio Upload Service

```dart
// lib/services/audio_service.dart (NEW FILE)
// ================================================

import 'package:dio/dio.dart';
import 'package:record/record.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:smartdiary/j.dart';

class AudioService {
  final AudioRecorder _record = AudioRecorder();
  String? _recordingPath;
  
  /// Request microphone permission
  Future<bool> requestMicrophonePermission() async {
    final hasPermission = await _record.hasPermission();
    return hasPermission ?? false;
  }
  
  /// Start recording audio
  Future<bool> startRecording() async {
    try {
      if (await requestMicrophonePermission()) {
        final dir = await getApplicationDocumentsDirectory();
        _recordingPath = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';
        
        await _record.start(
          const RecordConfig(encoder: AudioEncoder.wav),
          path: _recordingPath!,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Recording error: $e');
      return false;
    }
  }
  
  /// Stop recording and return file path
  Future<String?> stopRecording() async {
    try {
      final path = await _record.stop();
      return path;
    } catch (e) {
      print('Stop recording error: $e');
      return null;
    }
  }
  
  /// Upload audio file as multipart
  Future<bool> uploadAudioToReminder({
    required String reminderId,
    required String audioFilePath,
    required String reminderText,
  }) async {
    try {
      final file = File(audioFilePath);
      
      // Create multipart form data
      final formData = FormData.fromMap({
        'reminder_id': reminderId,
        'title': reminderText,
        'audio_file': await MultipartFile.fromFile(
          audioFilePath,
          filename: 'reminder_${DateTime.now().millisecondsSinceEpoch}.wav',
        ),
      });
      
      // Upload
      final response = await Dio().post(
        '$baseurl/api/v1/reminders/',
        data: formData,
        onSendProgress: (int sent, int total) {
          print('Upload Progress: ${(sent / total * 100).toStringAsFixed(2)}%');
          // Update progress UI here
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Audio uploaded successfully');
        return true;
      }
      return false;
    } on DioException catch (e) {
      print('Upload error: ${e.message}');
      return false;
    }
  }
  
  /// Upload audio to diary entry with text
  Future<bool> uploadAudioToEntry({
    required String entryTitle,
    required String entryContent,
    required String audioFilePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'title': entryTitle,
        'content': entryContent,
        'date': DateTime.now().toIso8601String(),
        'media_files': await MultipartFile.fromFile(
          audioFilePath,
          filename: 'entry_audio_${DateTime.now().millisecondsSinceEpoch}.wav',
        ),
      });
      
      final response = await Dio().post(
        '$baseurl/api/v1/entries/',
        data: formData,
        onSendProgress: (int sent, int total) {
          print('Entry upload: ${(sent / total * 100).toStringAsFixed(2)}%');
        },
      );
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Entry upload error: $e');
      return false;
    }
  }
}

final audioService = AudioService();
```

#### Update ReminderScreen to use AudioService

```dart
// lib/newscreens.dart/reminder.dart (PARTIAL UPDATE)
// ================================================

class _ReminderScreenState extends State<ReminderScreen> {
  // ... existing code ...
  
  Future<void> _recordAudio() async {
    if (!_isRecording) {
      // Start recording
      final started = await audioService.startRecording();
      if (started) {
        setState(() => _isRecording = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recording started')),
        );
      }
    } else {
      // Stop recording
      final path = await audioService.stopRecording();
      if (path != null) {
        setState(() {
          _isRecording = false;
          _audioPath = path;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Audio saved: $path')),
        );
      }
    }
  }
  
  Future<void> _submitReminderWithAudio() async {
    if (_reminderController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter reminder text')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      // Upload with audio if available
      if (_audioPath != null) {
        final success = await audioService.uploadAudioToReminder(
          reminderId: DateTime.now().millisecondsSinceEpoch.toString(),
          audioFilePath: _audioPath!,
          reminderText: _reminderController.text,
        );
        
        if (success) {
          _reminderController.clear();
          setState(() => _audioPath = null);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reminder created with audio')),
          );
        }
      } else {
        // Submit without audio
        await _submitReminder();
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ... existing UI ...
      body: Column(
        children: [
          // ... existing fields ...
          ElevatedButton.icon(
            onPressed: _recordAudio,
            icon: Icon(_isRecording ? Icons.stop : Icons.mic),
            label: Text(_isRecording ? 'Stop Recording' : 'Start Recording'),
          ),
          if (_audioPath != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Audio recorded: $_audioPath'),
            ),
          ElevatedButton(
            onPressed: _submitReminderWithAudio,
            child: const Text('Submit Reminder'),
          ),
        ],
      ),
    );
  }
}
```

---

## 5. Success/Error Message Standard

### Question
**"How will I receive 'Success' and 'Error' messages?"**

### Why This Matters
- Need standard response format to handle in UI (Snackbars)
- Determines how to extract error messages for user display
- Affects error handling logic across app
- Ensures consistent user feedback

### Recommended Answer & Implementation

#### Backend Response Standard:

```json
SUCCESS RESPONSE:
{
  "success": true,
  "status": "success",
  "code": 200,
  "message": "Operation completed successfully",
  "data": {
    // ... actual data ...
  }
}

ERROR RESPONSE:
{
  "success": false,
  "status": "error",
  "code": 400,
  "error_code": "INVALID_EMAIL",
  "message": "Invalid email format",
  "details": {
    "field": "email",
    "reason": "Email is not valid"
  }
}

VALIDATION ERROR RESPONSE:
{
  "success": false,
  "status": "validation_error",
  "code": 400,
  "message": "Validation failed",
  "errors": {
    "email": ["Email is required", "Invalid email format"],
    "password": ["Password must be at least 8 characters"]
  }
}

NOT FOUND ERROR:
{
  "success": false,
  "status": "not_found",
  "code": 404,
  "message": "Resource not found",
  "error_code": "ENTRY_NOT_FOUND"
}

UNAUTHORIZED ERROR:
{
  "success": false,
  "status": "unauthorized",
  "code": 401,
  "message": "Authentication required",
  "error_code": "TOKEN_EXPIRED"
}
```

#### Frontend Implementation - Response Models

```dart
// lib/models/api_response.dart (NEW FILE)
// ================================================

class ApiResponse<T> {
  final bool success;
  final String status;
  final int code;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    required this.status,
    required this.code,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? dataParser,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      status: json['status'] ?? 'unknown',
      code: json['code'] ?? 0,
      message: json['message'] ?? 'Unknown error',
      data: json['data'] != null && dataParser != null
          ? dataParser(json['data'])
          : null,
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }

  String getErrorMessage() {
    if (errors != null && errors!.isNotEmpty) {
      // Format validation errors
      return errors!.entries
          .map((e) => '${e.key}: ${(e.value as List).join(", ")}')
          .join('\n');
    }
    return message;
  }

  bool isSuccess() => success;
  bool isError() => !success;
}
```

#### Create Error Handler Service

```dart
// lib/services/error_handler.dart (NEW FILE)
// ================================================

class ErrorHandler {
  /// Parse any error and return user-friendly message
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    }
    return error.toString();
  }

  static String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server timeout. Please try again.';
      case DioExceptionType.badResponse:
        return _handleBadResponse(error.response);
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.badCertificate:
        return 'SSL certificate error.';
      case DioExceptionType.connectionError:
        return 'Connection error. Check your network.';
      case DioExceptionType.unknown:
        return 'Unknown error occurred.';
    }
  }

  static String _handleBadResponse(Response? response) {
    if (response == null) return 'No response from server.';

    try {
      final data = response.data;

      // If response has our standard format
      if (data is Map<String, dynamic>) {
        final apiResponse = ApiResponse.fromJson(data, (json) => json);
        return apiResponse.getErrorMessage();
      }

      // Fallback to status code
      switch (response.statusCode) {
        case 400:
          return 'Bad request. Please check your input.';
        case 401:
          return 'Authentication failed. Please login again.';
        case 403:
          return 'You do not have permission to perform this action.';
        case 404:
          return 'Resource not found.';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return 'An error occurred (${response.statusCode})';
      }
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }
}
```

#### Show Standard Snackbars

```dart
// lib/utils/snackbar_helper.dart (NEW FILE)
// ================================================

class SnackBarHelper {
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showWarning(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
```

#### Use in API Calls

```dart
// Example: Update Reminder Screen
// lib/newscreens.dart/reminder.dart (PARTIAL)
// ================================================

Future<void> _submitReminder() async {
  try {
    setState(() => _isLoading = true);
    
    final response = await _dio.post(
      '$baseurl/api/v1/reminders/',
      data: {
        'title': _reminderController.text,
        'date': _dateController.text,
        'time': _timeController.text,
      },
    );

    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json,
    );

    if (apiResponse.isSuccess()) {
      SnackBarHelper.showSuccess(context, apiResponse.message);
      _reminderController.clear();
      _dateController.clear();
      _timeController.clear();
      
      // Refresh reminders list
      _fetchReminders();
    } else {
      SnackBarHelper.showError(context, apiResponse.getErrorMessage());
    }
  } on DioException catch (e) {
    final errorMsg = ErrorHandler.getErrorMessage(e);
    SnackBarHelper.showError(context, errorMsg);
  } finally {
    setState(() => _isLoading = false);
  }
}

Future<void> _fetchReminders() async {
  try {
    final response = await _dio.get('$baseurl/api/v1/reminders/');
    
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json,
    );

    if (apiResponse.isSuccess()) {
      // Parse reminders from data
      final reminders = apiResponse.data as List? ?? [];
      setState(() => _reminders = reminders as List<Map<String, dynamic>>);
    } else {
      SnackBarHelper.showError(context, apiResponse.message);
    }
  } on DioException catch (e) {
    final errorMsg = ErrorHandler.getErrorMessage(e);
    SnackBarHelper.showError(context, errorMsg);
  }
}
```

---

## Summary Checklist

Before starting API integration, confirm with backend team:

- [ ] **Base URL**: `http://{server_ip}:8000/api/v1/`
- [ ] **API Versioning**: URI-based (`/api/v1/`, `/api/v2/`)
- [ ] **Auth Scheme**: JWT Bearer tokens
- [ ] **Token Refresh**: `/api/v1/token/refresh/`
- [ ] **Dashboard JSON**: Sample statistics response
- [ ] **Transaction JSON**: Sample summary with categories
- [ ] **Audio Upload**: Multipart form data to `/api/v1/reminders/`
- [ ] **Response Format**: `{success, status, code, message, data, errors}`
- [ ] **Error Codes**: Standard HTTP + custom error codes
- [ ] **Validation Errors**: `{errors: {field: [messages]}}`

---

## File Structure After Implementation

```
lib/
├── services/
│   ├── auth_service.dart (NEW)
│   ├── dio_service.dart (NEW)
│   ├── audio_service.dart (NEW)
│   └── error_handler.dart (NEW)
├── models/
│   ├── api_response.dart (NEW)
│   └── dashboard_models.dart (NEW)
├── utils/
│   └── snackbar_helper.dart (NEW)
├── widgets/
│   └── charts/
│       ├── mood_chart.dart (NEW)
│       └── expense_chart.dart (NEW)
├── API/
│   └── LoginApi.dart (UPDATED)
├── newscreens.dart/
│   └── reminder.dart (UPDATED)
└── ... existing files ...
```

---

**Created**: January 12, 2026
**Version**: 1.0
