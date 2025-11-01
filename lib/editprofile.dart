// lib/newscreens.dart/editprofile.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

const Color kPaperBackground = Color(0xFFFAF7ED);
const Color kLineColor = Color(0xFFE0DCCF);
const Color kDarkBrownText = Color(0xFF4A3B30);
const Color kWaxSealPrimary = Color(0xFF33691E);
const Color kWaxSealSecondary = Color(0xFF689F38);

class EditProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String address;
  final Function(Locale) onLanguageChanged;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.address,
    required this.onLanguageChanged,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late String _selectedGender;
  final Dio dio = Dio();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
    _addressController = TextEditingController(text: widget.address);
    _selectedGender = widget.gender;
  }

  Future<void> _saveProfile() async {
    final loc = AppLocalizations.of(context)!;
    setState(() => isLoading = true);
    try {
      final response = await dio.put(
        '$baseurl/api/profile/$loginid',
        data: {
          "FullName": _nameController.text,
          "Email": _emailController.text,
          "Phone": _phoneController.text,
          "Address": _addressController.text,
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.profileUpdated), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.updateFailed), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${loc.error}: $e"), backgroundColor: Colors.red),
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
        elevation: 0,
        centerTitle: true,
        backgroundColor: kPaperBackground,
        iconTheme: const IconThemeData(color: kDarkBrownText),
        title: Text(
          loc.editProfile,
          style: GoogleFonts.playfairDisplay(
            color: kDarkBrownText,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // LANGUAGE SWITCH
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: kWaxSealPrimary),
            tooltip: loc.changeLanguage,
            onSelected: (locale) => widget.onLanguageChanged(locale),
            itemBuilder: (_) => [
              const PopupMenuItem(value: Locale('en'), child: Text('English')),
              const PopupMenuItem(value: Locale('ml'), child: Text('മലയാളം')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmall ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(loc.personalDetails),
            const SizedBox(height: 15),
            _buildInputField(_nameController, loc.fullName, loc.enterName),
            const SizedBox(height: 15),
            _buildDropdownField(loc.gender, _selectedGender, [
              loc.male,
              loc.female,
              loc.other,
            ]),
            const SizedBox(height: 25),
            _buildSectionTitle(loc.contactInfo),
            const SizedBox(height: 15),
            _buildInputField(_emailController, loc.email, loc.enterEmail),
            const SizedBox(height: 15),
            _buildInputField(_phoneController, loc.phone, loc.enterPhone),
            const SizedBox(height: 25),
            _buildSectionTitle(loc.address),
            const SizedBox(height: 15),
            _buildInputField(_addressController, loc.address, loc.enterAddress, maxLines: 3),
            const SizedBox(height: 40),
            Center(
              child: GestureDetector(
                onTap: isLoading ? null : _saveProfile,
                child: Container(
                  width: 180,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isLoading ? Colors.grey : kWaxSealPrimary,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: kWaxSealSecondary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: kWaxSealSecondary.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(
                            loc.save,
                            style: GoogleFonts.openSans(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: kDarkBrownText,
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: kLineColor, width: 1.3),
        color: Colors.white.withOpacity(0.3),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 16.5),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.openSans(color: kDarkBrownText.withOpacity(0.8)),
          hintText: hint,
          hintStyle: GoogleFonts.openSans(color: kDarkBrownText.withOpacity(0.5)),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: kLineColor, width: 1.3),
        color: Colors.white.withOpacity(0.3),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value.isNotEmpty ? value : "-",
            style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 16),
          ),
          const Icon(Icons.lock_outline, color: kDarkBrownText, size: 18),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}