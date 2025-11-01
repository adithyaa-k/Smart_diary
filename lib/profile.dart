// lib/newscreens.dart/profilescreen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/profileapi.dart';
import 'package:smartdiary/editprofile.dart';
import 'package:smartdiary/j.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

const Color kPaperBackground = Color(0xFFFAF7ED);
const Color kLineColor = Color(0xFFE0DCCF);
const Color kDarkBrownText = Color(0xFF4A3B30);
const Color kAccentTeal = Color(0xFF4CAF50);
const Color kWaxSealPrimary = Color(0xFF33691E);
const Color kWaxSealSecondary = Color(0xFF689F38);

class ProfileScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const ProfileScreen({super.key, required this.onLanguageChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Dio dio = Dio();
  bool isLoading = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String gender = "Male";

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => isLoading = true);
    await fetchProfileGlobally();
    _nameController.text = userNameNotifier.value;
    _emailController.text = userEmailNotifier.value;
    _phoneController.text = userPhoneNotifier.value;
    _addressController.text = userAddressNotifier.value;
    gender = userGenderNotifier.value;
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 360;

    return Scaffold(
      backgroundColor: kPaperBackground,
      appBar: AppBar(
        title: Text(
          loc.profile,
          style: GoogleFonts.playfairDisplay(
            color: kDarkBrownText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: kPaperBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: kDarkBrownText),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmall ? 16 : 20,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _buildField(loc.name, _nameController),
                    const SizedBox(height: 15),
                    _buildField(loc.email, _emailController),
                    const SizedBox(height: 15),
                    _buildField(loc.phone, _phoneController),
                    const SizedBox(height: 15),
                    _buildDropdown(loc.gender),
                    const SizedBox(height: 15),
                    _buildField(loc.address, _addressController, maxLines: 3),
                    const SizedBox(height: 40),
                    _buildSaveButton(loc),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: TextField(
            controller: controller,
            readOnly: true,
            maxLines: maxLines,
            cursorColor: kAccentTeal,
            style: GoogleFonts.openSans(color: kDarkBrownText, fontSize: 17),
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label) {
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            border: Border.all(color: kLineColor, width: 1.5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                gender,
                style: GoogleFonts.openSans(
                  color: kDarkBrownText,
                  fontSize: 17,
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: kDarkBrownText),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(AppLocalizations loc) {
    return GestureDetector(
      onTap: () async {
        final updated = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditProfileScreen(
              name: _nameController.text,
              email: _emailController.text,
              phone: _phoneController.text,
              gender: gender,
              address: _addressController.text,
              onLanguageChanged: widget.onLanguageChanged,
            ),
          ),
        );
        if (updated == true) await _loadProfile();
      },
      child: Container(
        height: 55,
        width: double.infinity,
        decoration: BoxDecoration(
          color: kWaxSealPrimary,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          loc.editProfile,
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
