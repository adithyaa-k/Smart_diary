import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/RegisterApi.dart';

// Using consistent colors
const Color kAccentPurple = Color(0xFF6C5CE7);
const Color kPaperBg = Color(0xFFF5F5F7);
const Color kTextDark = Color(0xFF2D2D2D);

class JournalRegisterPage extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const JournalRegisterPage({super.key, required this.onLanguageChanged});

  @override
  State<JournalRegisterPage> createState() => _JournalRegisterPageState();
}

class _JournalRegisterPageState extends State<JournalRegisterPage> {
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String gender = "Male";

  Future<void> _registerUser() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in required fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    await register(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      gender: gender,
      onLanguageChanged: widget.onLanguageChanged,
      context: context,
    );

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperBg,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: kAccentPurple.withOpacity(0.04),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),

                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.05),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: kTextDark,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    "Create Account",
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),

                  Text(
                    "Start your digital legacy today",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: kTextDark.withOpacity(0.6),
                    ),
                  ),

                  const SizedBox(height: 40),

                  _buildLabel("Full Name"),
                  _buildInputField(
                    controller: _nameController,
                    hint: "Enter your full name",
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 24),

                  _buildLabel("Username"),
                  _buildInputField(
                    controller: _usernameController,
                    hint: "Choose a unique username",
                    icon: Icons.alternate_email,
                  ),

                  const SizedBox(height: 24),

                  _buildLabel("Email Address"),
                  _buildInputField(
                    controller: _emailController,
                    hint: "name@example.com",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 24),

                  _buildLabel("Phone Number"),
                  _buildInputField(
                    controller: _phoneController,
                    hint: "+1 234 567 890",
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 24),

                  _buildLabel("Gender"),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildGenderChip("Male"),
                      const SizedBox(width: 12),
                      _buildGenderChip("Female"),
                      const SizedBox(width: 12),
                      _buildGenderChip("Other"),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _buildLabel("Address"),
                  _buildInputField(
                    controller: _addressController,
                    hint: "Home or city address",
                    icon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registerUser,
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
                              "Create Account",
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account? ",
                          style: GoogleFonts.outfit(
                            color: kTextDark.withOpacity(0.6),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            "Login",
                            style: GoogleFonts.outfit(
                              color: kAccentPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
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

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: kTextDark,
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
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
    );
  }

  Widget _buildGenderChip(String value) {
    final bool isSelected = gender == value;
    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? kAccentPurple : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? kAccentPurple : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : kTextDark.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}
