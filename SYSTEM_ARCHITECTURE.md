# Smart Diary - System Architecture Documentation

## Table of Contents
1. [High-Level Architecture](#high-level-architecture)
2. [System Components](#system-components)
3. [Frontend Architecture](#frontend-architecture)
4. [Backend Architecture](#backend-architecture)
5. [Data Flow](#data-flow)
6. [API Endpoints](#api-endpoints)
7. [Database Schema](#database-schema)
8. [Authentication Flow](#authentication-flow)
9. [Technology Stack](#technology-stack)
10. [Deployment Architecture](#deployment-architecture)

---

## High-Level Architecture

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                        SMART DIARY - 4-LAYER ARCHITECTURE                      │
└────────────────────────────────────────────────────────────────────────────────┘

┌─ CLIENT LAYER (Frontend) ───────────────────────────────────────────────────────┐
│                                                                                  │
│  ┌──────────────────────────────────────────────────────────────────────┐      │
│  │                      Flutter Mobile App                              │      │
│  │  ┌──────────────┐  ┌─────────────────────┐  ┌─────────────────┐    │      │
│  │  │ Auth Module  │  │ Input Handler       │  │Notification    │    │      │
│  │  │ - Login      │  │ (Text & Voice)      │  │Engine          │    │      │
│  │  │ - Register   │  │ - Text Input        │  │ - Local        │    │      │
│  │  │ - OTP Verify │  │ - Speech-to-Text    │  │   Reminders    │    │      │
│  │  └──────────────┘  │ - Transcription     │  │ - Push Notif   │    │      │
│  │                    └─────────────────────┘  └─────────────────┘    │      │
│  └──────────────────────────────────────────────────────────────────────┘      │
│                               ▼                                                 │
│                          HTTPS/REST API                                        │
└──────────────────────────────────────────────────────────────────────────────────┘
                                    ▼
┌─ APPLICATION LAYER (Backend - Django) ──────────────────────────────────────────┐
│                                                                                  │
│  ┌────────────────────────────────────────────────────────────────────┐        │
│  │         REST API Gateway                                           │        │
│  │  ├─ /api/v1/login/                                                │        │
│  │  ├─ /api/v1/entries/                                              │        │
│  │  ├─ /api/v1/reminders/                                            │        │
│  │  ├─ /api/v1/transactions/                                         │        │
│  │  └─ /api/v1/profile/                                              │        │
│  └────────────────────────────────────────────────────────────────────┘        │
│                               ▼                                                 │
│  ┌────────────────────────────────────────────────────────────────────┐        │
│  │    User & Diary Management (Django ORM)                           │        │
│  │  ├─ User Account Management                                       │        │
│  │  ├─ Diary Entry CRUD Operations                                   │        │
│  │  ├─ Reminder Scheduling & Tracking                                │        │
│  │  ├─ Transaction Calculations & Categorization                     │        │
│  │  └─ Profile Updates & Settings                                    │        │
│  └────────────────────────────────────────────────────────────────────┘        │
│                               ▼                                                 │
│  ┌────────────────────────────────────────────────────────────────────┐        │
│  │    Task Scheduler (Celery + Redis)                                │        │
│  │  ├─ Schedule reminder notifications at specific times             │        │
│  │  ├─ Process background jobs (email, reports)                      │        │
│  │  ├─ Trigger AI processing tasks                                   │        │
│  │  └─ Handle async operations                                       │        │
│  └────────────────────────────────────────────────────────────────────┘        │
└──────────────────────────────────────────────────────────────────────────────────┘
                                    ▼
┌─ AI & PROCESSING LAYER ─────────────────────────────────────────────────────────┐
│                                                                                  │
│  ┌─────────────────────┐  ┌──────────────────┐  ┌──────────────────┐          │
│  │  Speech-to-Text API │  │ NLP Transformer  │  │ Sentiment        │          │
│  │  (e.g., Whisper)    │  │ (Summarization   │  │ Analysis Module  │          │
│  │                     │  │  & Q&A)          │  │ (Emotional       │          │
│  │ ├─ Audio Input      │  │                  │  │  Insights)       │          │
│  │ ├─ Transcription    │  │ ├─ Generate      │  │                  │          │
│  │ └─ Text Output      │  │ │  Summaries     │  │ ├─ Mood          │          │
│  │                     │  │ ├─ Answer Diary  │  │ │  Detection     │          │
│  │                     │  │ │  Questions     │  │ ├─ Emotion       │          │
│  │                     │  │ └─ Extract Tags  │  │ │  Recognition   │          │
│  │                     │  │                  │  │ └─ Insights      │          │
│  └─────────────────────┘  └──────────────────┘  └──────────────────┘          │
│                                                                                  │
│  ┌──────────────────────────────────────────────────────────────────┐          │
│  │    Search/QA Engine (Vector Database - e.g., Pinecone/Weaviate) │          │
│  │  ├─ Semantic Search across diary entries                         │          │
│  │  ├─ Question answering from diary content                        │          │
│  │  ├─ Similarity matching & recommendations                        │          │
│  │  └─ Embeddings & Vector Operations                               │          │
│  └──────────────────────────────────────────────────────────────────┘          │
└──────────────────────────────────────────────────────────────────────────────────┘
                                    ▼
┌─ DATA LAYER (Persistence) ──────────────────────────────────────────────────────┐
│                                                                                  │
│  ┌─────────────────────────────────┐  ┌──────────────────────────────────┐    │
│  │ Relational Database             │  │ Cloud Storage / File System      │    │
│  │ (PostgreSQL / SQLite)           │  │                                  │    │
│  │                                 │  │ ├─ Voice Recordings              │    │
│  │ ├─ Users Table                  │  │ │  (AWS S3 / Local FS)          │    │
│  │ ├─ Diary Entries                │  │ │  (.wav, .mp3, .m4a)           │    │
│  │ ├─ Reminders                    │  │ │                                │    │
│  │ ├─ Transactions                 │  │ ├─ Diary Entry Attachments      │    │
│  │ ├─ Categories                   │  │ │  (Images, documents)           │    │
│  │ ├─ User Sessions                │  │ │                                │    │
│  │ ├─ Audit Logs                   │  │ ├─ Profile Pictures             │    │
│  │ └─ Settings & Preferences       │  │ │                                │    │
│  │                                 │  │ └─ Embeddings/Vector Cache     │    │
│  │ Indexes:                        │  │                                  │    │
│  │ ├─ user_id                      │  │ Backup Strategy:                 │    │
│  │ ├─ entry_date                   │  │ ├─ Automated backups            │    │
│  │ ├─ reminder_time                │  │ ├─ Version control              │    │
│  │ └─ created_at                   │  │ └─ Disaster recovery            │    │
│  └─────────────────────────────────┘  └──────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────────────────────────┘
```

---

## System Components

### 1. Client Layer (Frontend - Flutter)

```
CLIENT LAYER (Flutter Mobile App)
│
├── AUTH MODULE
│   ├── Login Screen
│   │   ├── Email Entry
│   │   ├── OTP Verification
│   │   └── Token Management
│   │
│   ├── Register Screen
│   │   ├── User Signup
│   │   ├── Profile Setup
│   │   └── Permission Requests
│   │
│   └── Session Management
│       ├── Token Storage (Secure)
│       ├── Auto-refresh Logic
│       └── Logout Handler
│
├── INPUT HANDLER (Text & Voice)
│   ├── Text Input Handler
│   │   ├── Entry Creation
│   │   ├── Reminder Input
│   │   ├── Transaction Input
│   │   └── Form Validation
│   │
│   └── Voice Input Handler
│       ├── Audio Recording (Record package)
│       ├── Microphone Permission
│       ├── Audio File Management
│       └── Speech-to-Text Processing
│
├── NOTIFICATION ENGINE (Reminders)
│   ├── Local Notifications
│   │   ├── Notification Channel Setup
│   │   ├── Scheduled Notifications
│   │   └── Notification Payload
│   │
│   ├── Permission Handler
│   │   ├── Notification Permission
│   │   ├── Microphone Permission
│   │   ├── Camera Permission
│   │   └── File Storage Permission
│   │
│   └── Timezone Manager
│       ├── User Timezone Detection
│       └── Reminder Time Adjustment
│
└── PRESENTATION LAYER
    ├── Screens
    │   ├── IPConfigScreen (Server Setup)
    │   ├── JournalLoginPage (Authentication)
    │   ├── RegisterPage (Registration)
    │   ├── HomeScreennn (Dashboard Hub)
    │   │   ├── HomePreviewScreen (Statistics & Charts)
    │   │   ├── MemoryCalendarScreen (Calendar View)
    │   │   ├── CashDealingsScreen (Expense Tracker)
    │   │   └── ReminderScreen (Task Manager)
    │   ├── ProfileScreen (User Info)
    │   ├── EditProfileScreen (Settings)
    │   └── Feedback Screens
    │
    ├── Widgets
    │   ├── Chart Widgets (fl_chart integration)
    │   ├── Calendar Widgets (table_calendar)
    │   ├── Form Components
    │   ├── List Items
    │   └── Custom Cards
    │
    └── State Management
        ├── StatefulWidget setState()
        ├── Context Provider (global)
        └── Local Variables (screen-level)
```

### 2. Application Layer (Backend - Django)

```
APPLICATION LAYER (Django REST Framework)
│
├── REST API GATEWAY
│   ├── Authentication Endpoints
│   │   ├── POST /api/v1/login/
│   │   ├── POST /api/v1/verify_otp/
│   │   ├── POST /api/v1/register/
│   │   └── POST /api/v1/token/refresh/
│   │
│   ├── Diary Entry Endpoints
│   │   ├── GET/POST /api/v1/entries/
│   │   ├── GET/PUT/DELETE /api/v1/entries/{id}/
│   │   └── GET /api/v1/entries/statistics/
│   │
│   ├── Reminder Endpoints
│   │   ├── GET/POST /api/v1/reminders/
│   │   ├── GET/PUT/DELETE /api/v1/reminders/{id}/
│   │   └── GET /api/v1/reminders/upcoming/
│   │
│   ├── Transaction Endpoints
│   │   ├── GET/POST /api/v1/transactions/
│   │   ├── GET/PUT/DELETE /api/v1/transactions/{id}/
│   │   └── GET /api/v1/transactions/summary/
│   │
│   ├── Profile Endpoints
│   │   ├── GET/PUT /api/v1/profile/
│   │   └── POST /api/v1/profile/avatar/
│   │
│   └── Feedback Endpoints
│       ├── POST /api/v1/complaints/
│       └── POST /api/v1/feedback/
│
├── USER & DIARY MANAGEMENT
│   ├── User Account Management
│   │   ├── User Registration
│   │   ├── Email Verification (OTP)
│   │   ├── Password Management
│   │   └── Profile Updates
│   │
│   ├── Diary Entry Management
│   │   ├── CRUD Operations
│   │   ├── Entry Metadata (mood, tags, date)
│   │   ├── Search & Filter
│   │   └── Favorite Marking
│   │
│   ├── Reminder Management
│   │   ├── Reminder Creation & Scheduling
│   │   ├── Time-based Triggering
│   │   ├── Completion Status Tracking
│   │   └── Notification Sending
│   │
│   └── Transaction Management
│       ├── Income/Expense Tracking
│       ├── Category Management
│       ├── Calculations & Analytics
│       └── Monthly Summaries
│
└── TASK SCHEDULER (Celery + Redis)
    ├── Reminder Scheduler
    │   ├── Schedule reminder at specific time
    │   ├── Send notification signal
    │   └── Mark as sent in DB
    │
    ├── Background Jobs
    │   ├── Email notifications
    │   ├── Data cleanup
    │   └── Report generation
    │
    ├── AI Processing Queue
    │   ├── Queue speech-to-text tasks
    │   ├── Queue sentiment analysis
    │   └── Queue summarization tasks
    │
    └── Async Operations
        ├── File uploads/processing
        ├── Bulk data operations
        └── External API calls
```

### 3. AI & Processing Layer

```
AI & PROCESSING LAYER
│
├── SPEECH-TO-TEXT API (Whisper/Similar)
│   ├── Audio Input Processing
│   │   ├── Accept .wav, .mp3, .m4a
│   │   ├── Audio Validation
│   │   └── Format Conversion
│   │
│   ├── Transcription Engine
│   │   ├── Convert audio to text
│   │   ├── Language detection (en-IN, ml-IN)
│   │   └── Confidence scoring
│   │
│   └── Output Processing
│       ├── Text normalization
│       ├── Punctuation addition
│       └── Return transcribed text
│
├── NLP TRANSFORMER (BERT/GPT)
│   ├── Summarization Module
│   │   ├── Extract key points from entries
│   │   ├── Generate summaries
│   │   └── Create daily/weekly summaries
│   │
│   ├── Question & Answering
│   │   ├── Answer questions about diary
│   │   ├── Context retrieval
│   │   └── Answer ranking
│   │
│   └── Tagging & Categorization
│       ├── Auto-tag entries
│       ├── Extract entities
│       └── Categorize content
│
├── SENTIMENT ANALYSIS MODULE
│   ├── Emotion Detection
│   │   ├── Happy/Sad/Angry/Neutral/Excited
│   │   ├── Confidence scores
│   │   └── Mixed emotions
│   │
│   ├── Mood Tracking
│   │   ├── Daily mood trends
│   │   ├── Weekly mood patterns
│   │   └── Mood distribution graphs
│   │
│   └── Emotional Insights
│       ├── Generate mood reports
│       ├── Mood predictions
│       └── Wellness suggestions
│
└── SEARCH/QA ENGINE (Vector Database)
    ├── Embedding Generation
    │   ├── Convert text to embeddings
    │   ├── Semantic understanding
    │   └── Store vector representations
    │
    ├── Semantic Search
    │   ├── Find similar entries
    │   ├── Content-based search
    │   └── Ranking & scoring
    │
    ├── Vector Database Operations
    │   ├── Store embeddings (Pinecone/Weaviate)
    │   ├── Index management
    │   └── Similarity queries
    │
    └── Question Answering
        ├── Find relevant entries
        ├── Extract answers
        └── Return ranked results
```

### 4. Data Layer (Persistence)

```
DATA LAYER (Persistence)
│
├── RELATIONAL DATABASE (PostgreSQL/SQLite)
│   ├── Users Table
│   │   ├── user_id (PK)
│   │   ├── email, username, password_hash
│   │   ├── profile_picture_url
│   │   ├── timezone, language_preference
│   │   └── created_at, updated_at
│   │
│   ├── Diary Entries Table
│   │   ├── entry_id (PK)
│   │   ├── user_id (FK)
│   │   ├── title, content, mood
│   │   ├── date, created_at, updated_at
│   │   ├── tags (JSON array)
│   │   └── is_favorite
│   │
│   ├── Reminders Table
│   │   ├── reminder_id (PK)
│   │   ├── user_id (FK)
│   │   ├── title, description
│   │   ├── reminder_date, reminder_time
│   │   ├── is_completed, notification_sent
│   │   └── audio_file_url
│   │
│   ├── Transactions Table
│   │   ├── transaction_id (PK)
│   │   ├── user_id (FK)
│   │   ├── amount, type (income/expense)
│   │   ├── category, date
│   │   ├── notes
│   │   └── created_at
│   │
│   ├── Categories Table
│   │   ├── category_id (PK)
│   │   ├── user_id (FK)
│   │   ├── category_name
│   │   ├── category_type (income/expense)
│   │   └── color_code
│   │
│   └── Indexes
│       ├── user_id (fast user lookups)
│       ├── entry_date (fast date range queries)
│       ├── reminder_time (for scheduler)
│       └── created_at (for sorting)
│
└── CLOUD STORAGE / FILE SYSTEM
    ├── Voice Recordings Storage
    │   ├── AWS S3 / GCS / Local FS
    │   ├── .wav, .mp3, .m4a formats
    │   ├── Organized by user_id/date
    │   └── Backup & replication
    │
    ├── Diary Entry Attachments
    │   ├── Images (JPG, PNG)
    │   ├── Documents (PDF, DOCX)
    │   ├── User-organized folders
    │   └── Compression for optimization
    │
    ├── Profile Pictures
    │   ├── Avatar images
    │   ├── Different resolutions
    │   └── CDN delivery
    │
    ├── Vector Embeddings Cache
    │   ├── Cached embeddings for fast search
    │   ├── Version control
    │   └── Refresh schedule
    │
    └── Backup & Disaster Recovery
        ├── Automated daily backups
        ├── Backup versioning
        ├── Cross-region replication
        └── Recovery procedures
```

---

## Frontend Architecture

### Screen Hierarchy

```
App
 └── IPConfigScreen (First Launch)
      └── JournalLoginPage
           └── RegisterPage
                └── HomeScreennn (Main Dashboard)
                     ├── Tab 1: HomePreviewScreen
                     ├── Tab 2: MemoryCalendarScreen
                     ├── Tab 3: CashDealingsScreen
                     └── Tab 4: ReminderScreen
      └── ProfileScreen
      └── EditProfileScreen
      └── SendComplaintScreen
      └── SendFeedbackScreen
```

### State Management

**Current Approach**: Stateful Widgets with setState()

```
StatefulWidget
  │
  ├── initState()
  │   └── Initialize data
  │
  ├── State Variables
  │   ├── _selectedDate
  │   ├── _selectedTime
  │   ├── _isLoading
  │   ├── _reminders[]
  │   └── ...
  │
  └── setState()
      └── Trigger rebuild
```

**Recommended Future Improvement**: Provider/Riverpod for global state

---

## Backend Architecture - Multi-Layered

### Layer 1: API Gateway & REST Endpoints

The REST API Gateway handles all client requests with authentication and routing:

```
Request Flow:
1. Client sends HTTPS request with Bearer token
2. API Gateway validates token
3. Routes to appropriate handler
4. Handler processes business logic
5. Calls database/AI services as needed
6. Returns standardized JSON response
```

### Layer 2: Business Logic (User & Diary Management)

Handles core domain operations:

```dart
// Example: Diary Entry Processing
DiaryEntryService
├── createEntry()
│   ├── Validate input
│   ├── Save to database
│   ├── Trigger async tasks:
│   │   ├── Send to sentiment analysis
│   │   ├── Generate embeddings
│   │   └── Extract keywords
│   └── Return response
│
├── updateEntry()
│   ├── Check authorization
│   ├── Update database
│   └── Invalidate vector cache
│
└── searchEntries()
    ├── Query vector database
    ├── Rank by relevance
    └── Return results
```

### Layer 3: Task Scheduler (Celery + Redis)

Handles asynchronous and scheduled operations:

```python
# Celery Tasks
@celery.task
def schedule_reminder(reminder_id, scheduled_time):
    """Schedule a reminder notification"""
    # Wait until scheduled_time
    # Send notification to client
    # Mark as sent in database

@celery.task
def process_audio_to_text(entry_id, audio_path):
    """Convert audio to text using Speech-to-Text API"""
    # Call Whisper API
    # Update entry with transcribed text
    # Trigger downstream AI tasks

@celery.task
def analyze_sentiment(entry_id):
    """Analyze mood from entry content"""
    # Call sentiment analysis model
    # Extract emotions
    # Store results in database

@celery.task
def generate_embeddings(entry_id, content):
    """Generate embeddings for semantic search"""
    # Call embedding model
    # Store in vector database
    # Index for fast retrieval

@celery.task
def generate_summary(user_id, date_range):
    """Create daily/weekly summaries"""
    # Fetch entries in date range
    # Summarize content
    # Store summary in database
```

### Layer 4: AI & Processing Services

Advanced features powered by AI:

```python
# Service 1: Speech-to-Text
class SpeechToTextService:
    def transcribe_audio(self, audio_path, language='en-IN'):
        """
        Convert audio recording to text
        Uses OpenAI Whisper or similar
        """
        result = whisper.transcribe(audio_path, language=language)
        return result['text'], result['confidence']

# Service 2: Sentiment Analysis
class SentimentAnalysisService:
    def analyze(self, text):
        """
        Detect emotion from text
        Returns: mood, confidence, keywords
        """
        # Use transformer model (BERT/RoBERTa)
        emotion = model.predict(text)
        return {
            'mood': emotion.label,
            'confidence': emotion.score,
            'sentiment_keywords': extract_keywords(text)
        }

# Service 3: NLP Summarization
class NLPSummarizationService:
    def summarize(self, text, length='short'):
        """
        Summarize diary entry content
        Uses transformer models
        """
        summary = summarizer(text, max_length=150)
        return summary

# Service 4: Vector Search
class VectorSearchService:
    def search(self, query, user_id, top_k=10):
        """
        Semantic search across user's diary
        Returns similar entries based on meaning
        """
        query_embedding = embed_text(query)
        results = vector_db.search(
            vector=query_embedding,
            filter={'user_id': user_id},
            top_k=top_k
        )
        return results

# Service 5: Question Answering
class QAService:
    def answer_question(self, question, user_id):
        """
        Answer questions about user's diary
        Example: "What was I happy about last week?"
        """
        similar_entries = vector_search(question, user_id)
        answer = qa_model.answer(question, similar_entries)
        return answer
```

---

---

## Data Flow

### User Registration & Login Flow

```
┌─────────────────────────────────────────────────────────────┐
│                  AUTHENTICATION FLOW                        │
└─────────────────────────────────────────────────────────────┘

1. USER ENTERS SERVER IP
   ├── App validates connectivity
   └── Saves baseurl globally

2. USER ENTERS EMAIL (LoginPage)
   ├── Calls: POST /api/login/
   │   └── Body: {"username": email}
   ├── Response: {"login_id": 123}
   └── Save login_id

3. USER ENTERS OTP
   ├── Calls: POST /api/verify_otp/
   │   └── Body: FormData{
   │       "email": email,
   │       "otp": otp,
   │       "login_id": 123
   │   }
   ├── Response: {"login_id": 123, "token": "abc123"}
   ├── Save auth token (SharedPreferences)
   └── Navigate to Dashboard

4. SUBSEQUENT API CALLS
   ├── Include Authorization header
   │   └── "Authorization: Bearer {token}"
   └── Fetch user data (profile, reminders, entries)
```

### Reminder Creation & Notification Flow

```
┌─────────────────────────────────────────────────────────────┐
│              REMINDER CREATION FLOW                         │
└─────────────────────────────────────────────────────────────┘

1. USER CREATES REMINDER
   ├── Input:
   │   ├── Reminder text
   │   ├── Date & Time
   │   └── Optional: Voice input (speech-to-text)
   │
   └── Validation

2. VOICE INPUT (Optional)
   ├── Request Microphone Permission
   ├── Record Audio
   ├── Convert Speech-to-Text
   │   └── Locale: en-IN / ml-IN
   └── Populate text field

3. SAVE TO BACKEND
   ├── POST /api/reminders/
   │   └── Body: {
   │       "title": "text",
   │       "date": "2026-01-12",
   │       "time": "14:30",
   │       "audio_file": (optional)
   │   }
   ├── Response: {"id": 456, "created_at": timestamp}
   └── Show success message

4. LOCAL NOTIFICATION SCHEDULING
   ├── Request Notification Permission
   ├── Schedule Local Notification
   │   ├── Title: Reminder text
   │   ├── Trigger Time: Date/Time
   │   └── Payload: reminder_id
   └── Background Notification Worker

5. AT SCHEDULED TIME
   ├── System triggers notification
   ├── User receives push notification
   └── Can tap to view/complete reminder
```

### Diary Entry Submission Flow

```
┌─────────────────────────────────────────────────────────────┐
│              DIARY ENTRY SUBMISSION FLOW                    │
└─────────────────────────────────────────────────────────────┘

1. USER CREATES ENTRY (HomePreviewScreen)
   ├── Input:
   │   ├── Entry title
   │   ├── Content
   │   ├── Mood/Sentiment
   │   ├── Tags/Categories
   │   └── Optional: Photo/Audio
   │
   └── Local Validation

2. VOICE INPUT FOR CONTENT
   ├── Record Audio
   ├── Speech-to-Text conversion
   └── Append to entry content

3. SAVE TO BACKEND
   ├── POST /api/entries/
   │   └── Body: FormData {
   │       "title": "...",
   │       "content": "...",
   │       "mood": "happy",
   │       "tags": ["work", "personal"],
   │       "media": [file1, file2],
   │       "date": "2026-01-12"
   │   }
   ├── Response: {"id": 789, "created_at": timestamp}
   └── Show success message

4. FETCH CALENDAR DATA
   ├── GET /api/entries/?date__month=1&date__year=2026
   ├── Parse response
   └── Display on calendar

5. CACHE LOCALLY
   ├── Store in device memory
   ├── Enable offline access
   └── Sync when online
```

---

## API Endpoints

### Authentication Endpoints

| Method | Endpoint | Body | Response |
|--------|----------|------|----------|
| POST | `/api/login/` | `{"username": email}` | `{"login_id": int}` |
| POST | `/api/verify_otp/` | `{"email", "otp", "login_id"}` | `{"login_id", "token"}` |
| POST | `/api/register/` | `{"email", "password", "name"}` | `{"user_id", "token"}` |
| POST | `/api/logout/` | `{}` | `{"status": "success"}` |

### Diary Entries Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/entries/` | List all entries (with pagination) |
| POST | `/api/entries/` | Create new entry |
| GET | `/api/entries/{id}/` | Get specific entry |
| PUT | `/api/entries/{id}/` | Update entry |
| DELETE | `/api/entries/{id}/` | Delete entry |
| GET | `/api/entries/?date={YYYY-MM-DD}` | Get entries by date |
| GET | `/api/entries/statistics/` | Get monthly statistics |

### Reminders Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/reminders/` | List all reminders |
| POST | `/api/reminders/` | Create reminder |
| GET | `/api/reminders/{id}/` | Get specific reminder |
| PUT | `/api/reminders/{id}/` | Update reminder |
| DELETE | `/api/reminders/{id}/` | Delete reminder |
| GET | `/api/reminders/upcoming/` | Get upcoming reminders |
| PATCH | `/api/reminders/{id}/complete/` | Mark as complete |

### Transactions Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/transactions/` | List all transactions |
| POST | `/api/transactions/` | Create transaction |
| GET | `/api/transactions/{id}/` | Get specific transaction |
| PUT | `/api/transactions/{id}/` | Update transaction |
| DELETE | `/api/transactions/{id}/` | Delete transaction |
| GET | `/api/transactions/summary/?month=1&year=2026` | Monthly summary |
| GET | `/api/transactions/analytics/` | Analytics data |

### Profile Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/profile/` | Get user profile |
| PUT | `/api/profile/` | Update profile |
| POST | `/api/profile/avatar/` | Upload profile picture |
| GET | `/api/profile/statistics/` | Get user statistics |

### Feedback Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| POST | `/api/complaints/` | Submit complaint |
| POST | `/api/feedback/` | Submit feedback |
| GET | `/api/complaints/` | Get submitted complaints (admin) |

---

## Database Schema

### Users Table
```sql
users
├── id (PK)
├── email (UNIQUE)
├── username
├── password_hash
├── full_name
├── phone
├── profile_picture_url
├── created_at
├── updated_at
└── is_active
```

### Diary Entries Table
```sql
diary_entries
├── id (PK)
├── user_id (FK → users)
├── title
├── content
├── mood (ENUM: happy, sad, angry, neutral, excited)
├── date
├── created_at
├── updated_at
├── is_favorite
└── tags (JSON Array)
```

### Reminders Table
```sql
reminders
├── id (PK)
├── user_id (FK → users)
├── title
├── description
├── reminder_date
├── reminder_time
├── is_completed
├── audio_file_url
├── created_at
├── updated_at
└── notification_sent (BOOLEAN)
```

### Transactions Table
```sql
transactions
├── id (PK)
├── user_id (FK → users)
├── title
├── amount (DECIMAL)
├── transaction_type (ENUM: income, expense)
├── category
├── date
├── notes
├── created_at
└── updated_at
```

### User Login Sessions Table
```sql
login_sessions
├── id (PK)
├── user_id (FK → users)
├── login_id (temp identifier)
├── otp
├── otp_expires_at
├── is_verified
├── created_at
└── token
```

### Media Files Table
```sql
media_files
├── id (PK)
├── user_id (FK → users)
├── entry_id (FK → diary_entries, nullable)
├── reminder_id (FK → reminders, nullable)
├── file_url
├── file_type (ENUM: image, audio, video)
├── file_size
└── created_at
```

---

## Authentication Flow

### Token-Based Authentication (JWT)

```
REQUEST FLOW:
1. Client sends credentials
2. Server validates
3. Server returns JWT token
4. Client stores token locally
5. Client includes token in all subsequent requests
   └── Header: "Authorization: Bearer {jwt_token}"
6. Server validates token
7. Request processed or rejected

TOKEN STRUCTURE:
{
  "user_id": 123,
  "email": "user@example.com",
  "exp": 1234567890,
  "iat": 1234567000,
  "token_type": "access"
}

PERMISSIONS:
├── Only user can access own data
├── Admin can access all data
└── Logout invalidates token
```

---

## Technology Stack

### Frontend Stack
```
Framework:        Flutter 3.x
Language:         Dart 3.x
State:            StatefulWidget (Provider recommended)
HTTP:             Dio 5.9.0
Localization:     intl 0.20.2 + flutter_localizations
UI:               Material Design 3
Charts:           fl_chart 1.1.1
Calendar:         table_calendar 3.2.0
Notifications:    flutter_local_notifications 19.5.0
Audio:            record 6.1.2, speech_to_text 7.0.0
Permissions:      permission_handler 12.0.1
Fonts:            google_fonts 6.3.2
Timezone:         timezone 0.10.1
```

### Backend Stack (Assumed - Based on API patterns)
```
Framework:        Django 4.x / Django REST Framework
Language:         Python 3.9+
Database:         PostgreSQL / SQLite
ORM:              Django ORM
Authentication:   JWT (djangorestframework-simplejwt)
Email:            Django Email Backend / Celery
File Storage:     AWS S3 / Local Storage
Notifications:    Django Signals / Celery Tasks
CORS:             django-cors-headers
```

### Development Tools
```
Version Control:  Git
Build System:     Gradle (Android), Xcode (iOS)
Package Manager:  Pub (Dart)
IDE:              VS Code / Android Studio / Xcode
Testing:          Flutter Test / pytest
CI/CD:            GitHub Actions / Jenkins (assumed)
```

---

## Deployment Architecture

### Frontend Deployment

```
DEVELOPMENT
├── Local Machine
├── Hot Reload/Restart
└── Chrome DevTools

STAGING
├── Build Release APK (Android)
├── Build IPA (iOS)
├── Build Web
└── TestFlight / Google Play Beta

PRODUCTION
├── Google Play Store (Android)
├── Apple App Store (iOS)
├── Web: Firebase Hosting / CDN
└── Version Management & Auto-Update
```

### Backend Deployment

```
DEVELOPMENT
├── Local Django Server
│   └── python manage.py runserver
├── SQLite Database
└── Local File Storage

STAGING
├── Docker Container
├── PostgreSQL Database
├── Reverse Proxy (Nginx)
└── Cloud Storage (AWS S3)

PRODUCTION
├── Docker / Kubernetes
├── Load Balancer
├── PostgreSQL Managed Service
├── CDN for Static Files
├── Auto-scaling
└── Monitoring & Logging
```

### Network Communication

```
┌─────────────────────┐
│   Mobile App        │
└──────────┬──────────┘
           │
           │ HTTPS Request
           │ (Encrypted)
           │
           ▼
┌─────────────────────────────────┐
│   Network (Internet)            │
│   - TLS/SSL Encryption          │
│   - Certificate Pinning         │
└──────────┬──────────────────────┘
           │
           ▼
┌─────────────────────────────────┐
│   Backend Server                │
│   - IP: {configured in app}     │
│   - Port: {usually 8000/443}    │
│   - Rate Limiting               │
│   - Request Validation          │
└─────────────────────────────────┘
```

---

## Error Handling & Resilience

### Frontend Error Handling

```
Try-Catch Blocks
├── Network Errors
│   ├── DioException handling
│   ├── Connection timeout
│   └── Show user-friendly message
│
├── Validation Errors
│   ├── Form validation
│   └── Show error snackbars
│
├── Permission Errors
│   ├── Microphone access denied
│   ├── Camera access denied
│   └── Request permission again
│
└── State Errors
    ├── Null pointer handling
    └── Data initialization
```

### Backend Error Handling

```
Response Status Codes
├── 200 OK - Success
├── 201 Created - Resource created
├── 400 Bad Request - Validation error
├── 401 Unauthorized - Invalid token
├── 403 Forbidden - No permission
├── 404 Not Found - Resource not found
├── 500 Server Error - Internal error
└── Rate Limiting (429 Too Many Requests)

Error Response Format
{
  "error": "Error message",
  "code": "ERROR_CODE",
  "details": {...}
}
```

---

## Security Considerations

### Frontend Security
```
✓ Token Storage: Secure SharedPreferences
✓ HTTPS Only: No plain HTTP
✓ Certificate Pinning: Validate SSL certificates
✓ Input Validation: Sanitize user input
✓ Permissions: Request minimal required permissions
✓ Logout: Clear tokens and cached data
✓ Session Timeout: Auto-logout after inactivity
```

### Backend Security
```
✓ JWT Validation: Verify token signature
✓ CORS: Allow only trusted domains
✓ Rate Limiting: Prevent brute force attacks
✓ SQL Injection Prevention: Use ORM/Parameterized queries
✓ HTTPS: Enforce TLS 1.2+
✓ Input Validation: Server-side validation
✓ Password Hashing: bcrypt / Argon2
✓ Data Encryption: Encrypt sensitive data at rest
✓ Audit Logging: Log all access attempts
```

---

## Scalability & Performance

### Frontend Optimization
```
✓ Lazy Loading: Load screens on demand
✓ Image Compression: Optimize media files
✓ Pagination: Fetch data in chunks
✓ Caching: Cache API responses locally
✓ State Management: Minimize rebuilds
✓ Code Splitting: Separate feature bundles
```

### Backend Optimization
```
✓ Database Indexing: Index frequently queried fields
✓ Pagination: Limit response size
✓ Caching: Redis for session/data caching
✓ CDN: Distribute static files
✓ Load Balancing: Distribute requests
✓ Database Replication: Master-slave setup
✓ Monitoring: Track performance metrics
✓ Auto-scaling: Scale based on demand
```

---

## Future Enhancements

```
Phase 2:
├── Cloud Sync (Firebase/iCloud)
├── Offline-First Architecture
├── End-to-End Encryption
├── Dark Mode
├── Push Notifications (FCM)
└── Social Sharing

Phase 3:
├── AI Sentiment Analysis
├── Mood Prediction
├── Smart Recommendations
├── Multi-device Sync
├── Backup & Restore
└── Advanced Analytics

Phase 4:
├── Wearable Integration (Apple Watch, Wear OS)
├── Voice Assistant Integration
├── AR Features
├── Collaborative Journaling
└── Advanced Sync Strategies
```

---

## Documentation & References

- **Frontend**: [Flutter Documentation](https://flutter.dev/docs)
- **Backend**: [Django REST Framework](https://www.django-rest-framework.org/)
- **Mobile**: [Android Developers](https://developer.android.com/), [Apple Developer](https://developer.apple.com/)
- **Architecture**: [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

---

**Last Updated**: January 12, 2026
**Version**: 1.0
