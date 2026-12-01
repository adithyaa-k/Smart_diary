import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/API/profileapi.dart';
import 'package:smartdiary/newscreens.dart/calender.dart';
import 'package:smartdiary/newscreens.dart/cashdealinfs.dart';
import 'package:smartdiary/newscreens.dart/reminder.dart';
import 'package:smartdiary/newscreens.dart/chatbot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:io';
import 'package:smartdiary/profile.dart';
import 'package:smartdiary/sendcomplaint.dart';
import 'package:smartdiary/sendfeedback.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

const Color kCardBackground = Color(0xFFFFFFFF);
const Color kAccentPurple = Color(0xFF6C5CE7);
const Color kAccentGreen = Color(0xFF1ABC9C);
const Color kPink = Color(0xFFE91E63);
const Color kPaperBg = Color(0xFFF5F5F7);
const Color kTextDark = Color(0xFF2D2D2D);
const Color kSoftLine = Color(0xFFECECEC);

final Dio _dio = Dio();

class HomeScreennn extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const HomeScreennn({super.key, required this.onLanguageChanged});

  @override
  _HomeScreennnState createState() => _HomeScreennnState();
}

class _HomeScreennnState extends State<HomeScreennn> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final List<Widget> _screens = [
      HomePreviewScreen(onLanguageChanged: widget.onLanguageChanged),
      MemoryCalendarScreen(),
      CashDealingsScreen(onLanguageChanged: widget.onLanguageChanged),
      ReminderScreen(onLanguageChanged: widget.onLanguageChanged),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.appName),
        actions: [
          if (_selectedIndex == 0) ...[
            IconButton(
              icon: const Icon(Icons.people_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      onLanguageChanged: widget.onLanguageChanged,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.feedback_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FeedbackPage(
                      onLanguageChanged: widget.onLanguageChanged,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.report_problem_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ComplaintPage(
                      onLanguageChanged: widget.onLanguageChanged,
                    ),
                  ),
                );
              },
            ),
          ],
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: kAccentPurple),
            onSelected: (Locale locale) => widget.onLanguageChanged(locale),
            itemBuilder: (_) => [
              const PopupMenuItem(value: Locale('en'), child: Text('English')),
              const PopupMenuItem(value: Locale('ml'), child: Text('മലയാളം')),
            ],
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kAccentPurple,
        unselectedItemColor: Colors.black45,
        elevation: 0,
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: loc.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.book_outlined),
            label: loc.memories,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.attach_money_outlined),
            label: loc.financials,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.grid_view_outlined),
            label: loc.tools,
          ),
        ],
      ),
    );
  }
}

// Home Preview Screen (unchanged content)
class HomePreviewScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;

  const HomePreviewScreen({super.key, required this.onLanguageChanged});

  @override
  State<HomePreviewScreen> createState() => _HomePreviewScreenState();
}

class _HomePreviewScreenState extends State<HomePreviewScreen> {
  int _refreshTrigger = 0;

  @override
  void initState() {
    fetchProfileGlobally();
    super.initState();
  }

  void _refreshData() {
    if (mounted) setState(() => _refreshTrigger++);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return SafeArea(
      child: Stack(
        children: [
          Row(
            children: [
              Expanded(child: Container(color: const Color(0xFFF7F7F9))),
              Expanded(
                child: Container(
                  color: kPaperBg,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Expanded(child: Container(color: const Color(0xFFF7F7F9))),
            ],
          ),
          Center(
            child: RefreshIndicator(
              onRefresh: () async {
                await fetchProfileGlobally();
                _refreshData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 18,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: kCardBackground,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _WelcomeCard(),
                                const SizedBox(height: 14),
                                _AiDigestCard(),
                                const SizedBox(height: 18),
                                _RecentRemindersFetcher(),
                                const SizedBox(height: 18),
                                Text(
                                  loc.smartTools,
                                  style: GoogleFonts.openSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: kTextDark,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _ToolTilePurple(
                                        onRefresh: _refreshData,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(child: _ToolTileGreen()),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  loc.weeklyTracker,
                                  style: GoogleFonts.openSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: kTextDark,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _GraphDataFetcher(
                                  refreshTrigger: _refreshTrigger,
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _showNewEntryDialog(context),
                                    child: Text(
                                      loc.newEntry,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFFFF4081),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          25.0,
                                        ),
                                      ),
                                      minimumSize: Size(200, 50),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 220),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return ValueListenableBuilder<String>(
      valueListenable: userNameNotifier,
      builder: (context, name, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: kCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kSoftLine),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: kAccentPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.person_outline,
                  color: kAccentPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.welcomeBack(name),
                      style: GoogleFonts.openSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kTextDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loc.latestEntries,
                      style: GoogleFonts.openSans(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.search, color: Colors.black54),
            ],
          ),
        );
      },
    );
  }
}

class _AiDigestCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: kCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kSoftLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu_book, color: kAccentPurple),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        loc.aiDigest,
                        style: GoogleFonts.openSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: kAccentPurple,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.pink.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        loc.aiReady,
                        style: GoogleFonts.openSans(
                          fontSize: 11,
                          color: Colors.pink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  loc.aiSummary,
                  style: GoogleFonts.openSans(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTilePurple extends StatelessWidget {
  final VoidCallback? onRefresh;
  const _ToolTilePurple({this.onRefresh});
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChatBotScreen()),
        ).then((_) {
          // 🔄 Refresh home dashboard when returning from Chatbot
          if (onRefresh != null) onRefresh!();
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: kAccentPurple,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.search, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              loc.semanticSearch,
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              loc.searchDesc,
              style: GoogleFonts.openSans(color: Colors.white70, fontSize: 11),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolTileGreen extends StatelessWidget {
  const _ToolTileGreen();
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: kAccentGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.attach_money, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            loc.financialTracker,
            style: GoogleFonts.openSans(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loc.financeDesc,
            style: GoogleFonts.openSans(color: Colors.white70, fontSize: 11),
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

Widget bottomTitleWidgets(double value, TitleMeta meta) {
  const style = TextStyle(fontSize: 11, color: Colors.black54);
  final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  int index = value.toInt();
  if (index < 0 || index >= labels.length) return const SizedBox();
  return SideTitleWidget(
    meta: meta,
    child: Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(labels[index], style: style),
    ),
  );
}

void _showNewEntryDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => NewEntryDialog(rootContext: context),
  );
}

class NewEntryDialog extends StatefulWidget {
  final BuildContext rootContext;
  const NewEntryDialog({super.key, required this.rootContext});
  @override
  State<NewEntryDialog> createState() => _NewEntryDialogState();
}

class _NewEntryDialogState extends State<NewEntryDialog> {
  DateTime _selectedDate = DateTime.now();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  final TextEditingController _entryCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _showSuggestion = false;
  bool _isAnalyzing = false;
  Map<String, dynamic> _apiSuggestion = {};

  late final AudioRecorder _record;
  late stt.SpeechToText _speech;
  bool _speechEnabled = false;
  bool _isRecording = false;
  String? _audioPath;

  // Transcription language state
  String _listeningLocale = 'en-IN';

  bool get _hasContent =>
      _entryCtrl.text.trim().isNotEmpty || _audioPath != null;

  @override
  void initState() {
    super.initState();
    _record = AudioRecorder();
    _speech = stt.SpeechToText();
    _initSpeech();
    _entryCtrl.addListener(() => setState(() {}));

    // Force English locale
    _listeningLocale = 'en-IN';
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speech.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) {
        print('Speech error: $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Speech Error: ${error.errorMsg}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
    setState(() {});
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _record.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    final loc = AppLocalizations.of(context)!;
    if (_isRecording) {
      // STOP RECORDING
      // final path = await _record.stop(); // DISABLE AUDIO RECORDING
      // STOP LISTENING
      await _speech.stop();

      // if (path != null) {
      setState(() {
        _isRecording = false;
        // _audioPath = path;
      });
      // }
    } else {
      // START RECORDING
      // if (await _record.hasPermission()) { // Skip permission check for record, trust speech
      // final dir = await getTemporaryDirectory();
      // final timestamp = DateTime.now().millisecondsSinceEpoch;
      // final extension = Platform.isAndroid ? 'mp3' : 'm4a';
      // final path = '${dir.path}/voice_$timestamp.$extension';

      // await _record.start( ... ); // DISABLE AUDIO RECORDING

      // START LISTENING
      if (_speechEnabled) {
        _speech.listen(
          localeId: _listeningLocale,
          listenFor: const Duration(minutes: 1),
          pauseFor: const Duration(seconds: 10),
          cancelOnError: false,
          onResult: (result) {
            setState(() {
              _entryCtrl.text = result.recognizedWords;
            });
          },
        );
      }

      setState(() => _isRecording = true);
      // } else {
      //   ScaffoldMessenger.of(
      //     context,
      //   ).showSnackBar(SnackBar(content: Text(loc.voiceNote)));
      // }
    }
  }

  Future<void> _analyzeWithAPI() async {
    final loc = AppLocalizations.of(context)!;
    if (!_hasContent) return;

    setState(() {
      _isAnalyzing = true;
      _showSuggestion = false;
    });

    try {
      FormData formData = FormData.fromMap({
        'Day': _dateFormat.format(_selectedDate),
        'Description': _entryCtrl.text,
      });

      if (_audioPath != null) {
        formData.files.add(
          MapEntry('voice', await MultipartFile.fromFile(_audioPath!)),
        );
      }

      final response = await _dio.post(
        '$baseurl/api/dailyactivities/$loginid',
        data: formData,
      );
      print("#########,${response.data}");
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _apiSuggestion = {
            'message':
                data['message'] ??
                loc.activityAdded ??
                'Activity added successfully',
            'predicted_mood': data['predicted_mood'] ?? 'neutral',
            'transcription': data['transcription'],
          };
          _showSuggestion = true;
          // Optionally auto-fill transcription into the text area if it was empty
          if (_entryCtrl.text.isEmpty && data['transcription'] != null) {
            _entryCtrl.text = data['transcription'];
          }
        });
      }
    } on DioException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.apiError}: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _apiSuggestion = {
          'message': loc.savedLocally ?? 'Saved locally',
          'predicted_mood': 'neutral',
        };
        _showSuggestion = true;
      });
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: EdgeInsets.zero,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.newDiaryEntry,
                      style: GoogleFonts.openSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2D2D2D),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  loc.date,
                  style: GoogleFonts.openSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate.isAfter(now)
                          ? now
                          : _selectedDate,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: DateTime(now.year, now.month, now.day),
                    );
                    if (d != null) setState(() => _selectedDate = d);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dateFormat.format(_selectedDate),
                          style: GoogleFonts.openSans(
                            fontSize: 15,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                        const Icon(Icons.today, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    GestureDetector(
                      onTap: _toggleRecording,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isRecording
                              ? Colors.red.shade100
                              : const Color(0xFFF5F5F7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isRecording ? Icons.stop : Icons.mic,
                          color: _isRecording
                              ? Colors.red
                              : const Color(0xFF2D2D2D),
                        ),
                      ),
                    ),

                    // English only
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isRecording
                                ? (_speech.isListening
                                      ? "Listening..."
                                      : loc.recording)
                                : _audioPath != null
                                ? loc.voiceRecorded
                                : loc.voiceNote,
                            style: GoogleFonts.openSans(
                              fontSize: 13,
                              color: _isRecording ? Colors.red : Colors.black54,
                              fontWeight: _isRecording
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (_isRecording && _speech.isListening)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "Speak now... text will appear in the box below.",
                                style: GoogleFonts.openSans(
                                  fontSize: 11,
                                  color: Colors.blueAccent,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          if (_isAnalyzing)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "AI is analyzing your entry...",
                                style: GoogleFonts.openSans(
                                  fontSize: 11,
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Text(
                  loc.whatHappened,
                  style: GoogleFonts.openSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _entryCtrl,
                  maxLines: 4,
                  style: GoogleFonts.openSans(
                    color: const Color(0xFF2D2D2D),
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: loc.startTyping,
                    hintStyle: GoogleFonts.openSans(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                _buildActionButton(
                  label: _isAnalyzing ? loc.analyzing : loc.analyzeAI,
                  icon: _isAnalyzing
                      ? Icons.hourglass_empty
                      : Icons.auto_awesome,
                  color: const Color(0xFF4285F4),
                  onTap: _hasContent && !_isAnalyzing ? _analyzeWithAPI : null,
                ),
                const SizedBox(height: 20),

                if (_showSuggestion) ...[
                  _buildSuggestionCard(),
                  const SizedBox(height: 16),
                ],

                _buildActionButton(
                  label: loc.saveEntry,
                  icon: Icons.save,
                  color: const Color(0xFF6B48FF),
                  onTap: _hasContent
                      ? () async {
                          final text = _entryCtrl.text.trim();
                          // First, close the New Entry Dialog
                          Navigator.pop(context);
                          // Then, show the Reminder Dialog using the stable rootContext
                          _showQuickReminderDialog(widget.rootContext, text);
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: GoogleFonts.openSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: onTap == null ? Colors.grey.shade300 : color,
          foregroundColor: onTap == null ? Colors.grey.shade600 : Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildSuggestionCard() {
    final loc = AppLocalizations.of(context)!;
    final suggestion = _apiSuggestion.isNotEmpty
        ? _apiSuggestion
        : {'message': 'Activity added successfully', 'predicted_mood': 'joy'};

    final mood =
        (suggestion['predicted_mood'] as String?)?.toLowerCase() ?? 'neutral';
    final isPositive = ['joy', 'happy', 'inspired', 'relaxed'].contains(mood);

    final BgColor = isPositive
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFE0E0);
    final BorderColor = isPositive
        ? const Color(0xFF66BB6A)
        : const Color(0xFFE57373);
    final IconColor = isPositive
        ? const Color(0xFFFFD600)
        : const Color(0xFFD32F2F);
    final InnerBg = isPositive
        ? const Color(0xFFB9F6CA)
        : const Color(0xFFFFCDD2);
    final CheckColor = isPositive
        ? const Color(0xFF2E7D32)
        : const Color(0xFFD32F2F);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: IconColor),
              const SizedBox(width: 8),
              Text(
                loc.aiResult,
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            suggestion['message'] ??
                loc.activityAdded ??
                'Activity added successfully',
            style: GoogleFonts.openSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D2D2D),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: InnerBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.sentiment_satisfied, color: CheckColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    loc.predictedMood(
                      suggestion['predicted_mood'] ?? 'neutral',
                    ),
                    style: GoogleFonts.openSans(
                      fontSize: 12,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE0E0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              loc.reviewResult,
              style: GoogleFonts.openSans(
                fontSize: 12,
                color: const Color(0xFFD32F2F),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _extractDateTime(String text) {
    DateTime? date;
    TimeOfDay? time;
    final lower = text.toLowerCase();
    final now = DateTime.now();

    // 1. Detect Date
    if (lower.contains('tomorrow')) {
      date = now.add(const Duration(days: 1));
    } else if (lower.contains('tonight')) {
      date = now;
      time = const TimeOfDay(hour: 20, minute: 0); // Default to 8 PM
    } else if (lower.contains('today')) {
      date = now;
    }

    // 2. Detect "in X hours"
    final inHoursRegex = RegExp(r'in\s+(\d+)\s+hours?');
    final inHoursMatch = inHoursRegex.firstMatch(lower);
    if (inHoursMatch != null) {
      final h = int.tryParse(inHoursMatch.group(1)!) ?? 0;
      final future = now.add(Duration(hours: h));
      date = future;
      time = TimeOfDay.fromDateTime(future);
    }

    // 3. Detect "at HH:mm" or "at HH am/pm"
    // Examples: "at 5pm", "at 5:30 pm", "at 14:00"
    if (time == null) {
      final timeRegex = RegExp(r'at\s+(\d{1,2})(:(\d{2}))?\s*(am|pm)?');
      final match = timeRegex.firstMatch(lower);
      if (match != null) {
        int hour = int.tryParse(match.group(1)!) ?? 0;
        int minute = int.tryParse(match.group(3) ?? '0') ?? 0;
        String? ampm = match.group(4);

        if (ampm != null) {
          if (ampm == 'pm' && hour < 12) hour += 12;
          if (ampm == 'am' && hour == 12) hour = 0;
        }

        if (hour >= 0 && hour < 24 && minute >= 0 && minute < 60) {
          time = TimeOfDay(hour: hour, minute: minute);
          // If extracted time is earlier than now and no date specified, assume tomorrow
          if (date == null) {
            final dt = DateTime(now.year, now.month, now.day, hour, minute);
            if (dt.isBefore(now)) {
              date = now.add(const Duration(days: 1));
            } else {
              date = now;
            }
          }
        }
      }
    }

    return {'date': date, 'time': time};
  }

  void _showQuickReminderDialog(BuildContext context, String initialText) {
    final extraction = _extractDateTime(initialText);
    showDialog(
      context: context,
      builder: (c) => QuickReminderDialog(
        initialText: initialText,
        initialDate: extraction['date'],
        initialTime: extraction['time'],
      ),
    );
  }
}

class _RecentRemindersFetcher extends StatefulWidget {
  const _RecentRemindersFetcher();

  @override
  State<_RecentRemindersFetcher> createState() =>
      _RecentRemindersFetcherState();
}

class _RecentRemindersFetcherState extends State<_RecentRemindersFetcher> {
  List<Map<String, dynamic>> _upcoming = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    print("Fetching reminders for loginid: $loginid");
    if (loginid == null) {
      print("Error: loginid is null");
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await _dio.get('$baseurl/api/reminders/$loginid');
      print("Reminders API Response: ${response.data}");
      if (response.statusCode == 200) {
        final list = (response.data as List).cast<Map<String, dynamic>>();
        final now = DateTime.now();
        List<Map<String, dynamic>> parsed = [];

        for (var item in list) {
          try {
            final dStr = item['Date']?.toString();
            final tStr = item['Time']?.toString();

            if (dStr != null && tStr != null) {
              // Parse Date - Try multiple formats if needed
              DateTime? date;
              try {
                date = DateFormat('yyyy-MM-dd').parse(dStr);
              } catch (_) {
                try {
                  date = DateFormat('dd/MM/yyyy').parse(dStr);
                } catch (__) {
                  print("Failed to parse date: $dStr");
                }
              }

              if (date == null) continue;

              // Parse Time - Robust parsing
              TimeOfDay? time;
              try {
                // Try HH:mm:ss
                final parsedTime = DateFormat('HH:mm:ss').parse(tStr);
                time = TimeOfDay.fromDateTime(parsedTime);
              } catch (_) {
                try {
                  // Try h:mm a
                  final parsedTime = DateFormat.jm().parseLoose(tStr);
                  time = TimeOfDay.fromDateTime(parsedTime);
                } catch (__) {
                  try {
                    // Manual split fallback
                    final p = tStr.split(':');
                    final hour = int.parse(p[0]);
                    final minute = int.parse(p[1].split(' ')[0]);
                    time = TimeOfDay(hour: hour, minute: minute);
                  } catch (___) {
                    print("Failed to parse time: $tStr");
                  }
                }
              }

              if (time == null) continue;

              final dt = DateTime(
                date.year,
                date.month,
                date.day,
                time.hour,
                time.minute,
              );

              // Include today's reminders that haven't passed yet (with a small buffer)
              if (dt.isAfter(now.subtract(const Duration(minutes: 1)))) {
                item['_dt'] = dt;
                parsed.add(item);
              }
            }
          } catch (e) {
            print("Error parsing reminder item: $e");
          }
        }

        parsed.sort(
          (a, b) => (a['_dt'] as DateTime).compareTo(b['_dt'] as DateTime),
        );

        if (mounted) {
          print("Upcoming Reminders Count: ${parsed.length}");
          setState(() {
            _upcoming = parsed.take(3).toList();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Fetch reminders error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const SizedBox(
        height: 50,
        child: Center(child: CircularProgressIndicator()),
      );

    // Always show the container
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                color: Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Upcoming Reminders",
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: kTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "No upcoming reminders found.",
                style: GoogleFonts.openSans(fontSize: 13, color: Colors.grey),
              ),
            )
          else
            ..._upcoming.map((item) {
              final dt = item['_dt'] as DateTime;
              final isToday =
                  dt.day == DateTime.now().day &&
                  dt.month == DateTime.now().month &&
                  dt.year == DateTime.now().year;
              final dateStr = isToday
                  ? "Today"
                  : DateFormat('MMM d').format(dt);
              final timeStr = DateFormat('h:mm a').format(dt);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['Reminder'] ?? 'Untitled',
                            style: GoogleFonts.openSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "$dateStr at $timeStr",
                            style: GoogleFonts.openSans(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isToday)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          "SOON",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}

class _GraphDataFetcher extends StatefulWidget {
  final int refreshTrigger;
  const _GraphDataFetcher({Key? key, this.refreshTrigger = 0})
    : super(key: key);
  @override
  State<_GraphDataFetcher> createState() => _GraphDataFetcherState();
}

class _GraphDataFetcherState extends State<_GraphDataFetcher> {
  List<double> moodValues = [0, 0, 0, 0, 0, 0, 0];
  List<double> activityCounts = [0, 0, 0, 0, 0, 0, 0];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGraphData();
  }

  @override
  void didUpdateWidget(covariant _GraphDataFetcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _fetchGraphData();
    }
  }

  Future<void> _fetchGraphData() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final response = await _dio.get(
        '$baseurl/api/viewactivitygraph/$loginid',
      );
      print("ActivityGraph Response: ${response.data}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = response.data;

        moodValues = List.filled(7, 0.0);
        activityCounts = List.filled(7, 0.0);

        final now = DateTime.now();
        final todayWeekday = now.weekday;

        int getWeekIndex(String dateStr) {
          final date = DateTime.parse(dateStr);
          int diff = now.difference(date).inDays;
          int index = (todayWeekday - 1 - diff) % 7;
          if (index < 0) index += 7;
          return index;
        }

        if (data['mood_graph'] != null) {
          final moodSums = <String, double>{};
          final moodCounts = <String, int>{};

          for (var item in data['mood_graph']) {
            final date = item['date'] as String;
            final value = (item['mood_value'] as num?)?.toDouble() ?? 0.0;

            moodSums[date] = (moodSums[date] ?? 0) + value;
            moodCounts[date] = (moodCounts[date] ?? 0) + 1;
          }

          moodSums.forEach((date, total) {
            final count = moodCounts[date] ?? 1;
            final average = total / count;

            final index = getWeekIndex(date);
            if (index >= 0 && index < 7) {
              moodValues[index] = average;
            }
          });
        }

        // Prioritize daily_summary if available
        if (data['daily_summary'] != null) {
          final summary = data['daily_summary'];
          if (summary is Map<String, dynamic>) {
            final date = summary['date'] as String;
            final mood = (summary['predicted_mood'] as String).toLowerCase();

            final index = getWeekIndex(date);
            if (index >= 0 && index < 7) {
              double value = 3.0; // Default neutral
              if (['joy', 'happy', 'excited'].contains(mood))
                value = 5.0;
              else if (['sad', 'fear', 'angry', 'disgust'].contains(mood))
                value = 1.0;
              else if (['neutral'].contains(mood))
                value = 3.0;

              moodValues[index] = value;
            }
          } else if (summary is List) {
            for (var item in summary) {
              if (item is Map<String, dynamic>) {
                final date = item['date'] as String;
                final mood = (item['predicted_mood'] as String).toLowerCase();
                final index = getWeekIndex(date);
                if (index >= 0 && index < 7) {
                  double value = 3.0;
                  if (['joy', 'happy', 'excited'].contains(mood))
                    value = 5.0;
                  else if (['sad', 'fear', 'angry', 'disgust'].contains(mood))
                    value = 1.0;
                  else if (['neutral'].contains(mood))
                    value = 3.0;
                  moodValues[index] = value;
                }
              }
            }
          }
        }

        if (data['description_graph'] != null) {
          final counts = <String, int>{};
          for (var item in data['description_graph']) {
            final date = item['date'] as String;
            counts[date] = (counts[date] ?? 0) + 1;
          }
          counts.forEach((date, count) {
            final index = getWeekIndex(date);
            if (index >= 0 && index < 7) {
              activityCounts[index] = count.toDouble();
            }
          });
        }

        if (mounted) {
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      print('Graph API Error: $e');
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _EmojiTrackerCard(
      moodValues: moodValues,
      activityValues: activityCounts,
      isLoading: isLoading,
    );
  }
}

class _EmojiTrackerCard extends StatelessWidget {
  final List<double> moodValues;
  final List<double> activityValues;
  final bool isLoading;

  const _EmojiTrackerCard({
    required this.moodValues,
    required this.activityValues,
    required this.isLoading,
  });

  String _getEmoji(double value) {
    if (value >= 4.5) return '😍';
    if (value >= 3.5) return '😊';
    if (value >= 2.5) return '😐';
    if (value >= 1.5) return '😔';
    if (value > 0) return '😢';
    return '😶';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: kCardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kSoftLine),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: kAccentPurple),
        ),
      );
    }

    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: kCardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kSoftLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (i) {
          bool isToday = DateTime.now().weekday == (i + 1);
          return Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isToday
                        ? kAccentPurple.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getEmoji(moodValues[i]),
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  style: GoogleFonts.openSans(
                    fontSize: 10,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    color: isToday ? kAccentPurple : Colors.black45,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
