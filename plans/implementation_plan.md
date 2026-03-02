# Implementation Plan: Okah Thmey Production Features

## Overview
This plan outlines the steps to transform Okah Thmey from a prototype with mock data to a production-ready job portal app with full functionality.

---

## Phase 1: Backend API Layer

### 1.1 Create API Client Service
- Create `lib/services/api_client.dart`
- Implement HTTP client with base URL configuration
- Add request/response interceptors
- Handle authentication tokens
- Error handling and retry logic

### 1.2 Define API Endpoints
| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/auth/login` | POST | User login |
| `/auth/register` | POST | User registration |
| `/auth/refresh` | POST | Token refresh |
| `/jobs` | GET | List all jobs |
| `/jobs` | POST | Create job (employer) |
| `/jobs/{id}` | GET | Get job details |
| `/jobs/{id}` | PUT | Update job |
| `/jobs/{id}` | DELETE | Delete job |
| `/applications` | GET | List applications |
| `/applications` | POST | Submit application |
| `/applications/{id}` | DELETE | Withdraw application |
| `/users/profile` | GET/PUT | User profile |
| `/resumes` | GET/POST | Manage resumes |
| `/resumes/upload` | POST | Upload resume file |
| `/messages` | GET | List conversations |
| `/messages/{id}` | GET | Get messages |
| `/messages` | POST | Send message |
| `/notifications` | GET | List notifications |

---

## Phase 2: Real User Authentication

### 2.1 Update Auth Service
- Replace mock logic in `lib/services/auth_service.dart`
- Connect to `/auth/login` and `/auth/register` endpoints
- Implement token storage (secure storage package)
- Add token refresh mechanism
- Implement logout with token clearing

### 2.2 Add Password Security
- Hash passwords on registration (via backend)
- Add password validation rules
- Implement "Forgot Password" flow

### 2.3 User Session Management
- Check token validity on app start
- Auto-login with stored token
- Handle session expiry gracefully

---

## Phase 3: Job Posting (Employer Feature)

### 3.1 Create Job Posting Screen
- New screen: `lib/screens/employer/create_job_screen.dart`
- Form fields: title, description, requirements, salary, location, category
- Draft save functionality
- Preview before posting

### 3.2 Update Employer Services
- Add job creation in `JobService`
- Add job editing/deleting
- Add job status management (active/closed/draft)

### 3.3 Employer Dashboard Enhancement
- Add post new job button
- Show more detailed analytics
- Add job performance metrics

---

## Phase 4: Resume Upload Feature

### 4.1 Add File Picker Package
```yaml
dependencies:
  file_picker: ^8.0.0
```

### 4.2 Update Resume Service
- Implement file selection
- Add file type validation (PDF, DOCX)
- Add file size validation (max 10MB)
- Connect to upload endpoint

### 4.3 Resume Management Screens
- List all uploaded resumes
- Set default resume
- Delete resume
- View resume details

### 4.4 Application Integration
- Auto-attach selected resume when applying
- Allow changing resume before submit

---

## Phase 5: Push Notifications

### 5.1 Add Firebase/Firebase Cloud Messaging
```yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_messaging: ^14.7.0
```

### 5.2 Configure Push Notifications
- Create `lib/services/notification_service.dart`
- Request notification permissions
- Handle foreground/background messages
- Store FCM token on server

### 5.3 Notification Types
- New job matches
- Application status updates
- New messages from recruiters
- Job alerts based on preferences

### 5.4 Local Notifications
- For in-app reminders
- Scheduled notification checks

---

## Phase 6: Real-Time Messaging

### 6.1 Add WebSocket Package
```yaml
dependencies:
  web_socket_channel: ^2.4.0
```

### 6.2 Create Chat Service
- New: `lib/services/chat_service.dart`
- Implement WebSocket connection
- Handle message sending/receiving
- Implement reconnection logic

### 6.3 Create Chat Screens
- Conversation list screen
- Individual chat screen
- Message bubbles (sent/received)
- Typing indicators
- Read receipts

### 6.4 Chat Features
- Send text messages
- View chat history
- Online/offline status
- Unread message count

---

## Phase 7: Update Existing Services

### 7.1 Refactor All Services
- Replace all mock data calls with API calls
- Add loading states
- Add error handling
- Add retry mechanisms

### 7.2 Update Screens
- Add loading indicators
- Add empty states
- Add error states
- Add pull-to-refresh

### 7.3 State Management
- Consider adding Provider/RiverPod/Bloc
- Add global app state
- User state management

---

## Implementation Order

```
Week 1: Backend API Layer
├── Create API client
├── Define endpoints
└── Test API calls

Week 2: Real Authentication  
├── Update AuthService
├── Add secure storage
└── Session management

Week 3: Job Posting
├── Create job form
├── Update employer screens
└── Job CRUD operations

Week 4: Resume Upload
├── Add file picker
├── Upload functionality
└── Resume management

Week 5: Push Notifications
├── Firebase setup
├── Notification service
└── Handle notifications

Week 6: Messaging
├── WebSocket setup
├── Chat screens
└── Real-time features

Week 7-8: Polish
├── Error handling
├── Loading states
├── Testing
└── Bug fixes
```

---

## Required Packages

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  url_launcher: ^6.3.1
  
  # Networking
  http: ^1.2.0
  
  # State Management (choose one)
  provider: ^6.1.0
  # riverpod: ^2.4.0
  # flutter_bloc: ^8.1.0
  
  # Storage
  shared_preferences: ^2.2.0
  flutter_secure_storage: ^9.0.0
  
  # File Handling
  file_picker: ^8.0.0
  path_provider: ^2.1.0
  
  # Push Notifications
  firebase_core: ^2.24.0
  firebase_messaging: ^14.7.0
  
  # Real-time Messaging
  web_socket_channel: ^2.4.0
  
  # UI Enhancements
  shimmer: ^3.0.0
  cached_network_image: ^3.3.0
  
  # Utilities
  intl: ^0.19.0
  uuid: ^4.2.0
```

---

## Testing Checklist

- [ ] User can register new account
- [ ] User can login/logout
- [ ] Job seeker can browse jobs
- [ ] Job seeker can save jobs
- [ ] Job seeker can apply with resume
- [ ] Employer can post new job
- [ ] Employer can view applicants
- [ ] Resume upload works
- [ ] Push notifications received
- [ ] Messages sent/received in real-time
- [ ] App handles offline gracefully
- [ ] Error states displayed properly
