// lib/newscreens.dart/cashdealinfs.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/l10n/app_localizations.dart';

class CashDealingsScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;
  const CashDealingsScreen({super.key, required this.onLanguageChanged});

  @override
  State<CashDealingsScreen> createState() => _CashDealingsScreenState();
}

class _CashDealingsScreenState extends State<CashDealingsScreen> {
  bool isIncomeSelected = true;

  final Dio _dio = Dio();

  List<dynamic> historyList = [];
  String currentBalance = "0.00";
  String _selectedFilter = "All"; // "All", "Daily", "Monthly"

  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    _fetchBalance();
    _fetchHistory();
  }

  // Fetch Current Balance
  Future<void> _fetchBalance() async {
    try {
      final response = await _dio.get("$baseurl/api/viewincome/$loginid");
      print("BALANCE RESPONSE: ${response.data}");
      setState(() {
        currentBalance = response.data["balance"].toString();
      });
    } catch (e) {
      print("BALANCE ERROR: $e");
    }
  }

  Future<void> _fetchHistory() async {
    try {
      final response = await _dio.get("$baseurl/api/histories/$loginid");
      print("HISTORY RESPONSE: ${response.data}");

      final salaryList = response.data["salary_history"] ?? [];
      final expenseList = response.data["expense_history"] ?? [];
      final activityList = response.data["activity_history"] ?? [];

      List<dynamic> mergedList = [];

      final loc = AppLocalizations.of(context)!;

      // Income (salary)
      for (var item in salaryList) {
        mergedList.add({
          "date": item["day"],
          "amount": item["amount"],
          "description": item["description"],
          "type": "income",
        });
      }

      // Expense
      for (var item in expenseList) {
        mergedList.add({
          "date": item["day"],
          "amount": item["amount"],
          "description": item["description"],
          "type": "expense",
        });
      }

      // Activity with emoji
      for (var item in activityList) {
        String moodEmoji = switch (item["mood"]) {
          "joy" => "smiling face",
          "sad" => "crying face",
          "excited" => "star-struck",
          "neutral" => "neutral face",
          "angry" => "angry face",
          _ => "slightly smiling face",
        };
        mergedList.add({
          "date": item["day"],
          "description": "${loc.moodEmoji(moodEmoji)} ${item["description"]}",
          "type": "activity",
        });
      }

      setState(() {
        historyList = mergedList;
      });
    } catch (e) {
      print("HISTORY ERROR: $e");
    }
  }

  List<dynamic> get _filteredHistory {
    if (_selectedFilter == "All") return historyList;

    return historyList.where((item) {
      if (item["date"] == null) return false;
      try {
        final date = _dateFormat.parse(item["date"]);
        if (_selectedFilter == "Daily") {
          return date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;
        } else if (_selectedFilter == "Monthly") {
          return date.year == _selectedDate.year &&
              date.month == _selectedDate.month;
        }
      } catch (e) {
        return false;
      }
      return false;
    }).toList();
  }

  Map<String, double> get _filterTotals {
    double income = 0;
    double expense = 0;
    for (var item in _filteredHistory) {
      final amt = double.tryParse(item["amount"].toString()) ?? 0;
      if (item["type"] == "income") {
        income += amt;
      } else if (item["type"] == "expense") {
        expense += amt;
      }
    }
    return {"income": income, "expense": expense};
  }

  // Add Income (Separate API)
  Future<void> _addIncome() async {
    final body = {
      "Day": _selectedDate.toIso8601String().split('T').first,
      "salary": _amountCtrl.text,
      "Description": _descCtrl.text,
      "ExpenseType": "income",
    };

    try {
      final response = await _dio.post(
        "$baseurl/api/income/$loginid",
        data: body,
      );
      print("INCOME ADD RESPONSE: ${response.data}");

      _clearForm();
      _fetchBalance();
      _fetchHistory();
    } catch (e) {
      print("INCOME ADD ERROR: $e");
    }
  }

  // Add Expense (Separate API)
  Future<void> _addExpense() async {
    final body = {
      "Day": _selectedDate.toIso8601String().split('T').first,
      "Amount": _amountCtrl.text,
      "Description": _descCtrl.text,
      "ExpenseType": "expense",
    };

    try {
      final response = await _dio.post(
        "$baseurl/api/expense/$loginid",
        data: body,
      );
      print("EXPENSE ADD RESPONSE: ${response.data}");

      _clearForm();
      _fetchBalance();
      _fetchHistory();
    } catch (e) {
      print("EXPENSE ADD ERROR: $e");
    }
  }

  // Main Add Transaction - Routes to Income or Expense
  Future<void> _addTransaction() async {
    final loc = AppLocalizations.of(context)!;
    if (_amountCtrl.text.isEmpty || _descCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.fillAllFields)));
      return;
    }

    if (isIncomeSelected) {
      await _addIncome();
    } else {
      await _addExpense();
    }
  }

  void _clearForm() {
    _amountCtrl.clear();
    _descCtrl.clear();
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          loc.cashDealings,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        // actions: [
        //   PopupMenuButton<Locale>(
        //     icon: const Icon(Icons.language, color: Colors.purple),
        //     onSelected: widget.onLanguageChanged,
        //     itemBuilder: (_) => [
        //       const PopupMenuItem(value: Locale('en'), child: Text('English')),
        //       const PopupMenuItem(value: Locale('ml'), child: Text('മലയാളം')),
        //     ],
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // BALANCE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.currentBalance,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹$currentBalance",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ADD TRANSACTION
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.addTransaction,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // TOGGLE
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => isIncomeSelected = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isIncomeSelected
                                  ? Colors.green
                                  : const Color(0xFFF5F5F7),
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(8),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              loc.income,
                              style: TextStyle(
                                color: isIncomeSelected
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => isIncomeSelected = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !isIncomeSelected
                                  ? Colors.pink
                                  : const Color(0xFFF5F5F7),
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(8),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              loc.expense,
                              style: TextStyle(
                                color: !isIncomeSelected
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // DATE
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
                            style: GoogleFonts.openSans(fontSize: 15),
                          ),
                          const Icon(Icons.calendar_today_rounded),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // AMOUNT
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: loc.amountHint,
                      filled: true,
                      fillColor: const Color(0xFFF5F5F7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // DESCRIPTION
                  TextField(
                    controller: _descCtrl,
                    decoration: InputDecoration(
                      hintText: loc.descriptionHint,
                      filled: true,
                      fillColor: const Color(0xFFF5F5F7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _addTransaction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        loc.addTransaction,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.recentHistory,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      DropdownButton<String>(
                        value: _selectedFilter,
                        underline: const SizedBox(),
                        items: ["All", "Daily", "Monthly"]
                            .map(
                              (f) => DropdownMenuItem(
                                value: f,
                                child: Text(
                                  f,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedFilter = val);
                        },
                      ),
                    ],
                  ),

                  if (_selectedFilter != "All") ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _summaryItem(
                          label: "Income",
                          amount: _filterTotals["income"]!,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 12),
                        _summaryItem(
                          label: "Expense",
                          amount: _filterTotals["expense"]!,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),

                  _filteredHistory.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(18),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            loc.noTransactions,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        )
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: _filteredHistory.length,
                          itemBuilder: (context, index) {
                            final item = _filteredHistory[index];

                            // decide right side widget content
                            Widget rightSide;
                            if (item["type"] == "income") {
                              rightSide = Text(
                                "+ ₹${item["amount"]}",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            } else if (item["type"] == "expense") {
                              rightSide = Text(
                                "- ₹${item["amount"]}",
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            } else {
                              rightSide = const SizedBox();
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item["description"] ?? "",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        item["date"] ?? "",
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  rightSide,
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem({
    required String label,
    required double amount,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: color)),
            Text(
              "₹${amount.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
