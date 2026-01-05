import 'package:flutter/material.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/newscreens.dart/daily_summary.dart';
import 'package:smartdiary/newscreens.dart/reminder.dart';

class MemoryCalendarScreen extends StatefulWidget {
  const MemoryCalendarScreen({super.key});

  @override
  State<MemoryCalendarScreen> createState() => _MemoryCalendarScreenState();
}

class _MemoryCalendarScreenState extends State<MemoryCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<Map<String, dynamic>>> entries = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchEntries();
  }

  Future<void> fetchEntries() async {
    setState(() => isLoading = true);

    try {
      final dio = Dio();
      final response = await dio.get('$baseurl/api/dailyactivities/$loginid');

      print("API RESPONSE: ${response.data}");

      Map<DateTime, List<Map<String, dynamic>>> temp = {};

      for (var item in response.data) {
        final dateString = item['Day']; // 2025-10-28
        final date = DateTime.parse(dateString);

        final normalizedDate = DateTime(date.year, date.month, date.day);

        if (temp[normalizedDate] == null) {
          temp[normalizedDate] = [];
        }
        temp[normalizedDate]!.add(item);
      }

      setState(() {
        entries = temp;
        isLoading = false;
      });
    } catch (e) {
      print("API ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _deleteEntry(dynamic entryId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Entry"),
        content: const Text("Are you sure you want to delete this entry?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("DELETE", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);
    try {
      final dio = Dio();
      final response = await dio.post(
        '$baseurl/api/deletedailyactivities/$entryId',
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Entry deleted successfully")),
        );
        fetchEntries();
      }
    } catch (e) {
      print("DELETE ERROR: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to delete entry")));
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> _getEntriesForDay(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    return entries[normalized] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Memory Calendar",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: TableCalendar(
                              firstDay: DateTime.utc(2000, 1, 1),
                              lastDay: DateTime.utc(2100, 12, 31),
                              focusedDay: _focusedDay,
                              selectedDayPredicate: (day) =>
                                  isSameDay(_selectedDay, day),
                              onDaySelected: (selectedDay, focusedDay) {
                                setState(() {
                                  _selectedDay = selectedDay;
                                  _focusedDay = focusedDay;
                                });
                              },
                              calendarFormat: CalendarFormat.month,
                              headerStyle: HeaderStyle(
                                formatButtonVisible: false,
                                titleCentered: true,
                                leftChevronIcon: _chevron(Icons.chevron_left),
                                rightChevronIcon: _chevron(Icons.chevron_right),
                              ),
                              calendarBuilders: CalendarBuilders(
                                markerBuilder: (context, date, events) {
                                  final normalized = DateTime(
                                    date.year,
                                    date.month,
                                    date.day,
                                  );
                                  if (entries.containsKey(normalized) &&
                                      entries[normalized]!.isNotEmpty) {
                                    return Positioned(
                                      bottom: 4,
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Colors.purple,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    );
                                  }
                                  return null;
                                },
                              ),
                              calendarStyle: const CalendarStyle(
                                todayDecoration: BoxDecoration(
                                  color: Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                                selectedDecoration: BoxDecoration(
                                  color: Colors.pinkAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isLoading)
                          const SliverFillRemaining(
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child: Column(
                                children: [
                                  _buildDaySummary(),
                                  const SizedBox(height: 12),
                                  _buildSummaryButton(),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                          _buildSliverEntriesList(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverEntriesList() {
    final list = _selectedDay != null ? _getEntriesForDay(_selectedDay!) : [];

    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              "No Entry Found",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = list[index];
          final desc = (item['Description'] ?? '').toString();
          final isEvent = desc.toLowerCase().contains('event');

          return Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isEvent ? Colors.blue.shade50 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isEvent ? Colors.blue.shade200 : Colors.grey.shade300,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isEvent)
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Icon(Icons.event, color: Colors.blue.shade700),
                  ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isEvent)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "EVENT",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ),
                      Text(desc, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 5),
                      Text(
                        'MOOD:  ${item['mood'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.alarm_add, color: Colors.blueAccent),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (c) => QuickReminderDialog(initialText: desc),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _deleteEntry(item['id']),
                ),
              ],
            ),
          );
        }, childCount: list.length),
      ),
    );
  }

  Widget _buildSummaryButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          if (_selectedDay != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DailySummaryScreen(date: _selectedDay!),
              ),
            );
          }
        },
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text(
          "Get AI Summary",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B48FF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _chevron(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.purple),
    );
  }

  Widget _buildDaySummary() {
    final list = _selectedDay != null ? _getEntriesForDay(_selectedDay!) : [];
    if (list.isEmpty) return const SizedBox.shrink();

    // Calculate aggregated stats
    int totalEntries = list.length;
    Map<String, int> moodCounts = {};
    for (var item in list) {
      final mood = (item['mood'] as String?)?.toLowerCase() ?? 'neutral';
      moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
    }

    String topMood = 'neutral';
    int maxCount = 0;
    moodCounts.forEach((mood, count) {
      if (count > maxCount) {
        maxCount = count;
        topMood = mood;
      }
    });

    String emoji;
    switch (topMood) {
      case 'joy':
      case 'happy':
        emoji = '😊';
        break;
      case 'sad':
        emoji = '😔';
        break;
      case 'angry':
        emoji = '😠';
        break;
      case 'excited':
        emoji = '🤩';
        break;
      case 'surprise':
        emoji = '😮';
        break;
      default:
        emoji = '😐';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem(
            "Total Entries",
            "$totalEntries",
            Icons.note_alt,
            Colors.blue,
          ),
          Container(height: 40, width: 1, color: Colors.blue.shade200),
          _summaryItem(
            "Dominant Mood",
            emoji,
            Icons.emoji_emotions,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
