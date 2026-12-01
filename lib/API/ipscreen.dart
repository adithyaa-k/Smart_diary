// lib/API/ipscreen.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/Login.dart';
import 'package:smartdiary/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IPConfigScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const IPConfigScreen({super.key, required this.onLanguageChanged});

  @override
  _IPConfigScreenState createState() => _IPConfigScreenState();
}

class _IPConfigScreenState extends State<IPConfigScreen> {
  final TextEditingController _ipController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ipController.text = baseurl;
  }

  Future<void> _saveIP() async {
    final loc = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final input = _ipController.text.trim();
    final newUrl = input.startsWith('http') ? input : 'http://$input';

    try {
      final dio = Dio();
      await dio.get(newUrl).timeout(const Duration(seconds: 5));

      baseurl = newUrl;

      // Persistence: Save baseurl to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('baseurl', newUrl);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.ipSaved), backgroundColor: Colors.green),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              JournalLoginPage(onLanguageChanged: widget.onLanguageChanged),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.cannotConnect(newUrl)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.setServerIP),
        backgroundColor: const Color(0xFF6B48FF),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: Colors.white),
            onSelected: widget.onLanguageChanged,
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('en'), child: Text('English')),
              PopupMenuItem(value: Locale('ml'), child: Text('മലയാളം')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.enterIPAddress,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _ipController,
                        decoration: InputDecoration(
                          labelText: loc.ipExample,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value?.trim().isEmpty == true ? loc.enterIP : null,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveIP,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B48FF),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                loc.saveAndTest,
                                style: const TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${loc.current}: $baseurl',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }
}
