// lib/newscreens.dart/feedbackpage.dart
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

    await submitFeedbackAPI(
      description: _descriptionController.text.trim(),
      rating: _rating,
      context: context,
    );

    _descriptionController.clear();
    setState(() => _rating = 0);
  }

  Widget _buildStar(int index) {
    return GestureDetector(
      onTap: () => setState(() => _rating = index + 1),
      child: Icon(
        index < _rating ? Icons.star : Icons.star_border,
        color: kWaxSealPrimary,
        size: 40,
      ),
    );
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
        title: Text(
          loc.feedback,
          style: GoogleFonts.playfairDisplay(
            color: kDarkBrownText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmall ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              _buildInputField(
                controller: _descriptionController,
                label: loc.description,
                hint: loc.enterFeedbackDescription,
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              Text(
                loc.rating,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: kDarkBrownText,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, _buildStar),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: _submitFeedback,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    color: kWaxSealPrimary,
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
                    child: Text(
                      loc.submit,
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
    _descriptionController.dispose();
    super.dispose();
  }
}
