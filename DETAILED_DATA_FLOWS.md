# Smart Diary - Detailed Data Flow Diagrams

## Complete AI Processing Pipeline for Diary Entries

### Full Diary Entry Submission with AI Processing Flow

```
┌─────────────────────────────────────────────────────────────────┐
│   DIARY ENTRY CREATION WITH COMPLETE AI PROCESSING PIPELINE    │
└─────────────────────────────────────────────────────────────────┘

STEP 1: USER INPUT (Client Layer)
=================================
├── User opens entry creation screen
├── Enters/records title & content
│   ├── Optional: Voice recording
│   ├── Optional: Add photos/attachments
│   └── Optional: Add mood tag
└── Submits entry

STEP 2: IMMEDIATE API RESPONSE (Synchronous)
=============================================
├── Client sends HTTPS POST to /api/v1/entries/
├── Backend validates JWT token
├── Creates database entry
│   ├── entry_id: 789
│   ├── user_id: 123
│   ├── status: "processing"
│   ├── Store: title, content, date, mood
│   └── Store audio/media files
├── Returns immediately: {"success": true, "entry_id": 789, "status": "processing"}
└── Client shows success message

STEP 3: QUEUE BACKGROUND TASKS (Asynchronous)
=============================================
├── Task 1: Audio Transcription (if audio provided)
├── Task 2: Sentiment Analysis
├── Task 3: NLP Processing (Tags & Summarization)
├── Task 4: Vector Embedding Generation
└── Task 5: Search Index Update

STEP 4: TASK 1 - AUDIO TRANSCRIPTION
====================================
├── Celery worker receives task
├── Loads audio file from storage
├── Calls Speech-to-Text API (Whisper)
│   ├── Input: audio file
│   ├── Process: Convert audio → text
│   ├── Language detection: auto-detect (en, ml, etc.)
│   └── Output: Transcribed text + confidence
├── Stores transcription in DB
│   └── entry.transcribed_text = "transcription"
├── Logs completion
└── Triggers: Sentiment Analysis Task

STEP 5: TASK 2 - SENTIMENT ANALYSIS
===================================
├── Celery worker receives task
├── Loads entry content + transcription (if available)
├── Calls Sentiment Analysis Model (BERT/RoBERTa)
│   ├── Input: Full text
│   ├── Process: Emotion detection
│   └── Output: {
│   │   "mood": "happy",
│   │   "confidence": 0.87,
│   │   "emotions": ["joy", "excitement"],
│   │   "keywords": ["accomplished", "great"]
│   │ }
├── Stores in database
│   ├── entry.predicted_mood = "happy"
│   ├── entry.sentiment_confidence = 0.87
│   └── entry.emotion_keywords = ["joy", "excitement"]
├── Updates mood distribution charts
├── Logs completion
└── Triggers: NLP Processing Task

STEP 6: TASK 3 - NLP PROCESSING & TAGGING
==========================================
├── Celery worker receives task
├── Performs Named Entity Recognition
│   ├── Extracts: people, places, events, organizations
│   └── Stores as metadata
├── Auto-generates Tags
│   ├── Categories: work, health, personal, social, achievement
│   ├── Uses text + mood + entities
│   └── Stores: entry.tags = ["work", "achievement"]
├── Generates Summary
│   ├── Calls Summarization Model (BERT/GPT)
│   ├── Creates concise summary
│   └── Stores: entry.summary
├── Extracts Key Phrases
│   ├── Identifies important phrases
│   └── For quick reference
├── Logs completion
└── Triggers: Vector Embedding Task

STEP 7: TASK 4 - VECTOR EMBEDDING GENERATION
============================================
├── Celery worker receives task
├── Loads full entry text
├── Calls Embedding Model (BERT/GPT)
│   ├── Input: Complete entry text
│   ├── Process: Creates dense vector representation
│   └── Output: [0.23, -0.45, 0.12, ...] (768 dimensions)
├── Stores in Vector Database (Pinecone/Weaviate)
│   ├── vector: [...embedding array...]
│   ├── metadata: {
│   │   "entry_id": 789,
│   │   "user_id": 123,
│   │   "date": "2026-01-12",
│   │   "mood": "happy",
│   │   "tags": ["work", "achievement"],
│   │   "summary": "Completed project successfully"
│   │ }
│   └── Creates index for fast similarity search
├── Caches embeddings in Redis (if needed)
├── Enables semantic search functionality
├── Logs completion
└── Triggers: Search Index Update Task

STEP 8: TASK 5 - SEARCH INDEX UPDATE
====================================
├── Celery worker receives task
├── Updates full-text search index
│   ├── Indexes all keywords
│   ├── Indexes tags/categories
│   ├── Indexes date
│   └── Indexes mood
├── Makes entry searchable via:
│   ├── Keyword search
│   ├── Semantic search
│   ├── Tag filtering
│   └── Date range filtering
├── Logs completion
└── Entry fully processed ✓

FINAL STATE
===========
├── Original entry saved with:
│   ├── Transcribed audio text
│   ├── Detected mood & emotions
│   ├── Auto-generated tags
│   ├── AI summary
│   └── Vector embeddings
├── User can now:
│   ├── Search semantically: "What made me happy?"
│   ├── Get recommendations
│   ├── View mood analytics
│   ├── Ask AI questions
│   └── Browse by tags/date
└── All indexing complete ✓
```

---

## Semantic Search & AI Question Answering Flow

```
┌─────────────────────────────────────────────────────────────────┐
│   SEMANTIC SEARCH & INTELLIGENT QUESTION ANSWERING             │
└─────────────────────────────────────────────────────────────────┘

USER SCENARIO: "What made me happy recently?"

STEP 1: USER SENDS QUERY
========================
├── User enters search query
├── Query: "What made me happy recently?"
├── Request: POST /api/v1/search/ or /api/v1/qa/
└── Body: {
    "query": "What made me happy recently?",
    "time_range": "7days",
    "top_k": 5
  }

STEP 2: BACKEND RECEIVES & VALIDATES
====================================
├── Check JWT token validity
├── Verify user_id authorization
├── Validate query (non-empty)
├── Log search attempt
└── Proceed to embedding conversion

STEP 3: CONVERT QUERY TO EMBEDDING
==================================
├── Load query text
├── Call Embedding Model (same as entry embeddings)
│   ├── Input: "What made me happy recently?"
│   ├── Process: Generate embedding
│   └── Output: [0.45, -0.23, 0.67, ...] (768 dimensions)
├── Normalize embedding
└── Ready for vector search

STEP 4: VECTOR DATABASE SIMILARITY SEARCH
==========================================
├── Connect to Vector DB (Pinecone/Weaviate)
├── Execute similarity search
│   ├── Query vector: [0.45, -0.23, 0.67, ...]
│   ├── Filters applied:
│   │   ├── user_id = 123 (user's entries only)
│   │   ├── date >= (today - 7 days)
│   │   └── metadata filtering
│   ├── Top K results: 5
│   ├── Min similarity threshold: 0.7
│   └── Results ranked by score
├── Results returned:
│   ├── Entry 1: similarity=0.95
│   ├── Entry 5: similarity=0.88
│   ├── Entry 8: similarity=0.84
│   ├── Entry 12: similarity=0.79
│   └── Entry 15: similarity=0.72
├── Load full entry content from DB
└── Proceed to Q&A

STEP 5: AI QUESTION ANSWERING
=============================
├── Load top 5 retrieved entries
├── Extract relevant passages from each
├── Prepare QA Model Input
│   ├── Context: [Top entry texts]
│   ├── Question: "What made me happy recently?"
│   └── Model: Fine-tuned BERT/GPT QA
├── Model generates answer
│   ├── Analyzes context
│   ├── Identifies relevant information
│   ├── Generates coherent answer
│   └── Answer: "You were happy when you completed the project and spent time with friends last week"
├── Calculate confidence score: 0.92
├── Extract supporting evidence:
│   ├── "Finally finished the project!" (Entry 1)
│   └── "Great time with friends today" (Entry 5)
└── Format response

STEP 6: RETURN RESULTS TO CLIENT
===============================
├── Status: success
├── HTTP: 200 OK
├── Body: {
    "success": true,
    "answer": "You were happy when you completed the project and spent time with friends",
    "confidence": 0.92,
    "supporting_entries": [
      {
        "entry_id": 1,
        "date": "2026-01-10",
        "excerpt": "Finally finished the project!",
        "relevance_score": 0.95,
        "mood": "happy",
        "tags": ["work", "achievement"]
      },
      {
        "entry_id": 5,
        "date": "2026-01-11",
        "excerpt": "Great time with friends today",
        "relevance_score": 0.88,
        "mood": "happy",
        "tags": ["social", "joy"]
      }
    ]
  }
└── Send to client

STEP 7: CLIENT DISPLAYS RESULTS
===============================
├── Show AI-generated answer prominently
├── Display confidence indicator (92%)
├── Show supporting entries:
│   ├── Date, mood, excerpt
│   ├── Relevance score bar
│   └── Tags/categories
├── Option: Click to view full entry
├── Option: Ask follow-up question
├── Option: Refine search
└── Log user interaction
```

---

## Reminder Scheduling with Celery

```
┌─────────────────────────────────────────────────────────────────┐
│   REMINDER SCHEDULING & NOTIFICATION DELIVERY                 │
└─────────────────────────────────────────────────────────────────┘

STEP 1: USER CREATES REMINDER
=============================
├── User enters reminder details:
│   ├── Title: "Call mom"
│   ├── Date: 2026-01-15
│   ├── Time: 19:00
│   ├── Optional: Voice note
│   └── Optional: Description
├── Submits form
└── Request: POST /api/v1/reminders/

STEP 2: API CREATES REMINDER
===========================
├── Validate JWT token
├── Validate user authorization
├── Create database record:
│   ├── reminder_id: 456
│   ├── user_id: 123
│   ├── title: "Call mom"
│   ├── scheduled_time: "2026-01-15T19:00:00Z"
│   ├── is_completed: false
│   ├── notification_sent: false
│   └── created_at: timestamp
├── If audio provided:
│   ├── Store audio file
│   └── Get file URL
├── Return response: {
    "success": true,
    "reminder_id": 456,
    "created_at": "2026-01-12T14:30:00Z",
    "status": "scheduled"
  }
└── Show success message to client

STEP 3: SCHEDULE CELERY TASK
============================
├── Celery Beat Scheduler registers task
├── Task details:
│   ├── Task type: schedule_reminder
│   ├── reminder_id: 456
│   ├── user_id: 123
│   ├── scheduled_time: 2026-01-15T19:00:00Z
│   ├── title: "Call mom"
│   └── timezone: User's timezone
├── Calculate ETA
│   └── ETA: 2026-01-15 19:00:00 UTC
├── Task added to queue
└── Waiting for scheduled time

STEP 4: WAITING PERIOD
======================
├── Celery Beat monitors scheduled tasks
├── Task remains in queue until ETA
├── Periodic checks for tasks due
└── No action taken until ETA reached

STEP 5: AT SCHEDULED TIME
========================
├── Celery Beat detects task ETA reached
├── Celery Worker picks up task
├── Load reminder from database
├── Verify reminder not already sent
├── Mark in DB: notification_sent = true
├── Trigger notification delivery

STEP 6: NOTIFICATION DELIVERY
============================
├── Multiple delivery methods:
│   │
│   ├── METHOD 1: Firebase Cloud Messaging (Recommended)
│   │   ├── Send FCM push notification
│   │   ├── Reaches: Online & offline users
│   │   ├── Appears: System notification
│   │   └── Reliable across platforms
│   │
│   ├── METHOD 2: WebSocket (if app online)
│   │   ├── Real-time push via WebSocket
│   │   ├── App receives immediately
│   │   ├── Show in-app notification
│   │   └── Requires open app
│   │
│   └── METHOD 3: Local Notification (Fallback)
│       ├── Schedule local alert
│       ├── Device triggers at time
│       └── Works offline
│
├── Notification content:
│   ├── Title: "Reminder"
│   ├── Body: "Call mom"
│   ├── Payload: {"reminder_id": 456}
│   └── Sound: Default notification tone
│
└── Send notification to device

STEP 7: CLIENT RECEIVES NOTIFICATION
===================================
├── Device receives notification
├── Display system notification:
│   ├── Android: System tray popup
│   ├── iOS: Lock screen / Notification Center
│   └── Web: Browser notification
├── Notification shows:
│   ├── Title: "Reminder"
│   ├── Body: "Call mom"
│   └── Time: Just now
└── User interaction options

STEP 8: USER INTERACTION
=======================
├── OPTION A: Tap notification
│   ├── App opens to reminder details
│   ├── Shows full reminder info
│   ├── Can mark as complete
│   └── Can reschedule/edit
│
├── OPTION B: Dismiss notification
│   ├── Notification closes
│   ├── Reminder still in app
│   ├── User can view later
│   └── Mark as complete in app
│
└── OPTION C: No interaction
    ├── Notification auto-dismisses
    ├── Reminder visible in upcoming
    ├── User can complete manually
    └── Mark as done in app

STEP 9: COMPLETION
==================
├── User marks reminder as complete
├── Request: PATCH /api/v1/reminders/{id}/complete/
├── Backend updates DB:
│   ├── is_completed: true
│   ├── completed_at: timestamp
│   └── completion_note: optional
├── Update reminder status in app
├── Show completion confirmation
└── Remove from upcoming reminders

FOLLOW-UP ACTIONS
=================
├── Analytics: Track completion rates
├── Notifications: Send follow-up if not completed
├── Dashboard: Update reminder statistics
└── Archive: Move completed reminders to history
```

---

## Transaction Processing & Analytics Flow

```
┌─────────────────────────────────────────────────────────────────┐
│   EXPENSE/INCOME TRACKING & ANALYTICS                          │
└─────────────────────────────────────────────────────────────────┘

STEP 1: USER ADDS TRANSACTION
=============================
├── User opens Expenses screen
├── Enters transaction details:
│   ├── Amount: 500.00
│   ├── Type: expense / income
│   ├── Category: food / transport / work / etc.
│   ├── Date: 2026-01-12
│   ├── Description: "Lunch with team"
│   └── Tags: optional
├── Submits form
└── Request: POST /api/v1/transactions/

STEP 2: API CREATES TRANSACTION
===============================
├── Validate JWT token
├── Validate user authorization
├── Create database record:
│   ├── transaction_id: 999
│   ├── user_id: 123
│   ├── amount: 500.00
│   ├── type: "expense"
│   ├── category: "food"
│   ├── date: 2026-01-12
│   ├── description: "Lunch with team"
│   └── created_at: timestamp
├── Return: {"success": true, "transaction_id": 999}
└── Show success to client

STEP 3: CALCULATE SUMMARIES
===========================
├── Update monthly totals:
│   ├── total_expense += 500
│   ├── total_income = unchanged
│   └── net_balance = total_income - total_expense
├── Update category breakdown:
│   ├── food_expense += 500
│   └── food_percentage = (food_expense / total_expense) * 100
├── Update daily balance:
│   ├── daily_balance[2026-01-12] = net_balance
│   └── Calculate cumulative balance
└── Update analytics

STEP 4: GENERATE CHARTS DATA
============================
├── Prepare pie chart data (category distribution)
│   ├── Food: 40%
│   ├── Transport: 25%
│   ├── Entertainment: 20%
│   └── Other: 15%
├── Prepare bar chart data (daily balance)
│   ├── 2026-01-01: 1000
│   ├── 2026-01-02: 1500
│   ├── 2026-01-12: 2000 (updated)
│   └── ...
├── Calculate trends:
│   ├── Trend: Increasing (+5%)
│   ├── Projection: Budget forecast
│   └── Alerts: If exceeded category limit
└── Cache calculations

STEP 5: BROADCAST UPDATES
==========================
├── Send real-time update via WebSocket (if available)
├── Update client's transaction list
├── Refresh charts on dashboard
├── Show updated totals:
│   ├── Total Income: 10,000
│   ├── Total Expense: 2,500 (updated)
│   └── Net Balance: 7,500
└── Display success notification

STEP 6: ANALYTICS & INSIGHTS
===========================
├── Generate spending insights:
│   ├── "You spent 40% on food this month"
│   ├── "Average daily spending: 80"
│   ├── "Highest spending category: Food"
│   └── "Budget status: On track"
├── Create recommendations:
│   ├── "Consider reducing food expenses"
│   ├── "You're saving more than last month"
│   └── "Budget forecast: On schedule"
├── Calculate statistics:
│   ├── Median spending: 100
│   ├── Standard deviation: 45
│   └── Outliers: None detected
└── Store insights in DB

STEP 7: CLIENT DISPLAYS UPDATES
==============================
├── Update transaction list:
│   ├── Show newest transaction at top
│   ├── Show category icon
│   ├── Show amount (green for income, red for expense)
│   └── Show date/time
├── Update summary cards:
│   ├── Income: 10,000
│   ├── Expense: 2,500
│   └── Balance: 7,500
├── Refresh charts:
│   ├── Pie chart (category distribution)
│   ├── Line chart (daily balance trend)
│   └── Bar chart (monthly comparison)
├── Show insights widget:
│   └── "You spent 40% on food this month"
└── Enable data export

STEP 8: MONTHLY REPORTING
=========================
├── At month end, generate report:
│   ├── Total income
│   ├── Total expense
│   ├── Net balance
│   ├── Category breakdown
│   ├── Spending trends
│   └── Comparison with previous months
├── Store report in DB
├── Make available for download:
│   ├── PDF format
│   ├── CSV format
│   └── Email report
└── Archive transactions
```

---

**Last Updated**: January 12, 2026
**Version**: 1.0
