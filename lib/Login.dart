import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/Register.dart';

const Color kPaperBackground = Color(0xFFFAF7ED);
const Color kLineColor = Color(0xFFE0DCCF);
const Color kDarkBrownText = Color(0xFF4A3B30);
const Color kAccentTeal = Color(0xFF4CAF50);
const Color kWaxSealPrimary = Color(0xFF33691E);
const Color kWaxSealSecondary = Color(0xFF689F38);

class JournalLoginPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const JournalLoginPage({super.key, required this.onLanguageChanged});

  @override
  State<JournalLoginPage> createState() => _JournalLoginPageState();
}

class _JournalLoginPageState extends State<JournalLoginPage> {
  bool _passwordVisible = false;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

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
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 80,
                      color: kDarkBrownText,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: kDarkBrownText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Log in to your diary',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    color: kDarkBrownText.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 60),

                _buildJournalInputField(
                  label: 'Username',
                  hint: 'Enter username',
                  controller: _usernameController,
                ),
                const SizedBox(height: 35),

                _buildJournalPasswordInputField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: '••••••••',
                  isVisible: _passwordVisible,
                  onToggle: () {
                    setState(() {
                      _passwordVisible = !_passwordVisible;
                    });
                  },
                ),
                const SizedBox(height: 50),

                Center(
                  child: SizedBox(
                    width: 140,
                    height: 140,
                    child: GestureDetector(
                      onTap: () async {
                        await loginUser(
                          username: _usernameController.text.trim(),
                          password: _passwordController.text.trim(),
                          context: context,
                          onLanguageChanged:
                              widget.onLanguageChanged, // PASS FROM PARENT
                        );
                      },
                      child: CustomPaint(
                        painter: WaxSealPainter(
                          primaryColor: kWaxSealPrimary,
                          secondaryColor: kWaxSealSecondary,
                        ),
                        child: Center(
                          child: Text(
                            'LOGIN',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.openSans(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: GoogleFonts.openSans(
                        color: kDarkBrownText.withOpacity(0.7),
                        fontSize: 15,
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
                        style: GoogleFonts.openSans(
                          color: kDarkBrownText,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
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
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25.0),
          ),
          child: TextField(
            controller: controller,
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
}

class LinedPaperPainter extends CustomPainter {
  final Color lineColor;
  LinedPaperPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    const double lineHeight = 30;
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

    final paint = Paint()..color = primaryColor;
    canvas.drawCircle(Offset(centerX, centerY), radius, paint);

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
    canvas.drawPath(path, paint);

    final secondaryPaint = Paint()..color = secondaryColor.withOpacity(0.7);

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
