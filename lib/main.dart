import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smartdiary/API/ipscreen.dart';
import 'package:smartdiary/j.dart';
import 'package:smartdiary/Login.dart';
import 'package:smartdiary/l10n/app_localizations.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en'); // ENGLISH FIRST

  void _changeLanguage(Locale locale) {
    // <-- NOW ACCEPTS Locale
    setState(() {
      _locale = locale;
    });
  }

  Widget? _initialScreen;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('login_id');
    final savedUrl = prefs.getString('baseurl');

    setState(() {
      if (savedUrl != null && savedUrl.isNotEmpty) {
        baseurl = savedUrl;
        if (id != null) {
          loginid = id;
          _initialScreen = HomeScreennn(onLanguageChanged: _changeLanguage);
        } else {
          _initialScreen = JournalLoginPage(onLanguageChanged: _changeLanguage);
        }
      } else {
        _initialScreen = IPConfigScreen(onLanguageChanged: _changeLanguage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Diary',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ml')],
      theme: ThemeData(useMaterial3: true, fontFamily: 'OpenSans'),
      home:
          _initialScreen ??
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
