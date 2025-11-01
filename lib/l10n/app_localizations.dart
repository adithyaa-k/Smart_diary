// lib/l10n/app_localizations.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    ...GlobalMaterialLocalizations.delegates,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ml')];
  String get localeName => locale.languageCode;

  // GENERATED STRINGS BELOW
  String get appName => _t('Smart Diary');
  String get profile => _t('Profile');
  String get name => _t('Name');
  String get email => _t('Email');
  String get phone => _t('Phone');
  String get gender => _t('Gender');
  String get address => _t('Address');
  String get editProfile => _t('EDIT PROFILE');
  String get changeLanguage => _t('Change Language');
  String get home => _t('Home');
  String get memories => _t('Memories');
  String get financials => _t('Financials');
  String get tools => _t('Tools');
  String get smartTools => _t('Smart Tools');
  String get weeklyTracker => _t('Weekly Mood & Activity Tracker');
  String get newEntry => _t('New Entry');
  String welcomeBack(String name) => _t('Welcome back, $name');
  String get latestEntries => _t('Latest recorded entries');
  String get aiDigest => _t('AI Daily Digest');
  String get aiReady => _t('Ready');
  String get aiSummary => _t(
    'Start your journey by adding your first entry! The AI will summarize your day here.',
  );
  String get semanticSearch => _t('Semantic\nSearch');
  String get searchDesc =>
      _t('Ask questions about your past logs and memories.');
  String get financialTracker => _t('Financial\nTracker');
  String get financeDesc =>
      _t('View income/expense trends and analyze spending.');
  String get mood => _t('Mood');
  String get entries => _t('Entries');
  String get newDiaryEntry => _t('New Diary Entry');
  String get date => _t('Date');
  String get recording => _t('Recording... (tap to stop)');
  String get voiceRecorded => _t('Voice recorded – tap to re-record');
  String get voiceNote => _t('Tap mic to record voice note');
  String get whatHappened =>
      _t('What happened today? (optional if voice recorded)');
  String get startTyping => _t('Start typing… (optional)');
  String get analyzing => _t('Analyzing...');
  String get analyzeAI => _t('Analyze Entry with AI');
  String get saveEntry => _t('Save Entry');
  String get aiResult => _t('AI Result');
  String get activityAdded => _t('Activity added successfully');
  String get savedLocally => _t('Saved locally');
  String get apiError => _t('API error');
  String predictedMood(String mood) => _t('Predicted mood: $mood');
  String get reviewResult => _t('Review the result before saving.');
  String get setServerIP => _t('Set Server IP');
  String get enterIPAddress => _t('Enter IP Address');
  String get ipExample => _t('e.g., 192.168.1.100 or 192.168.1.100:5000');
  String get enterIP => _t('Enter IP');
  String get saveAndTest => _t('Save & Test Connection');
  String get current => _t('Current');
  String get ipSaved => _t('IP Saved & Connected!');
  String cannotConnect(String url) => _t('Cannot connect to {{url}}');
  String get cashDealings => _t('Cash Dealings');
  String get currentBalance => _t('Current Balance');
  String get addTransaction => _t('Add Transaction');
  String get income => _t('Income');
  String get expense => _t('Expense');
  String get amountHint => _t('Amount (₹)');
  String get descriptionHint => _t('Description');
  String get recentHistory => _t('Recent History');
  String get noTransactions => _t('No transactions yet');
  String get fillAllFields => _t('Please fill all fields');
  String moodEmoji(String mood) => _t('{{mood}}');
  String get remindersAndTools => _t('Reminders & Tools');
  String get reminder => _t('Reminder');
  String get time => _t('Time');
  String get addReminder => _t('Add Reminder');
  String get activeReminders => _t('Active Reminders');
  String get noReminders => _t('No reminders');
  String get untitled => _t('Untitled');
  String get reminderAdded => _t('Reminder added!');
  String get failed => _t('Failed');
  String get personalDetails => _t('Personal Details');
  String get fullName => _t('Full Name');
  String get enterName => _t('Enter your name');
  String get male => _t('Male');
  String get female => _t('Female');
  String get other => _t('Other');
  String get contactInfo => _t('Contact Information');
  String get enterEmail => _t('Enter your email');
  String get enterPhone => _t('Enter your number');
  String get enterAddress => _t('Enter your address');
  String get save => _t('SAVE');
  String get profileUpdated => _t('Profile updated successfully');
  String get updateFailed => _t('Failed to update profile');
  String get error => _t('Error');
  String get feedback => _t('Feedback');
  String get description => _t('Description');
  String get enterFeedbackDescription => _t('Enter feedback description');
  String get rating => _t('Rating');
  String get submit => _t('SUBMIT');
  String get fillAllFieldsAndRating =>
      _t('Please fill all fields and select a rating');
  String get feedbackSubmitted => _t('Feedback submitted');
  String get submitFailed => _t('Failed to submit feedback');
  String get serverError => _t('Server error');
  String get unexpectedError => _t('Unexpected error occurred');
  String get sendComplaint => _t('Send Complaint');
  String get complaintTitle => _t('Complaint Title');
  String get enterComplaintTitle => _t('Enter complaint title');
  String get enterComplaintDescription => _t('Enter complaint description');
  String get send => _t('SEND');
  String get replies => _t('Replies');
  String get noRepliesFound => _t('No replies found');
  String get noRepliesYet => _t('No replies yet');
  String get complaint => _t('Complaint');
  String get reply => _t('Reply');
  String get noComplaintText => _t('No complaint text.');
  String get yetToReceiveReply => _t('Yet to receive a reply.');
  String get complaintSubmitted => _t('Complaint submitted successfully');
  String _t(String key) {
    final map =
        _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return map[key] ?? key;
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'Smart Diary': 'Smart Diary',
      'Home': 'Home',
      'Memories': 'Memories',
      'Financials': 'Financials',
      'Tools': 'Tools',
      'Smart Tools': 'Smart Tools',
      'Weekly Mood & Activity Tracker': 'Weekly Mood & Activity Tracker',
      'New Entry': 'New Entry',
      'Welcome back, %s': 'Welcome back, %s',
      'Latest recorded entries': 'Latest recorded entries',
      'AI Daily Digest': 'AI Daily Digest',
      'Ready': 'Ready',
      'Start your journey by adding your first entry! The AI will summarize your day here.':
          'Start your journey by adding your first entry! The AI will summarize your day here.',
      'Semantic\nSearch': 'Semantic\nSearch',
      'Ask questions about your past logs and memories.':
          'Ask questions about your past logs and memories.',
      'Financial\nTracker': 'Financial\nTracker',
      'View income/expense trends and analyze spending.':
          'View income/expense trends and analyze spending.',
      'Mood': 'Mood',
      'Entries': 'Entries',
      'New Diary Entry': 'New Diary Entry',
      'Date': 'Date',
      'Recording... (tap to stop)': 'Recording... (tap to stop)',
      'Voice recorded – tap to re-record': 'Voice recorded – tap to re-record',
      'Tap mic to record voice note': 'Tap mic to record voice note',
      'What happened today? (optional if voice recorded)':
          'What happened today? (optional if voice recorded)',
      'Start typing… (optional)': 'Start typing… (optional)',
      'Analyzing...': 'Analyzing...',
      'Analyze Entry with AI': 'Analyze Entry with AI',
      'Save Entry': 'Save Entry',
      'AI Result': 'AI Result',
      'Activity added successfully': 'Activity added successfully',
      'Saved locally': 'Saved locally',
      'API error': 'API error',
      'Predicted mood: %s': 'Predicted mood: %s',
      'Review the result before saving.': 'Review the result before saving.',
      "Set Server IP": "Set Server IP",
      "Enter IP Address": "Enter IP Address",
      "e.g., 192.168.1.100 or 192.168.1.100:5000":
          "e.g., 192.168.1.100 or 192.168.1.100:5000",
      "Enter IP": "Enter IP",
      "Save & Test Connection": "Save & Test Connection",
      "Current": "Current",
      "IP Saved & Connected!": "IP Saved & Connected!",
      "Cannot connect to {{url}}": "Cannot connect to {{url}}",
      "Cash Dealings": "Cash Dealings",
      "Current Balance": "Current Balance",
      "Add Transaction": "Add Transaction",
      "Income": "Income",
      "Expense": "Expense",
      "Amount (₹)": "Amount (₹)",
      "Description": "Description",
      "Recent History": "Recent History",
      "No transactions yet": "No transactions yet",
      "Please fill all fields": "Please fill all fields",
      "{{mood}}": "{{mood}}",
      "Reminders & Tools": "Reminders & Tools",
      "Reminder": "Reminder",
      "Time": "Time",
      "Add Reminder": "Add Reminder",
      "Active Reminders": "Active Reminders",
      "No reminders": "No reminders",
      "Untitled": "Untitled",
      "Reminder added!": "Reminder added!",
      "Failed": "Failed",
      "Profile": "Profile",
      "Name": "Name",
      "Email": "Email",
      "Phone": "Phone",
      "Gender": "Gender",
      "Address": "Address",
      "EDIT PROFILE": "EDIT PROFILE",
      "Change Language": "Change Language",
      "Edit Profile": "Edit Profile",
      "Personal Details": "Personal Details",
      "Full Name": "Full Name",
      "Enter your name": "Enter your name",
      "Gender": "Gender",
      "Male": "Male",
      "Female": "Female",
      "Other": "Other",
      "Contact Information": "Contact Information",
      "Email": "Email",
      "Enter your email": "Enter your email",
      "Phone": "Phone",
      "Enter your number": "Enter your number",
      "Address": "Address",
      "Enter your address": "Enter your address",
      "SAVE": "SAVE",
      "Profile updated successfully": "Profile updated successfully",
      "Failed to update profile": "Failed to update profile",
      "Error": "Error",
      "Change Language": "Change Language",
      "Feedback": "Feedback",
      "Description": "Description",
      "Enter feedback description": "Enter feedback description",
      "Rating": "Rating",
      "SUBMIT": "SUBMIT",
      "Please fill all fields and select a rating":
          "Please fill all fields and select a rating",
      "Feedback submitted": "Feedback submitted",
      "Failed to submit feedback": "Failed to submit feedback",
      "Server error": "Server error",
      "Unexpected error occurred": "Unexpected error occurred",
      "Change Language": "Change Language",
      "Send Complaint": "Send Complaint",
      "Complaint Title": "Complaint Title",
      "Enter complaint title": "Enter complaint title",
      "Description": "Description",
      "Enter complaint description": "Enter complaint description",
      "SEND": "SEND",
      "Replies": "Replies",
      "No replies found": "No replies found",
      "No replies yet": "No replies yet",
      "Complaint": "Complaint",
      "Reply": "Reply",
      "No complaint text.": "No complaint text.",
      "Yet to receive a reply.": "Yet to receive a reply.",
      "Please fill all fields": "Please fill all fields",
      "Complaint submitted successfully": "Complaint submitted successfully",
      "Failed to submit complaint": "Failed to submit complaint",
      "Error": "Error",
      "Change Language": "Change Language",
    },

    'ml': {
      "Set Server IP": "സെർവർ IP സജ്ജമാക്കുക",
      "Enter IP Address": "IP വിലാസം നൽകുക",
      "e.g., 192.168.1.100 or 192.168.1.100:5000":
          "ഉദാ: 192.168.1.100 അല്ലെങ്കിൽ 192.168.1.100:5000",
      "Enter IP": "IP നൽകുക",
      "Save & Test Connection": "സംരക്ഷിച്ച് കണക്ഷൻ പരിശോധിക്കുക",
      "Current": "നിലവിൽ",
      "IP Saved & Connected!": "IP സംരക്ഷിച്ചു! കണക്ട് ചെയ്തു!",
      "Cannot connect to {{url}}": "{{url}} ലേക്ക് കണക്ട് ചെയ്യാനായില്ല",
      'Smart Diary': 'സ്മാർട്ട് ഡയറി',
      'Home': 'ഹോം',
      'Memories': 'ഓർമ്മകൾ',
      'Financials': 'സാമ്പത്തികം',
      'Tools': 'ഉപകരണങ്ങൾ',
      'Smart Tools': 'സ്മാർട്ട് ഉപകരണങ്ങൾ',
      'Weekly Mood & Activity Tracker': 'ആഴ്ചതോറും മൂഡ് & പ്രവർത്തന ട്രാക്കർ',
      'New Entry': 'പുതിയ എൻട്രി',
      'Welcome back, %s': 'സ്വാഗതം, %s',
      'Latest recorded entries': 'ഏറ്റവും പുതിയ രേഖപ്പെടുത്തിയ എൻട്രികൾ',
      'AI Daily Digest': 'AI ദൈനംദിന സംഗ്രഹം',
      'Ready': 'തയ്യാർ',
      'Start your journey by adding your first entry! The AI will summarize your day here.':
          'നിന്റെ ആദ്യ എൻട്രി ചേർത്ത് യാത്ര ആരംഭിക്കൂ! AI ഇവിടെ നിന്റെ ദിവസം സംഗ്രഹിക്കും.',
      'Semantic\nSearch': 'സെമാന്റിക്\nതിരയൽ',
      'Ask questions about your past logs and memories.':
          'നിന്റെ പഴയ ലോഗുകളെക്കുറിച്ചും ഓർമ്മകളെക്കുറിച്ചും ചോദിക്കൂ.',
      'Financial\nTracker': 'സാമ്പത്തിക\nട്രാക്കർ',
      'View income/expense trends and analyze spending.':
          'വരുമാന/ചെലവ് ട്രെൻഡുകൾ കാണുക, ചെലവ് വിശകലനം ചെയ്യുക.',
      'Mood': 'മൂഡ്',
      'Entries': 'എൻട്രികൾ',
      'New Diary Entry': 'പുതിയ ഡയറി എൻട്രി',
      'Date': 'തീയതി',
      'Recording... (tap to stop)':
          'റെക്കോർഡ് ചെയ്യുന്നു... (നിർത്താൻ ടാപ്പ് ചെയ്യുക)',
      'Voice recorded – tap to re-record':
          'ശബ്ദം രേഖപ്പെടുത്തി – വീണ്ടും റെക്കോർഡ് ചെയ്യാൻ ടാപ്പ് ചെയ്യുക',
      'Tap mic to record voice note':
          'വോയ്സ് നോട്ട് റെക്കോർഡ് ചെയ്യാൻ മൈക്ക് ടാപ്പ് ചെയ്യുക',
      'What happened today? (optional if voice recorded)':
          'ഇന്ന് എന്താണ് സംഭവിച്ചത്? (വോയ്സ് ഉണ്ടെങ്കിൽ ഓപ്ഷണൽ)',
      'Start typing… (optional)': 'ടൈപ്പ് ചെയ്യാൻ തുടങ്ങൂ… (ഓപ്ഷണൽ)',
      'Analyzing...': 'വിശകലനം ചെയ്യുന്നു...',
      'Analyze Entry with AI': 'AI ഉപയോഗിച്ച് എൻട്രി വിശകലനം ചെയ്യുക',
      'Save Entry': 'എൻട്രി സേവ് ചെയ്യുക',
      'AI Result': 'AI ഫലം',
      'Activity added successfully': 'പ്രവർത്തനം വിജയകരമായി ചേർത്തു',
      'Saved locally': 'ലോക്കലായി സേവ് ചെയ്തു',
      'API error': 'API പിശക്',
      'Predicted mood: %s': 'പ്രവചിച്ച മൂഡ്: %s',
      'Review the result before saving.':
          'സേവ് ചെയ്യുന്നതിന് മുമ്പ് ഫലം പരിശോധിക്കുക.',
      "Cash Dealings": "പണ ഇടപാടുകൾ",
      "Current Balance": "നിലവിലെ ബാലൻസ്",
      "Add Transaction": "പുതിയ ഇടപാട് ചേർക്കുക",
      "Income": "വരുമാനം",
      "Expense": "ചെലവ്",
      "Amount (₹)": "തുക (₹)",
      "Description": "വിവരണം",
      "Recent History": "സമീപകാല ചരിത്രം",
      "No transactions yet": "ഇതുവരെ ഇടപാടുകളില്ല",
      "Please fill all fields": "എല്ലാ ഫീൽഡുകളും പൂരിപ്പിക്കുക",
      "{{mood}}": "{{mood}}",
      "Reminders & Tools": "ഓർമ്മപ്പെടുത്തലുകളും ഉപകരണങ്ങളും",
      "Reminder": "ഓർമ്മപ്പെടുത്തൽ",
      "Profile": "പ്രൊഫൈൽ",
      "Name": "പേര്",
      "Email": "ഇമെയിൽ",
      "Phone": "ഫോൺ",
      "Gender": "ലിംഗം",
      "Address": "വിലാസം",
      "EDIT PROFILE": "പ്രൊഫൈൽ എഡിറ്റ് ചെയ്യുക",
      "Change Language": "ഭാഷ മാറ്റുക",

      "Send Complaint": "പരാതി അയയ്ക്കുക",
      "Complaint Title": "പരാതിയുടെ തലക്കെട്ട്",
      "Enter complaint title": "പരാതിയുടെ തലക്കെട്ട് നൽകുക",
      "Description": "വിവരണം",
      "Enter complaint description": "പരാതിയുടെ വിവരണം നൽകുക",
      "SEND": "അയയ്ക്കുക",
      "Replies": "മറുപടികൾ",
      "No replies found": "മറുപടികൾ ഒന്നും കണ്ടെത്തിയില്ല",
      "No replies yet": "ഇതുവരെ മറുപടി ലഭിച്ചിട്ടില്ല",
      "Complaint": "പരാതി",
      "Reply": "മറുപടി",
      "No complaint text.": "പരാതി ടെക്സ്റ്റ് ഇല്ല.",
      "Yet to receive a reply.": "മറുപടി ഇതുവരെ ലഭിച്ചിട്ടില്ല.",
      "Please fill all fields": "ദയവായി എല്ലാ ഫീൽഡുകളും പൂരിപ്പിക്കുക",
      "Complaint submitted successfully": "പരാതി വിജയകരമായി സമർപ്പിച്ചു",
      "Failed to submit complaint": "പരാതി സമർപ്പിക്കുന്നതിൽ പരാജയപ്പെട്ടു",
      "Error": "പിശക്",
      "Change Language": "ഭാഷ മാറ്റുക",
      "Feedback": "ഫീഡ്ബാക്ക്",
      "Description": "വിവരണം",
      "Enter feedback description": "ഫീഡ്ബാക്ക് വിവരണം നൽകുക",
      "Rating": "റേറ്റിംഗ്",
      "SUBMIT": "സമർപ്പിക്കുക",
      "Please fill all fields and select a rating":
          "ദയവായി എല്ലാ ഫീൽഡുകളും പൂരിപ്പിക്കുകയും റേറ്റിംഗ് തിരഞ്ഞെടുക്കുകയും ചെയ്യുക",
      "Feedback submitted": "ഫീഡ്ബാക്ക് സമർപ്പിച്ചു",
      "Failed to submit feedback": "ഫീഡ്ബാക്ക് സമർപ്പിക്കുന്നതിൽ പരാജയപ്പെട്ടു",
      "Server error": "സെർവർ പിശക്",
      "Unexpected error occurred": "അപ്രതീക്ഷിത പിശക് സംഭവിച്ചു",
      "Change Language": "ഭാഷ മാറ്റുക",
      "Date": "തീയതി",
      "Time": "സമയം",
      "Add Reminder": "ഓർമ്മപ്പെടുത്തൽ ചേർക്കുക",
      "Active Reminders": "സജീവ ഓർമ്മപ്പെടുത്തലുകൾ",
      "No reminders": "ഓർമ്മപ്പെടുത്തലുകളൊന്നുമില്ല",
      "Untitled": "പേരില്ലാത്തത്",
      "Please fill all fields": "എല്ലാ ഫീൽഡുകളും പൂരിപ്പിക്കുക",
      "Reminder added!": "ഓർമ്മപ്പെടുത്തൽ ചേർത്തു!",
      "Failed": "പരാജയപ്പെട്ടു",
      "Edit Profile": "പ്രൊഫൈൽ എഡിറ്റ് ചെയ്യുക",
      "Personal Details": "വ്യക്തിഗത വിശദാംശങ്ങൾ",
      "Full Name": "പൂർണ്ണ നാമം",
      "Enter your name": "നിങ്ങളുടെ പേര് നൽകുക",
      "Gender": "ലിംഗം",
      "Male": "പുരുഷൻ",
      "Female": "സ്ത്രീ",
      "Other": "മറ്റുള്ളവ",
      "Contact Information": "ബന്ധപ്പെടാനുള്ള വിവരങ്ങൾ",
      "Email": "ഇമെയിൽ",
      "Enter your email": "നിങ്ങളുടെ ഇമെയിൽ നൽകുക",
      "Phone": "ഫോൺ",
      "Enter your number": "നിങ്ങളുടെ നമ്പർ നൽകുക",
      "Address": "വിലാസം",
      "Enter your address": "നിങ്ങളുടെ വിലാസം നൽകുക",
      "SAVE": "സേവ് ചെയ്യുക",
      "Profile updated successfully": "പ്രൊഫൈൽ വിജയകരമായി അപ്ഡേറ്റ് ചെയ്തു",
      "Failed to update profile":
          "പ്രൊഫൈൽ അപ്ഡേറ്റ് ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു",
      "Error": "പിശക്",
      "Change Language": "ഭാഷ മാറ്റുക",
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ml'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
