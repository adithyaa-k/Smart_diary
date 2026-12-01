// lib/newscreens.dart/reminderscreen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';
import 'package:smartdiary/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:io';

final Dio _dio = Dio();
final FlutterLocalNotificationsPlugin _notifications =
    FlutterLocalNotificationsPlugin();

class ReminderScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const ReminderScreen({super.key, required this.onLanguageChanged});

  @override
  _ReminderScreenState createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final TextEditingController _reminderController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isLoading = false;

  // Voice & Transcription state
  late final AudioRecorder _record;
  late stt.SpeechToText _speech;
  bool _speechEnabled = false;
  bool _isRecording = false;
  String? _audioPath;
  String _listeningLocale = 'en-IN';

  List<Map<String, dynamic>> _reminders = [];
  bool _fetching = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = now;
    _selectedTime = TimeOfDay.now();
    _dateController.text = DateFormat('dd/MM/yyyy').format(now);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _timeController.text = _selectedTime!.format(context);
    });
    _requestPermissions();
    _initNotifications().then((_) => _fetchReminders());

    _record = AudioRecorder();
    _speech = stt.SpeechToText();
    _initSpeech();

    // Initialize listening locale based on app locale
    // Force English locale
    _listeningLocale = 'en-IN';
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speech.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) => print('Speech error: $error'),
    );
    if (mounted) setState(() {});
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _record.stop();
      await _speech.stop();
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
        final path = '${dir.path}/reminder_voice_$timestamp.$extension';

        await _record.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            bitRate: 256000,
            sampleRate: 48000,
            numChannels: 1,
          ),
          path: path,
        );

        if (_speechEnabled) {
          _speech.listen(
            localeId: _listeningLocale,
            onResult: (result) {
              setState(() {
                _reminderController.text = result.recognizedWords;
              });
            },
          );
        }
        setState(() => _isRecording = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Voice permission denied')),
        );
      }
    }
  }

  Future<void> _requestPermissions() async {
    if (await Permission.scheduleExactAlarm.isDenied)
      await Permission.scheduleExactAlarm.request();
    if (await Permission.notification.isDenied)
      await Permission.notification.request();
  }

  String _detectTimeZoneName(DateTime now) {
    final offsetHours = now.timeZoneOffset.inHours;
    final offsetMinutes = now.timeZoneOffset.inMinutes.abs() % 60;
    final knownZones = {
      '5,30': 'Asia/Kolkata',
      '8,0': 'Asia/Shanghai',
      '1,0': 'Europe/Paris',
      '0,0': 'Europe/London',
      '-5,0': 'America/New_York',
      '-8,0': 'America/Los_Angeles',
      '9,0': 'Asia/Tokyo',
      '3,0': 'Europe/Moscow',
      '11,0': 'Australia/Sydney',
      '10,0': 'Australia/Melbourne',
      '3,30': 'Asia/Tehran',
      '6,0': 'Asia/Dhaka',
      '7,0': 'Asia/Jakarta',
    };
    final key = '$offsetHours,$offsetMinutes';
    final zone = knownZones[key];
    if (zone != null) return zone;
    if (offsetHours == 5 && offsetMinutes == 30) return 'Asia/Kolkata';
    if (offsetHours == 8) return 'Asia/Shanghai';
    if (offsetHours == -5) return 'America/New_York';
    if (offsetHours == 0) return 'Europe/London';
    return 'UTC';
  }

  Future<void> _initNotifications() async {
    tz_data.initializeTimeZones();
    final now = DateTime.now();
    final timeZoneName = _detectTimeZoneName(now);
    tz.setLocalLocation(tz.getLocation(timeZoneName));
    print('TIMEZONE SET: $timeZoneName');

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.actionId == 'ok_action')
          print('OK TAPPED → SOUND STOPPED');
      },
    );

    const channel = AndroidNotificationChannel(
      'reminder_channel_v2',
      'Reminders',
      description: 'Daily reminder notifications',
      importance: Importance.max,
      playSound: true,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(channel);
    print('Notifications initialized');
  }

  Future<void> _pickDate() async {
    final loc = AppLocalizations.of(context)!;
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6B48FF)),
        ),
        child: child!,
      ),
      locale: Locale(loc.localeName),
    );
    if (selected != null) {
      setState(() {
        _selectedDate = selected;
        _dateController.text = DateFormat(
          'dd/MM/yyyy',
          loc.localeName,
        ).format(selected);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6B48FF)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  Future<void> _addReminder() async {
    final loc = AppLocalizations.of(context)!;
    final title = _reminderController.text.trim();
    if (title.isEmpty || _selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.fillAllFields)));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      final timeStr = _selectedTime!.format(context);
      final response = await _dio.post(
        '$baseurl/api/reminders/$loginid',
        data: {
          'Reminder': title,
          'Date': dateStr,
          'Time': timeStr,
          'status': 'pending',
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.reminderAdded),
            backgroundColor: Colors.green,
          ),
        );
        _reminderController.clear();
        _fetchReminders();
      }
    } on DioException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.response?.data?['message'] ?? loc.failed),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchReminders() async {
    setState(() => _fetching = true);
    try {
      final response = await _dio.get('$baseurl/api/reminders/$loginid');
      if (response.statusCode == 200) {
        final list = (response.data as List).cast<Map<String, dynamic>>();
        await _notifications.cancelAll();
        setState(() => _reminders = list);
        for (var r in list) await _scheduleNotification(r);
      }
    } catch (e) {
      print('Fetch error: $e');
    } finally {
      setState(() => _fetching = false);
    }
  }

  TimeOfDay _parseTimeOfDay(String time) {
    try {
      return TimeOfDay.fromDateTime(
        DateFormat('HH:mm:ss').parseStrict(time.trim()),
      );
    } catch (e) {
      try {
        return TimeOfDay.fromDateTime(DateFormat.jm().parseLoose(time.trim()));
      } catch (_) {
        final parts = time.trim().split(':');
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1].split(' ')[0]) ?? 0;
        return TimeOfDay(hour: h, minute: m);
      }
    }
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now))
      scheduled = scheduled.add(const Duration(days: 1));
    return scheduled;
  }

  Future<void> _scheduleNotification(Map<String, dynamic> reminder) async {
    final title = reminder['Reminder']?.toString() ?? 'Reminder';
    final timeStr = reminder['Time']?.toString();
    if (timeStr == null) return;
    final timeOfDay = _parseTimeOfDay(timeStr);
    final id =
        (reminder['id'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch;

    const android = AndroidNotificationDetails(
      'reminder_channel',
      'Reminders',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('custom_reminder'),
      playSound: true,
      enableVibration: true,
      showWhen: true,
      actions: [
        AndroidNotificationAction(
          'ok_action',
          'OK',
          cancelNotification: true,
          showsUserInterface: true,
        ),
      ],
    );
    const platform = NotificationDetails(android: android);
    final scheduledDate = _nextInstanceOfTime(timeOfDay);

    try {
      await _notifications.zonedSchedule(
        id,
        title,
        'Time to: $title',
        scheduledDate,
        platform,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      print('SCHEDULED: "$title" at ${scheduledDate.toLocal()} (ID: $id)');
    } catch (e) {
      print('FAILED: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ADD REMINDER CARD
              Card(
                color: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // RESPONSIVE TITLE WITH WRAP
                      Row(
                        children: [
                          const Icon(Icons.event_note, color: Colors.purple),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              loc.remindersAndTools,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 18 : 20,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromRGBO(
                                  29,
                                  27,
                                  32,
                                  1.0,
                                ), // #1D1B20
                                height: 1.4, // LINE HEIGHT 1.4x
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _reminderController,
                        decoration: InputDecoration(
                          labelText: loc.reminder,
                          prefixIcon: IconButton(
                            icon: Icon(
                              _isRecording ? Icons.stop : Icons.mic,
                              color: _isRecording ? Colors.red : Colors.purple,
                            ),
                            onPressed: _toggleRecording,
                          ),
                          suffixIcon: null,
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                      if (_isRecording)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, left: 4),
                          child: Text(
                            "Listening (${_listeningLocale.split('-')[0].toUpperCase()})...",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: InputDecoration(
                          labelText: loc.date,
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            size: 20,
                          ),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _timeController,
                        readOnly: true,
                        onTap: _pickTime,
                        decoration: InputDecoration(
                          labelText: loc.time,
                          suffixIcon: const Icon(Icons.access_time, size: 20),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _addReminder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B48FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  loc.addReminder,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ACTIVE REMINDERS CARD
              Card(
                color: Colors.grey[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.activeReminders,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 15 : 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _fetching
                          ? const Center(child: CircularProgressIndicator())
                          : _reminders.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                loc.noReminders,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _reminders.length,
                              itemBuilder: (c, i) {
                                final r = _reminders[i];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.alarm,
                                      color: Colors.purple,
                                      size: 20,
                                    ),
                                    title: Text(
                                      r['Reminder'] ?? loc.untitled,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      '${r['Date']} ${r['Time']}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    dense: true,
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: const Color(0xFF6B48FF),
      //   onPressed: () {
      //     final newLocale = loc.localeName == 'en'
      //         ? const Locale('ml')
      //         : const Locale('en');
      //     widget.onLanguageChanged(newLocale);
      //   },
      //   child: const Icon(Icons.language, color: Colors.white),
      // ),
    );
  }

  @override
  void dispose() {
    _reminderController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _record.dispose();
    super.dispose();
  }
}

class QuickReminderDialog extends StatefulWidget {
  final String initialText;
  final DateTime? initialDate;
  final TimeOfDay? initialTime;

  const QuickReminderDialog({
    super.key,
    required this.initialText,
    this.initialDate,
    this.initialTime,
  });

  @override
  State<QuickReminderDialog> createState() => _QuickReminderDialogState();
}

class _QuickReminderDialogState extends State<QuickReminderDialog> {
  late TextEditingController _textCtrl;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.initialText);
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate!;
    }
    if (widget.initialTime != null) {
      _selectedTime = widget.initialTime!;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveReminder() async {
    setState(() => _isLoading = true);
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final now = DateTime.now();
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      final timeStr = DateFormat('HH:mm:ss').format(dt);

      final dio = Dio();
      await dio.post(
        '$baseurl/api/reminders/$loginid',
        data: {
          'Reminder': _textCtrl.text.trim(),
          'Date': dateStr,
          'Time': timeStr,
          'status': 'pending',
        },
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Reminder set successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        print("Set Reminder Error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to set reminder"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Set Reminder"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Set a date and time if you'd like to be reminded about this later.",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textCtrl,
              decoration: const InputDecoration(
                labelText: "Reminder Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Quick picks
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text("In 1 hour"),
                  onPressed: () {
                    final now = DateTime.now();
                    final future = now.add(const Duration(hours: 1));
                    setState(() {
                      _selectedDate = future;
                      _selectedTime = TimeOfDay.fromDateTime(future);
                    });
                  },
                ),
                ActionChip(
                  label: const Text("In 3 hours"),
                  onPressed: () {
                    final now = DateTime.now();
                    final future = now.add(const Duration(hours: 3));
                    setState(() {
                      _selectedDate = future;
                      _selectedTime = TimeOfDay.fromDateTime(future);
                    });
                  },
                ),
                ActionChip(
                  label: const Text("Tomorrow"),
                  onPressed: () {
                    final tomorrow = DateTime.now().add(
                      const Duration(days: 1),
                    );
                    setState(() {
                      _selectedDate = tomorrow;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                "Date: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}",
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _selectedDate = d);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text("Time: ${_selectedTime.format(context)}"),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (t != null) setState(() => _selectedTime = t);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("NO REMINDER"),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveReminder,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text("SAVE"),
        ),
      ],
    );
  }
}
