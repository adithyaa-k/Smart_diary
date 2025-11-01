// lib/newscreens.dart/complaintpage.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

const Color kPaperBackground = Color(0xFFFAF7ED);
const Color kLineColor = Color(0xFFE0DCCF);
const Color kDarkBrownText = Color(0xFF4A3B30);
const Color kAccentTeal = Color(0xFF4CAF50);
const Color kWaxSealPrimary = Color(0xFF33691E);
const Color kWaxSealSecondary = Color(0xFF689F38);

class ComplaintPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const ComplaintPage({super.key, required this.onLanguageChanged});

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final Dio _dio = Dio();

  bool isLoading = false;
  List<Map<String, dynamic>> replies = [];

  @override
  void initState() {
    super.initState();
    fetchReplies();
  }

  Future<void> fetchReplies() async {
    final loc = AppLocalizations.of(context)!;
    setState(() => isLoading = true);
    try {
      final response = await _dio.get("$baseurl/api/complaint/$loginid");
      if (response.statusCode == 200 && response.data is List) {
        setState(() {
          replies = List<Map<String, dynamic>>.from(response.data);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.noRepliesFound),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${loc.error}: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> submitComplaint() async {
    final loc = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.fillAllFields), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      final response = await _dio.post(
        "$baseurl/api/complaint/$loginid",
        data: FormData.fromMap({
          "title": _titleController.text.trim(),
          "Complaint": _descriptionController.text.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _titleController.clear();
        _descriptionController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.complaintSubmitted),
            backgroundColor: Colors.green,
          ),
        );

        fetchReplies(); // Refresh list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.submitFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${loc.error}: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 360;

    return Scaffold(
      backgroundColor: kPaperBackground,
      appBar: AppBar(
        backgroundColor: kPaperBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: kDarkBrownText),
        centerTitle: true,
        title: Text(
          loc.sendComplaint,
          style: GoogleFonts.playfairDisplay(
            color: kDarkBrownText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmall ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInputField(
                controller: _titleController,
                label: loc.complaintTitle,
                hint: loc.enterComplaintTitle,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _descriptionController,
                label: loc.description,
                hint: loc.enterComplaintDescription,
                maxLines: 4,
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: isLoading ? null : submitComplaint,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    color: isLoading ? Colors.grey : kWaxSealPrimary,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: kWaxSealSecondary.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            loc.send,
                            style: GoogleFonts.openSans(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                loc.replies,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDarkBrownText,
                ),
              ),
              const SizedBox(height: 10),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (replies.isEmpty)
                Text(
                  loc.noRepliesYet,
                  style: GoogleFonts.openSans(
                    color: kDarkBrownText.withOpacity(0.6),
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                )
              else
                ...replies.map((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        border: Border.all(color: kLineColor, width: 1.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${loc.complaint}: ${reply['Complaint'] ?? loc.noComplaintText}',
                            style: GoogleFonts.openSans(
                              color: kDarkBrownText,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${loc.reply}: ${reply['Reply'] ?? loc.yetToReceiveReply}',
                            style: GoogleFonts.openSans(
                              color: kDarkBrownText.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: kDarkBrownText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 17),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.openSans(
                color: kDarkBrownText.withOpacity(0.5),
              ),
              border: InputBorder.none,
            ),
            cursorColor: kAccentTeal,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
