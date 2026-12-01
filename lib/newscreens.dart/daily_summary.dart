import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/newscreens.dart/chatbot.dart';

class DailySummaryScreen extends StatefulWidget {
  final DateTime date;

  const DailySummaryScreen({super.key, required this.date});

  @override
  State<DailySummaryScreen> createState() => _DailySummaryScreenState();
}

class _DailySummaryScreenState extends State<DailySummaryScreen> {
  bool _isLoading = true;
  String? _summary;
  String? _rawContext;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final dio = Dio();
      final dateStr = DateFormat('yyyy-MM-dd').format(widget.date);

      final response = await dio.get(
        '$baseurl/api/daily_summary/$loginid',
        queryParameters: {'day': dateStr},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        String? backendSummary = data['summary'];
        String? rawContext = data['raw_context'];

        setState(() {
          _rawContext = rawContext;
        });

        String? aiGeneratedSummary;

        // 🤖 If we have an OpenRouter key, get a HIGHER QUALITY short summary
        if (openRouterKey.isNotEmpty &&
            rawContext != null &&
            rawContext.isNotEmpty) {
          try {
            final aiResponse = await dio
                .post(
                  'https://openrouter.ai/api/v1/chat/completions',
                  options: Options(
                    headers: {
                      "Authorization": "Bearer $openRouterKey",
                      "Content-Type": "application/json",
                    },
                  ),
                  data: {
                    "model": "google/gemini-2.0-flash-exp:free",
                    "messages": [
                      {
                        "role": "system",
                        "content":
                            "You are a professional daily journals assistant. Your goal is to write a cohesive, narrative summary of the user's day based on their entries. Mention highlights like financial gains (salary) or major events. Do NOT list the items. Write exactly one friendly paragraph (3-5 sentences) that captures the essence of their day.",
                      },
                      {
                        "role": "user",
                        "content":
                            "Summarize these entries into a story:\n$rawContext",
                      },
                    ],
                  },
                )
                .timeout(const Duration(seconds: 20));

            if (aiResponse.statusCode == 200) {
              aiGeneratedSummary =
                  aiResponse.data['choices'][0]['message']['content'];
            }
          } catch (aiError) {
            debugPrint("OpenRouter Summary failed: $aiError");
            // Fallback to backend summary on AI error
          }
        }

        // Determine the final summary
        String finalSummary =
            aiGeneratedSummary ?? backendSummary ?? "No summary available.";
        if (openRouterKey.isEmpty &&
            rawContext != null &&
            rawContext.isNotEmpty) {
          finalSummary =
              "✨ Pro Tip: Set your API Key in settings for a smarter AI paragraph!\n\n$finalSummary";
        }
        setState(() => _summary = finalSummary);
      } else {
        setState(
          () =>
              _error = "Failed to load summary. Status: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is DioException) {
        setState(() => _error = "Network Error: ${e.message}");
      } else {
        setState(() => _error = "Error: $e");
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMMM d, yyyy').format(widget.date);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily AI Summary"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Summary for $dateStr",
              style: GoogleFonts.openSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchSummary,
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _summary ?? "No summary available for this day.",
                              style: GoogleFonts.openSans(
                                fontSize: 16,
                                height: 1.6,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 16),
                            Text(
                              "Raw Entries",
                              style: GoogleFonts.openSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _rawContext ?? "No raw entries to display.",
                              style: GoogleFonts.openSans(
                                fontSize: 13,
                                height: 1.5,
                                color: Colors.blueGrey.shade700,
                              ),
                            ),
                            // We can store and show raw_context here if we want
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
