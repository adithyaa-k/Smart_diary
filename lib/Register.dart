import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/Login.dart';

const Color kPaperBackground = Color(0xFFFAF7ED);
const Color kLineColor = Color(0xFFE0DCCF);
const Color kDarkBrownText = Color(0xFF4A3B30);
const Color kAccentTeal = Color(0xFF4CAF50);
const Color kWaxSealPrimary = Color(0xFF33691E);
const Color kWaxSealSecondary = Color(0xFF689F38);
const Color kErrorRed = Color(0xFFD32F2F);

class JournalRegisterPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const JournalRegisterPage({super.key, required this.onLanguageChanged});

  @override
  State<JournalRegisterPage> createState() => _JournalRegisterPageState();
}

class _JournalRegisterPageState extends State<JournalRegisterPage> {
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  bool _isConfirmPasswordVisible = false;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String gender = "Male";
  String? _passwordMatchError;

  void _validatePasswords() {
    setState(() {
      if (_passwordController.text != _confirmPasswordController.text &&
          _confirmPasswordController.text.isNotEmpty) {
        _passwordMatchError = 'Passwords do not match';
      } else {
        _passwordMatchError = null;
      }
    });
  }

  Future<void> _registerUser() async {
    if (_passwordMatchError != null) return;
    setState(() => _isLoading = true);

    await register(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      gender: gender,
      onLanguageChanged: widget.onLanguageChanged, // PASS FROM PARENT
      context: context, // pass context here
    );

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePasswords);
    _confirmPasswordController.addListener(_validatePasswords);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_validatePasswords);
    _confirmPasswordController.removeListener(_validatePasswords);
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperBackground,
      body: CustomPaint(
        painter: LinedPaperPainter(lineColor: kLineColor),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 40.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 80,
                      color: kDarkBrownText,
                    ),
                    // SizedBox(width: 8),
                    // Icon(Icons.create, size: 28, color: kDarkBrownText),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Smart Diary',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: kDarkBrownText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your thoughts, clearly captured.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    color: kDarkBrownText.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 50),

                _buildJournalInputField(
                  label: 'Full Name',
                  hint: 'Your full name',
                  controller: _nameController,
                ),
                const SizedBox(height: 30),

                _buildJournalInputField(
                  label: 'Username',
                  hint: 'Create a username',
                  controller: _usernameController,
                ),
                const SizedBox(height: 30),

                _buildJournalInputField(
                  label: 'Address',
                  hint: 'enter your address',
                  controller: _addressController,
                ),
                const SizedBox(height: 30),

                _buildJournalInputField(
                  label: 'Phone Number',
                  hint: 'Enter phone number',
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                ),
                const SizedBox(height: 30),

                Text(
                  "Gender",
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: kDarkBrownText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildGenderOption("Male"),
                    const SizedBox(width: 20),
                    _buildGenderOption("Female"),
                    const SizedBox(width: 20),
                    _buildGenderOption("Other"),
                  ],
                ),
                const SizedBox(height: 30),

                _buildJournalInputField(
                  label: 'Email',
                  hint: 'email@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 30),

                _buildJournalPasswordInputField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: '••••••••',
                  isVisible: _isPasswordVisible,
                  onToggle: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                const SizedBox(height: 30),

                _buildJournalPasswordInputField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: '••••••••',
                  isVisible: _isConfirmPasswordVisible,
                  onToggle: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                  errorText: _passwordMatchError,
                ),
                if (_passwordMatchError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 10.0, top: 8.0),
                    child: Text(
                      _passwordMatchError!,
                      style: GoogleFonts.openSans(
                        color: kErrorRed,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 40),

                Center(
                  child: SizedBox(
                    width: 140,
                    height: 140,
                    child: GestureDetector(
                      onTap: () {
                        _registerUser();
                      },
                      child: CustomPaint(
                        painter: WaxSealPainter(
                          primaryColor: kWaxSealPrimary,
                          secondaryColor: kWaxSealSecondary,
                        ),
                        child: Center(
                          child: Text(
                            'CREATE\nACCOUNT',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.openSans(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ), //--------------------------------------------------
                //  ALREADY HAVE AN ACCOUNT? LOGIN
                //--------------------------------------------------
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: GoogleFonts.openSans(
                        color: kDarkBrownText.withOpacity(0.7),
                        fontSize: 15,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (_) =>
                        //         const JournalLoginPage(onLanguageChanged: (Locale p1) {  },), // your login screen
                        //   ),
                        // );
                      },
                      child: Text(
                        "Login",
                        style: GoogleFonts.openSans(
                          color: kDarkBrownText,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),

                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJournalInputField({
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    TextEditingController? controller,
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
          height: 50,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          decoration: BoxDecoration(
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25.0),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 17),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.openSans(
                color: kDarkBrownText.withOpacity(0.5),
                fontSize: 17,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            cursorColor: kAccentTeal,
          ),
        ),
      ],
    );
  }

  Widget _buildJournalPasswordInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool isVisible,
    required VoidCallback onToggle,
    String? errorText,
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
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25.0),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: !isVisible,
                  style: GoogleFonts.openSans(
                    color: kDarkBrownText,
                    fontSize: 17,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.openSans(
                      color: kDarkBrownText.withOpacity(0.5),
                      fontSize: 17,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  cursorColor: kAccentTeal,
                ),
              ),
              IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: kDarkBrownText.withOpacity(0.6),
                  size: 22,
                ),
                onPressed: onToggle,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenderOption(String value) {
    final bool selected = gender == value;
    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: kDarkBrownText,
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class LinedPaperPainter extends CustomPainter {
  final Color lineColor;
  LinedPaperPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    const double lineHeight = 30.0;
    for (double i = lineHeight; i < size.height; i += lineHeight) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WaxSealPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  WaxSealPainter({required this.primaryColor, required this.secondaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2.5;

    final primaryPaint = Paint()..color = primaryColor;
    canvas.drawCircle(Offset(centerX, centerY), radius, primaryPaint);

    final path = Path();
    for (int i = 0; i < 360; i += 15) {
      final angle = i * (pi / 180);
      final randRadius = radius * (0.95 + (Random().nextDouble() * 0.1));
      path.lineTo(
        centerX + randRadius * cos(angle),
        centerY + randRadius * sin(angle),
      );
    }
    path.close();
    canvas.drawPath(path, primaryPaint);

    final secondaryPaint = Paint()
      ..color = secondaryColor.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(centerX - radius * 0.4, centerY - radius * 0.3),
      radius * 0.3,
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(centerX + radius * 0.3, centerY + radius * 0.2),
      radius * 0.25,
      secondaryPaint,
    );
    canvas.drawCircle(
      Offset(centerX, centerY + radius * 0.4),
      radius * 0.2,
      secondaryPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
