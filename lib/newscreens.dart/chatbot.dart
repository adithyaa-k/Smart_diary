// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
// import 'package:smartdiary/API/LoginApi.dart';
// import 'package:smartdiary/API/RegisterApi.dart';
// import 'package:smartdiary/j.dart';

// class ChatBotScreen extends StatefulWidget {
//   const ChatBotScreen({super.key});

//   @override
//   State<ChatBotScreen> createState() => _ChatBotScreenState();
// }

// class _ChatBotScreenState extends State<ChatBotScreen> {
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final List<Map<String, dynamic>> _messages = [];
//   bool _isLoading = false;
//   final Dio _dio = Dio();
//   String _userContext = "";

//   @override
//   void initState() {
//     super.initState();
//     _loadApiKey(); // Load saved key
//     _messages.add({
//       "role": "ai",
//       "text":
//           "Welcome! ${openRouterKey.isEmpty ? 'Please tap the ⚙️ icon to set your API Key.' : ''}",
//     });
//     _fetchUserContext();
//   }

//   // Load API key from SharedPreferences
//   // Load API key from SharedPreferences, but prefer the one in RegisterApi if it's the user's key
//   Future<void> _loadApiKey() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedKey = prefs.getString('openRouterKey');

//     // Check if the current global key (from RegisterApi) is the specific user key
//     // This allows the user to paste their key in code and have it take effect immediately
//     if (openRouterKey.startsWith("sk-or-v1-") && openRouterKey.length > 50) {
//       // We have a valid-looking key from code. Let's ensure prefs matches it.
//       if (savedKey != openRouterKey) {
//         await prefs.setString('openRouterKey', openRouterKey);
//         debugPrint("Updated SharedPreferences with key from code.");
//       }
//       // Do NOT overwrite openRouterKey with savedKey (which might be old)
//       return;
//     }

//     if (savedKey != null && savedKey.isNotEmpty) {
//       setState(() {
//         openRouterKey = savedKey;
//       });
//     }
//   }

//   void _showKeyDialog() {
//     final controller = TextEditingController(text: openRouterKey);
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Set OpenRouter API Key"),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(
//             hintText: "sk-or-v1-...",
//             helperText: "Get yours at openrouter.ai",
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final newKey = controller.text.trim();
//               setState(() {
//                 openRouterKey = newKey;
//               });

//               // Save to SharedPreferences
//               final prefs = await SharedPreferences.getInstance();
//               await prefs.setString('openRouterKey', newKey);

//               Navigator.pop(context);
//               if (openRouterKey.isNotEmpty) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("API Key updated & saved!")),
//                 );
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _fetchUserContext() async {
//     // 1. Guard against null loginid
//     if (loginid == null) {
//       setState(() {
//         _userContext = "User not logged in. Diaries unavailable.";
//       });
//       // Optionally try to reload from prefs again as a fallback
//       final prefs = await SharedPreferences.getInstance();
//       final id = prefs.getInt('login_id');
//       if (id != null) {
//         loginid = id;
//         // Retry fetch
//         _fetchUserContext();
//         return;
//       } else {
//         debugPrint("Login ID is null. Cannot fetch context.");
//         return;
//       }
//     }

//     try {
//       final response = await _dio.get('$baseurl/api/histories/$loginid');
//       if (response.statusCode == 200) {
//         final data = response.data;
//         StringBuffer context = StringBuffer();

//         if (data['activity_history'] != null &&
//             data['activity_history'] is List) {
//           context.writeln("Entries/Activities:");
//           // INCREASED CONTEXT LIMIT TO 100
//           for (var item in (data['activity_history'] as List).take(100)) {
//             context.writeln("- ${item['day']}: ${item['description']}");
//           }
//         }

//         if (data['salary_history'] != null && data['salary_history'] is List) {
//           context.writeln("\nIncome/Salary History:");
//           // INCREASED CONTEXT LIMIT TO 100
//           for (var item in (data['salary_history'] as List).take(100)) {
//             context.writeln(
//               "- ${item['day']}: ₹${item['amount']} (${item['description']})",
//             );
//           }
//         }

//         if (data['expense_history'] != null &&
//             data['expense_history'] is List) {
//           context.writeln("\nExpense History:");
//           // INCREASED CONTEXT LIMIT TO 100
//           for (var item in (data['expense_history'] as List).take(100)) {
//             context.writeln(
//               "- ${item['day']}: ₹${item['amount']} (${item['description']})",
//             );
//           }
//         }

//         setState(() {
//           _userContext = context.toString();
//         });
//       }
//     } catch (e) {
//       debugPrint("Context fetch failed: $e");
//       // Fail silently to avoid confusing the user or the bot with error messages.
//       // The bot will simply answer without context.
//       setState(() {
//         _userContext = "";
//       });
//     }
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   Future<void> _sendMessage() async {
//     final text = _messageController.text.trim();
//     if (text.isEmpty) return;

//     if (openRouterKey.isEmpty) {
//       _showKeyDialog();
//       return;
//     }

//     setState(() {
//       _messages.add({"role": "user", "text": text});
//       _messageController.clear();
//       _isLoading = true;
//     });
//     _scrollToBottom();

//     try {
//       final response = await _dio
//           .post(
//             'https://openrouter.ai/api/v1/chat/completions',
//             options: Options(
//               headers: {
//                 "Authorization": "Bearer $openRouterKey",
//                 "Content-Type": "application/json",

//                 // 🔴 REQUIRED BY OPENROUTER
//                 "HTTP-Referer": "https://smartdiary.app", // any valid URL
//                 "X-Title": "Smart Diary Flutter App",
//               },
//               validateStatus: (_) => true,
//             ),
//             data: {
//               "model": "meta-llama/llama-3-8b-instruct:free",
//               "messages": [
//                 {
//                   "role": "system",
//                   "content":
//                       "You are a helpful assistant. User context:\n$_userContext",
//                 },

//                 // Convert chat history
//                 ..._messages.map(
//                   (m) => {
//                     "role": m['role'] == 'ai' ? 'assistant' : 'user',
//                     "content": m['text'],
//                   },
//                 ),
//               ],
//               "max_tokens": 500,
//               "temperature": 0.7,
//             },
//           )
//           .timeout(const Duration(seconds: 30));

//       if (response.statusCode == 200) {
//         final aiResponse = response.data['choices'][0]['message']['content'];

//         setState(() {
//           _messages.add({"role": "ai", "text": aiResponse});
//         });
//       } else {
//         final errorMsg =
//             response.data?['error']?['message'] ??
//             response.statusMessage ??
//             "Unknown error";

//         setState(() {
//           _messages.add({
//             "role": "ai",
//             "text": "Error (${response.statusCode}): $errorMsg",
//           });
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _messages.add({
//           "role": "ai",
//           "text": "Failed to connect to OpenRouter.",
//         });
//       });
//     } finally {
//       setState(() => _isLoading = false);
//       _scrollToBottom();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: kPaperBg,
//       appBar: AppBar(
//         title: Text(
//           "AI Assistant",
//           style: GoogleFonts.openSans(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         foregroundColor: kTextDark,
//         actions: [
//           IconButton(
//             onPressed: _showKeyDialog,
//             icon: const Icon(Icons.settings),
//             tooltip: "Set API Key",
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(16),
//               itemCount: _messages.length,
//               itemBuilder: (context, index) {
//                 final msg = _messages[index];
//                 return _ChatBubble(
//                   text: msg['text'],
//                   isAi: msg['role'] == 'ai',
//                 );
//               },
//             ),
//           ),
//           if (_isLoading)
//             const Padding(
//               padding: EdgeInsets.symmetric(vertical: 8.0),
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//           _buildInputArea(),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputArea() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             offset: const Offset(0, -2),
//             blurRadius: 10,
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Row(
//           children: [
//             Expanded(
//               child: TextField(
//                 controller: _messageController,
//                 decoration: InputDecoration(
//                   hintText: "Ask about your diary...",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(25),
//                     borderSide: BorderSide.none,
//                   ),
//                   filled: true,
//                   fillColor: kPaperBg,
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                 ),
//                 onSubmitted: (_) => _sendMessage(),
//               ),
//             ),
//             const SizedBox(width: 8),
//             GestureDetector(
//               onTap: _sendMessage,
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: const BoxDecoration(
//                   color: kAccentPurple,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.send, color: Colors.white, size: 20),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ChatBubble extends StatelessWidget {
//   final String text;
//   final bool isAi;

//   const _ChatBubble({required this.text, required this.isAi});

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         constraints: BoxConstraints(
//           maxWidth: MediaQuery.of(context).size.width * 0.75,
//         ),
//         decoration: BoxDecoration(
//           color: isAi ? Colors.white : kAccentPurple,
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(16),
//             topRight: const Radius.circular(16),
//             bottomLeft: Radius.circular(isAi ? 0 : 16),
//             bottomRight: Radius.circular(isAi ? 16 : 0),
//           ),
//           boxShadow: [
//             if (isAi)
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 5,
//                 offset: const Offset(0, 2),
//               ),
//           ],
//         ),
//         child: Text(
//           text,
//           style: GoogleFonts.openSans(
//             color: isAi ? kTextDark : Colors.white,
//             fontSize: 14,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:smartdiary/API/LoginApi.dart';
import 'package:smartdiary/API/RegisterApi.dart';
import 'package:smartdiary/j.dart';

/// ⚠️ WARNING: This is for testing only
/// Remove this key before pushing to production
String openRouterKey =
    "REDACTED_OPENROUTER_KEY";

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({super.key});

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  final Dio _dio = Dio();

  bool _isLoading = false;
  String _userContext = "";

  @override
  void initState() {
    super.initState();
    _fetchUserContext();

    _messages.add({
      "role": "ai",
      "text": "👋 Hi! Ask me anything about your diary, expenses, or income.",
    });
  }

  /* ---------------- USER CONTEXT ---------------- */

  Future<void> _fetchUserContext() async {
    if (loginid == null) return;

    try {
      final res = await _dio.get('$baseurl/api/histories/$loginid');
      if (res.statusCode == 200) {
        final data = res.data;
        final buffer = StringBuffer();

        if (data['activity_history'] is List) {
          buffer.writeln("Activities:");
          for (var i in (data['activity_history'] as List).take(50)) {
            buffer.writeln("- ${i['day']}: ${i['description']}");
          }
        }

        if (data['expense_history'] is List) {
          buffer.writeln("\nExpenses:");
          for (var i in (data['expense_history'] as List).take(50)) {
            buffer.writeln(
              "- ${i['day']}: ₹${i['amount']} (${i['description']})",
            );
          }
        }

        if (data['salary_history'] is List) {
          buffer.writeln("\nIncome/Salary:");
          for (var i in (data['salary_history'] as List).take(50)) {
            buffer.writeln(
              "- ${i['day']}: ₹${i['amount']} (${i['description']})",
            );
          }
        }

        setState(() => _userContext = buffer.toString());
        print("User context loaded (${_userContext.length} chars)");
      }
    } catch (e) {
      print("Error fetching user context: $e");
    }
  }

  /* ---------------- SEND MESSAGE ---------------- */

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _messageController.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      print("Sending request to OpenRouter...");

      // Try different OpenRouter models in order
      final List<String> modelsToTry = [
        "meta-llama/llama-3.1-8b-instruct:free", // This should work
        "mistralai/mistral-7b-instruct", // Without :free
        "qwen/qwen-2.5-7b-instruct:free", // Alternative
        "google/gemma-2-9b-it:free", // Another option
      ];

      String? lastError;

      for (final model in modelsToTry) {
        try {
          print("Trying model: $model");

          final response = await _dio.post(
            'https://openrouter.ai/api/v1/chat/completions',
            options: Options(
              headers: {
                "Authorization": "Bearer $openRouterKey",
                "Content-Type": "application/json",
                "HTTP-Referer": "https://smartdiary.app",
                "X-Title": "Smart Diary AI",
              },
              receiveTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 30),
            ),
            data: {
              "model": model,
              "messages": [
                {
                  "role": "system",
                  "content":
                      "You are a helpful diary assistant. You have access to the user's diary entries, expenses, and salary/income history.\n\n"
                      "USER CONTEXT:\n$_userContext\n\n"
                      "STRICT INSTRUCTIONS:\n"
                      "1. If the user asks about 'salary' or 'income', ONLY look at the 'Income/Salary' section.\n"
                      "2. If the user asks about a specific date (e.g., 'yesterday', 'today', '10th Feb'), you MUST search ALL categories (Activities, Expenses, Income) and show EVERY entry for that date.\n"
                      "3. Group the results by category so the user sees a complete picture of their day.\n"
                      "4. If no entries exist for that date, explicitly say 'No records found for [date]'.\n"
                      "5. Do not summarize the entire diary unless asked.",
                },
                {"role": "user", "content": text},
              ],
              "temperature": 0.7,
              "max_tokens": 300,
            },
          );

          if (response.statusCode == 200) {
            final reply = response.data['choices'][0]['message']['content'];

            setState(() {
              _messages.add({"role": "ai", "text": reply});
            });
            print("✅ Success with model: $model");
            return; // Exit on success
          }
        } catch (e) {
          lastError = e.toString();
          print("❌ Failed with model $model: ${e.toString()}");
          continue; // Try next model
        }
      }

      // If all models failed
      throw Exception("All models failed. Last error: $lastError");
    } catch (e) {
      print("FULL ERROR DETAILS:");
      print("Error: $e");

      // Check if it's an API key issue
      if (e.toString().contains("401") ||
          e.toString().contains("unauthorized")) {
        print("\n⚠️ INVALID API KEY!");
        print("Your key: ${openRouterKey.substring(0, 20)}...");
        print("Get a new key from: https://openrouter.ai/keys");
        // print("Free tier available with $0.01 credit");
      }

      String errorMsg = "⚠️ Failed to get AI response.";

      if (e.toString().contains("404")) {
        errorMsg = "⚠️ Model not found. Trying different model...";
        // Try one more time with a known working model
        _tryFallbackModel(text);
        return;
      } else if (e.toString().contains("401")) {
        errorMsg = "⚠️ Invalid API key. Please check your OpenRouter key.";
      } else if (e.toString().contains("429")) {
        errorMsg = "⚠️ Rate limited. Please try again in a minute.";
      }

      setState(() {
        _messages.add({"role": "ai", "text": errorMsg});
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  // Fallback method with guaranteed working model
  Future<void> _tryFallbackModel(String text) async {
    try {
      print("Trying fallback model...");

      final response = await _dio.post(
        'https://openrouter.ai/api/v1/chat/completions',
        options: Options(
          headers: {
            "Authorization": "Bearer $openRouterKey",
            "Content-Type": "application/json",
            "HTTP-Referer": "https://localhost:3000",
            "X-Title": "Smart Diary",
          },
        ),
        data: {
          "model": "mistralai/mistral-7b-instruct", // Correct model name
          "messages": [
            {"role": "user", "content": text},
          ],
          "temperature": 0.7,
          "max_tokens": 200,
        },
      );

      if (response.statusCode == 200) {
        final reply = response.data['choices'][0]['message']['content'];

        setState(() {
          _messages.add({"role": "ai", "text": reply});
        });
      }
    } catch (e) {
      print("Fallback also failed: $e");
      setState(() {
        _messages.add({
          "role": "ai",
          "text": "⚠️ Please check your API key at openrouter.ai/keys",
        });
      });
    }
  }

  // Test connection with correct endpoint
  Future<void> _testConnection() async {
    print("\n=== TESTING OPENROUTER CONNECTION ===");

    try {
      // Test 1: Check if API key is valid
      final response = await _dio.get(
        'https://openrouter.ai/api/v1/auth/key',
        options: Options(headers: {"Authorization": "Bearer $openRouterKey"}),
      );

      print("✅ API Key is valid!");
      print("Response: ${response.data}");

      // Test 2: Get available models
      final modelsResponse = await _dio.get(
        'https://openrouter.ai/api/v1/models',
        options: Options(headers: {"Authorization": "Bearer $openRouterKey"}),
      );

      if (modelsResponse.data is List) {
        print("\n📊 Available FREE models:");
        final models = (modelsResponse.data as List)
            .where(
              (model) =>
                  model['id'].toString().contains('free') ||
                  model['pricing']?['prompt'] == "0",
            )
            .take(10)
            .toList();

        for (var model in models) {
          print("  - ${model['id']}");
        }

        if (models.isEmpty) {
          print("  No free models found. You might need credits.");
        }
      }
    } catch (e) {
      print("❌ Connection test failed: $e");

      if (e is DioException && e.response != null) {
        print("Status: ${e.response!.statusCode}");
        print("Error: ${e.response!.data}");

        if (e.response!.statusCode == 401) {
          print("\n🔴 YOUR API KEY IS INVALID OR EXPIRED!");
          print("Key used: ${openRouterKey.substring(0, 25)}...");
          print("\nSteps to fix:");
          print("1. Go to https://openrouter.ai/keys");
          print("2. Create a new API key");
          print("3. Copy the new key");
          print("4. Replace the openRouterKey variable");
        }
      }
    }
    print("=== TEST COMPLETE ===\n");
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperBg,
      appBar: AppBar(
        title: const Text("AI Assistant"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Test Connection",
            onPressed: _testConnection,
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: Colors.blue[50],
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "OpenRouter AI",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("API Key Info"),
                        content: Text(
                          "Using key: ${openRouterKey.substring(0, 25)}...\n\n"
                          "Tap Test Connection button to verify.",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("OK"),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    "API: ${openRouterKey.substring(0, 8)}...",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                return _ChatBubble(text: m['text']!, isAi: m['role'] == 'ai');
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 4),
                  Text(
                    "Thinking...",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

          _inputBox(),
        ],
      ),
    );
  }

  Widget _inputBox() {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              onSubmitted: (_) => _sendMessage(),
              decoration: const InputDecoration(
                hintText: "Ask about your diary...",
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              maxLines: 3,
              minLines: 1,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.blue),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- CHAT BUBBLE ---------------- */

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isAi;

  const _ChatBubble({required this.text, required this.isAi});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAi)
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 18,
                color: Colors.white,
              ),
            )
          else
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.person, size: 18, color: Colors.white),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isAi ? Colors.blue.shade50 : Colors.purple.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                text,
                style: GoogleFonts.openSans(
                  color: isAi ? Colors.blue.shade900 : Colors.purple.shade900,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- HELPERS ---------------- */

extension TakeLast<E> on List<E> {
  List<E> takeLast(int n) => length <= n ? this : sublist(length - n);
}
