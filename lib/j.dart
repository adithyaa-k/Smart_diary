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
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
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

// Main Screen to handle navigation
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
  @override
  void initState() {
    fetchProfileGlobally();
    super.initState();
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
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      AppBar(
                        actions: [
                          IconButton(
                            icon: Icon(Icons.people),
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
                            icon: Icon(Icons.feedback_outlined),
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
                            icon: Icon(Icons.report_problem_outlined),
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
                        title: Text(
                          loc.appName,
                          style: TextStyle(
                            fontFamily: GoogleFonts.openSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: kTextDark,
                            ).fontFamily,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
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
                                children: const [
                                  Expanded(child: _ToolTilePurple()),
                                  SizedBox(width: 12),
                                  Expanded(child: _ToolTileGreen()),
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
                              const _GraphDataFetcher(),
                              const SizedBox(height: 16),
                              Center(
                                child: ElevatedButton(
                                  onPressed: () => _showNewEntryDialog(context),
                                  child: Text(
                                    loc.newEntry,
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFFFF4081),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25.0),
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
                    Text(
                      loc.aiDigest,
                      style: GoogleFonts.openSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: kAccentPurple,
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
  const _ToolTilePurple();
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Container(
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

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label == 'Mood' ? loc.mood : loc.entries,
          style: GoogleFonts.openSans(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

void _showNewEntryDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const NewEntryDialog(),
  );
}

class NewEntryDialog extends StatefulWidget {
  const NewEntryDialog({super.key});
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
  bool _isRecording = false;
  String? _audioPath;

  bool get _hasContent =>
      _entryCtrl.text.trim().isNotEmpty || _audioPath != null;

  @override
  void initState() {
    super.initState();
    _record = AudioRecorder();
    _entryCtrl.addListener(() => setState(() {}));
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
      final path = await _record.stop();
      if (path != null) {
        setState(() {
          _isRecording = false;
          _audioPath = path;
        });
      }
    } else {
      if (await _record.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final extension = Platform.isAndroid ? 'mp3' : 'm4a';
        final path = '${dir.path}/voice_$timestamp.$extension';

        await _record.start(
          RecordConfig(
            encoder: Platform.isAndroid ? AudioEncoder.wav : AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: path,
        );
        setState(() => _isRecording = true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(loc.voiceNote)));
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: '',
      cancelText: 'CANCEL',
      confirmText: 'OK',
      builder: (context, child) {
        final themed = Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6B48FF),
              onPrimary: Colors.white,
              surface: Color(0xFFF5F5F7),
              onSurface: Color(0xFF2D2D2D),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF6B48FF),
              ),
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => Navigator.pop(context),
                    color: const Color(0xFF6B48FF),
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_selectedDate),
                    style: GoogleFonts.openSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: double.infinity),
              child: themed,
            ),
          ],
        );
      },
    );
    if (picked != null && picked != _selectedDate)
      setState(() => _selectedDate = picked);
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
      print(response.data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _apiSuggestion = {
            'message':
                data['message'] ??
                loc.activityAdded ??
                'Activity added successfully',
            'predicted_mood': data['predicted_mood'] ?? 'neutral',
          };
          _showSuggestion = true;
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
                GestureDetector(
                  onTap: () => _pickDate(context),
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
                        const Icon(Icons.keyboard_arrow_down),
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isRecording
                            ? loc.recording
                            : _audioPath != null
                            ? loc.voiceRecorded
                            : loc.voiceNote,
                        style: GoogleFonts.openSans(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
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
                      ? () {
                          Navigator.pop(context);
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
}

class _GraphDataFetcher extends StatefulWidget {
  const _GraphDataFetcher({Key? key}) : super(key: key);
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

  Future<void> _fetchGraphData() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final response = await _dio.get(
        '$baseurl/api/viewactivitygraph/$loginid',
      );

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
          for (var item in data['mood_graph']) {
            final date = item['date'] as String;
            final value = (item['mood_value'] as num?)?.toDouble() ?? 0.0;
            final index = getWeekIndex(date);
            if (index >= 0 && index < 7) {
              moodValues[index] = value;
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
    return _TrackerCardWithData(
      moodValues: moodValues,
      activityValues: activityCounts,
      isLoading: isLoading,
    );
  }
}

class _TrackerCardWithData extends StatelessWidget {
  final List<double> moodValues;
  final List<double> activityValues;
  final bool isLoading;

  const _TrackerCardWithData({
    required this.moodValues,
    required this.activityValues,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        height: 160,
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
      height: 160,
      decoration: BoxDecoration(
        color: kCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kSoftLine),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        children: [
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: 8,
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= labels.length)
                          return const SizedBox();
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            labels[index],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(7, (i) {
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 6,
                    barRods: [
                      BarChartRodData(
                        toY: moodValues[i],
                        width: 8,
                        color: kPink,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: activityValues[i],
                        width: 8,
                        color: Colors.lightBlueAccent,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: kPink, label: 'Mood'),
              SizedBox(width: 12),
              _LegendDot(color: Colors.lightBlueAccent, label: 'Entries'),
            ],
          ),
        ],
      ),
    );
  }
}
