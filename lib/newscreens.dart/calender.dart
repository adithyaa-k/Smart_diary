import 'package:flutter/material.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:dio/dio.dart';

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
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    children: [
                      TableCalendar(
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
                      const SizedBox(height: 16),
                      Expanded(
                        child: isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _buildEntriesList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEntriesList() {
    final list = _selectedDay != null ? _getEntriesForDay(_selectedDay!) : [];

    if (list.isEmpty) {
      return Container(
        width: double.infinity,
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
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['Description'] ?? '',
                style: const TextStyle(fontSize: 14),
              ),
              SizedBox(height: 5),
              Text(
                'MOOD:  ${item['mood'] ?? ''}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        );
      },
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
}
