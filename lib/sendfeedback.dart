import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

// Consistent colors
const Color kAccentPurple = Color(0xFF6C5CE7);
const Color kPaperBg = Color(0xFFF5F5F7);
const Color kTextDark = Color(0xFF2D2D2D);

final Dio _dio = Dio();

//---------------- FEEDBACK API FUNCTION ----------------//
Future<void> submitFeedbackAPI({
  required String description,
  required int rating,
  required BuildContext context,
}) async {
  final loc = AppLocalizations.of(context)!;
  try {
    final data = FormData.fromMap({"feedback": description, "rating": rating});

    final response = await _dio.post(
      "$baseurl/api/feedback/$loginid",
      data: data,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final message = response.data['message'] ?? loc.feedbackSubmitted;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.submitFailed), backgroundColor: Colors.red),
      );
    }
  } on DioException catch (e) {
    final message = e.response?.data['message'] ?? loc.serverError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.unexpectedError), backgroundColor: Colors.red),
    );
  }
}

//---------------- FEEDBACK PAGE UI ----------------//
class FeedbackPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const FeedbackPage({super.key, required this.onLanguageChanged});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _descriptionController = TextEditingController();
  int _rating = 0;
  bool _isSubmitting = false;

  void _submitFeedback() async {
    final loc = AppLocalizations.of(context)!;
    if (_descriptionController.text.trim().isEmpty || _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.fillAllFieldsAndRating),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await submitFeedbackAPI(
      description: _descriptionController.text.trim(),
      rating: _rating,
      context: context,
    );

    if (mounted) {
      _descriptionController.clear();
      setState(() {
        _rating = 0;
        _isSubmitting = false;
      });
    }
  }

  Widget _buildStar(int index) {
    final bool isSelected = index < _rating;
    return GestureDetector(
      onTap: () => setState(() => _rating = index + 1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Icon(
          isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isSelected ? Colors.amber : kTextDark.withOpacity(0.2),
          size: 48,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: kPaperBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextDark),
        title: Text(
          loc.feedback,
          style: GoogleFonts.outfit(
            color: kTextDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                "Share your thoughts",
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kTextDark,
                ),
              ),
              Text(
                "How can we make Smart Diary better for you?",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: kTextDark.withOpacity(0.5),
                ),
              ),

              const SizedBox(height: 48),

              Text(
                loc.rating,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextDark,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, _buildStar),
                ),
              ),

              const SizedBox(height: 40),

              Text(
                loc.description,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextDark,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withOpacity(0.04)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _descriptionController,
                  maxLines: 6,
                  style: GoogleFonts.outfit(fontSize: 16, color: kTextDark),
                  decoration: InputDecoration(
                    hintText: loc.enterFeedbackDescription,
                    hintStyle: GoogleFonts.outfit(
                      color: kTextDark.withOpacity(0.3),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ),

              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          loc.submit,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}
