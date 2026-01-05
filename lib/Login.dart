import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/Register.dart';

// Using consistent colors from j.dart
const Color kAccentPurple = Color(0xFF6C5CE7);
const Color kPaperBg = Color(0xFFF5F5F7);
const Color kTextDark = Color(0xFF2D2D2D);

class JournalLoginPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const JournalLoginPage({super.key, required this.onLanguageChanged});

  @override
  State<JournalLoginPage> createState() => _JournalLoginPageState();
}

class _JournalLoginPageState extends State<JournalLoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  int _currentStep = 0; // 0: Email, 1: OTP
  bool _isLoading = false;

  Future<void> _handleNext() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter your email")));
      return;
    }

    setState(() => _isLoading = true);

    if (_currentStep == 0) {
      // Send OTP
      bool success = await sendOTP(_emailController.text.trim());
      if (success) {
        setState(() {
          _currentStep = 1;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to send OTP. Please try again."),
          ),
        );
      }
    } else {
      // Verify OTP and Login
      if (_otpController.text.trim().isEmpty) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Please enter the OTP")));
        return;
      }

      await loginUser(
        email: _emailController.text.trim(),
        otp: _otpController.text.trim(),
        context: context,
        onLanguageChanged: widget.onLanguageChanged,
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperBg,
      body: Stack(
        children: [
          // Decorative background elements
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: kAccentPurple.withOpacity(0.05),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: kAccentPurple.withOpacity(0.03),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),

                  // Logo / Header Icon
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: kAccentPurple,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: kAccentPurple.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_stories_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    _currentStep == 0 ? "Welcome back" : "Verify Email",
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _currentStep == 0
                        ? "Track your journey with Smart Diary"
                        : "Enter the code sent to your email",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: kTextDark.withOpacity(0.6),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Input Fields
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _currentStep == 0
                        ? _buildInputField(
                            key: const ValueKey("email_field"),
                            controller: _emailController,
                            label: "Email Address",
                            hint: "name@example.com",
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          )
                        : _buildInputField(
                            key: const ValueKey("otp_field"),
                            controller: _otpController,
                            label: "One-Time Password",
                            hint: "Enter OTP code",
                            icon: Icons.lock_outline,
                            keyboardType: TextInputType.number,
                          ),
                  ),

                  const SizedBox(height: 32),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kAccentPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _currentStep == 0 ? "Send Code" : "Login",
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  if (_currentStep == 1) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _currentStep = 0),
                        child: Text(
                          "Change Email",
                          style: GoogleFonts.outfit(
                            color: kAccentPurple,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(
                    height: 40,
                  ), // Replaced Spacer with fixed SizedBox for scroll
                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: GoogleFonts.outfit(
                          color: kTextDark.withOpacity(0.6),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JournalRegisterPage(
                                onLanguageChanged: widget.onLanguageChanged,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          "Register",
                          style: GoogleFonts.outfit(
                            color: kAccentPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: kTextDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black.withOpacity(0.05)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.outfit(fontSize: 16, color: kTextDark),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: kAccentPurple.withOpacity(0.5)),
              hintText: hint,
              hintStyle: GoogleFonts.outfit(color: kTextDark.withOpacity(0.3)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 18,
                horizontal: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
