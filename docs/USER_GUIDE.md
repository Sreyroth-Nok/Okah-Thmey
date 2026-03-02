# Okah Thmey - Job Portal App User Guide

## Table of Contents
1. [Project Overview](#project-overview)
2. [Technology Stack](#technology-stack)
3. [Project Structure](#project-structure)
4. [Features & User Flow](#features--user-flow)
5. [Database Schema](#database-schema)
6. [Setup Instructions](#setup-instructions)
7. [Building & Running](#building--running)

---

## Project Overview

**Okah Thmey** is a mobile job portal application built with Flutter and Firebase. It connects job seekers with employers in Cambodia, allowing users to browse jobs, apply for positions, and manage their applications. Employers can post jobs, manage applicants, and track applications.

### Target Audience
- **Job Seekers**: People looking for employment opportunities
- **Employers**: Companies looking to hire talent

---

## Technology Stack

### Frontend
- **Flutter**: Cross-platform mobile framework (Dart)
- **Material Design 3**: UI components

### Backend (Firebase)
| Service | Purpose |
|---------|---------|
| Firebase Auth | User authentication (email/password) |
| Cloud Firestore | NoSQL database |
| Firebase Storage | File storage (resumes, company logos) |
| Firebase Messaging | Push notifications |

### Key Dependencies
```yaml
firebase_core: ^3.12.1
firebase_auth: ^5.5.2
cloud_firestore: ^5.6.6
firebase_storage: ^12.4.4
firebase_messaging: ^15.2.4
flutter_local_notifications: ^18.0.1
file_picker: ^8.0.0
shared_preferences: ^2.3.5
```

---

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── l10n/                     # Localization (English & Khmer)
├── models/                   # Data models
│   ├── job_model.dart
│   ├── user_model.dart
│   ├── company_model.dart
│   ├── application_model.dart
│   ├── category_model.dart
│   ├── saved_job_model.dart
│   ├── resume_model.dart
│   └── notification_model.dart
├── screens/                  # UI screens
│   ├── auth/                 # Login, Signup, Auth selection
│   ├── home/                 # Discovery, Home tabs
│   ├── jobs/                 # Job listing, details, apply
│   ├── employer/             # Employer dashboard, create job
│   ├── profile/              # User profile, resume management
│   ├── notifications/        # User notifications
│   ├── messages/             # In-app messaging
│   └── settings/             # App settings
├── services/                 # Business logic
│   ├── firebase_auth_service.dart
│   ├── firebase_job_service.dart
│   ├── firebase_application_service.dart
│   ├── firebase_saved_job_service.dart
│   ├── firebase_storage_service.dart
│   └── firebase_notification_service.dart
├── theme/                    # App theming
│   └── app_theme.dart
└── utils/                    # Utilities
    └── alert_service.dart
```

---

## Features & User Flow

### For Job Seekers

#### 1. Authentication
- **Sign Up**: Create account with email/password
- **Login**: Authenticate with credentials
- **Guest Mode**: Browse jobs without account (limited features)

#### 2. Job Discovery
```
Home Screen → Discovery Tab
├── Browse featured jobs
├── Filter by category
├── Search by keyword
├── Filter by location/posted date
└── View job details
```

#### 3. Job Application
```
Job Detail → Apply Button
├── Fill application form
│   ├── Full Name
│   ├── Email
│   ├── Phone Number
│   ├── Upload Resume (PDF/DOCX)
│   └── Cover Letter
├── Submit application
└── Receive confirmation
```

#### 4. Application Management
```
Profile → My Applications
├── View all applied jobs
├── Check application status
│   ├── Pending
│   ├── Reviewing
│   ├── Shortlisted
│   ├── Interview
│   ├── Rejected
│   └── Withdrawn
└── Withdraw application
```

#### 5. Saved Jobs
```
Job Detail → Bookmark Icon
Profile → Saved Jobs
├── View saved positions
├── Remove from saved
└── Apply later
```

#### 6. Profile Management
```
Profile Screen
├── View/Edit profile
│   ├── Display name
│   ├── Headline
│   ├── Bio
│   ├── Location
│   └── Skills
├── Upload Resume
├── Create Resume
└── Settings
    ├── Language (English/Khmer)
    ├── Notifications
    └── Account
```

### For Employers

#### 1. Authentication
- Employer account creation (same as job seeker, role assigned)
- Login with credentials

#### 2. Company Management
- Create company profile
- Add company details (name, description, location, website)

#### 3. Job Posting
```
Employer Dashboard → Post Job
├── Job Name
├── Category Title
├── Company selection
├── Job Type (Full-time/Part-time/Contract/Internship)
├── Work Mode (On-site/Remote/Hybrid)
├── Experience Level
├── Location
├── Salary Range (Min/Max)
├── Job Description
├── Requirements (list)
├── Benefits (list)
└── Publish
```

#### 4. Application Management
```
Employer Dashboard → Applicants
├── View all applications
├── Filter by job
├── View applicant details
│   ├── Resume
│   ├── Contact info
│   └── Cover letter
├── Update status
│   ├── Pending → Reviewing
│   ├── Reviewing → Shortlisted
│   ├── Shortlisted → Interview
│   └── Rejected
└── Schedule interview
```

---

## Database Schema

### Collections Overview

```
/users              # Job seeker profiles
/employers          # Employer profiles
/companies         # Company information
/jobs              # Job listings
/categories        # Job categories
/applications      # Job applications
/saved_jobs        # User saved jobs
/resumes           # User resumes
/notifications     # Push notifications
```

### Key Fields

#### Jobs Collection
| Field | Type | Description |
|-------|------|-------------|
| id | String | Auto-generated document ID |
| title | String | Job title |
| description | String | Job description |
| requirements | List | Array of requirements |
| benefits | List | Array of benefits |
| salary_min | double | Minimum salary |
| salary_max | double | Maximum salary |
| location | String | Job location |
| job_type | String | full_time/part_time/contract/internship |
| work_mode | String | onsite/remote/hybrid |
| experience_level | String | entry/mid/senior/lead |
| category_id | String | Category reference |
| company_id | String | Company reference |
| employer_id | String | Employer user ID |
| status | String | active/closed/draft |
| application_count | int | Number of applications |
| created_at | DateTime | Creation timestamp |

#### Applications Collection
| Field | Type | Description |
|-------|------|-------------|
| job_id | String | Referenced job |
| job_title | String | Denormalized job title |
| company_name | String | Denormalized company |
| user_id | String | Applicant user ID |
| user_name | String | Applicant name |
| user_email | String | Applicant email |
| user_phone | String | Applicant phone |
| resume_url | String | Resume file URL |
| cover_letter | String | Cover letter |
| status | String | pending/reviewing/shortlisted/interview/rejected |
| employer_id | String | Job poster ID |
| applied_at | DateTime | Application timestamp |

---

## Setup Instructions

### Prerequisites
1. **Flutter SDK** (v3.10+)
2. **Node.js** (for Firebase CLI)
3. **Firebase Account**

### Step 1: Clone & Install Dependencies
```bash
# Clone the project
git clone <repository-url>
cd okah_thmey

# Get Flutter dependencies
flutter pub get
```

### Step 2: Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create new project: `job-portal-app`
3. Enable Firestore, Authentication, Storage

#### Configure Android
1. Download `google-services.json` from Firebase
2. Place in: `android/app/google-services.json`

#### Configure iOS
1. Download `GoogleService-Info.plist` from Firebase
2. Place in: `ios/Runner/GoogleService-Info.plist`

### Step 3: Firestore Security Rules

Create `firestore.rules` in your Firebase project:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Users - read all, write own
    match /users/{userId} {
      allow read: if true;
      allow write: if request.auth.uid == userId;
    }
    
    // Jobs - read active, write own
    match /jobs/{jobId} {
      allow read: if resource.data.status == 'active' || isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && resource.data.employer_id == request.auth.uid;
    }
    
    // Applications
    match /applications/{applicationId} {
      allow read: if isAuthenticated() && 
        (resource.data.user_id == request.auth.uid || resource.data.employer_id == request.auth.uid);
      allow create: if isAuthenticated();
    }
    
    // Saved Jobs
    match /saved_jobs/{savedJobId} {
      allow read, create, delete: if isAuthenticated() && resource.data.user_id == request.auth.uid;
    }
    
    // Categories - public read
    match /categories/{categoryId} {
      allow read: if true;
    }
  }
}
```

### Step 4: Seed Categories

Add initial categories to Firestore:

```
Collection: categories
├── id: "1"
│   name: "Technology"
│   name_km: "បnology"
│   sort_order: 1
├── id: "2"
│   name: "Design"
│   name_km: "ឌេស"
│   sort_order: 2
├── id: "3"
│   name: "Marketing"
│   name_km: "ទីផ្សា"
│   sort_order: 3
... (add more as needed)
```

---

## Building & Running

### Development Build
```bash
# Run on connected device/emulator
flutter run
```

### Build APK (Android)
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

### Build iOS
```bash
# For simulator
flutter build ios --simulator --no-codesign

# For App Store
flutter build ios --release
```

---

## App Screenshots Flow

```
┌─────────────────────────────────────────────┐
│                 AUTH FLOW                    │
├─────────────────────────────────────────────┤
│                                             │
│   [Welcome] ─────► [Login]                  │
│       │              │                       │
│       │              ▼                       │
│       ▼         [Signup]                     │
│   [Guest]                                     │
│       │                                       │
└───────┼───────────────────────────────────────┘
        │
        ▼
┌─────────────────────────────────────────────┐
│              MAIN APP TABS                   │
├─────────────────────────────────────────────┤
│  [Home]  [Search]  [Applications]  [Profile]│
│    │         │            │            │    │
│    ▼         ▼            ▼            ▼    │
│ Discovery  Jobs      My Apps      Settings  │
│                                                 
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│            JOB SEEKER FLOW                   │
├─────────────────────────────────────────────┤
│                                             │
│ Browse Jobs ──► Job Detail ──► Apply        │
│     │               │              │        │
│     │               ▼              ▼        │
│     └────────► Save Job        Success      │
│                                      │       │
│                                      ▼       │
│                              My Applications │
│                                      │       │
│                                      ▼       │
│                              Application Detail│
│                                      │       │
│                                      ▼       │
│                                  Withdraw     │
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│             EMPLOYER FLOW                    │
├─────────────────────────────────────────────┤
│                                             │
│ Employer Dashboard ──► Post Job             │
│        │                   │                │
│        │                   ▼                │
│        └─────────────── My Jobs              │
│                         │                    │
│                         ▼                    │
│                    View Applicants           │
│                         │                    │
│                         ▼                    │
│                   Applicant Details          │
│                         │                    │
│                         ▼                    │
│                   Update Status              │
└─────────────────────────────────────────────┘
```

---

## Troubleshooting

### Common Issues

#### 1. "Query requires an index" error
- **Solution**: The app now uses local filtering to avoid index requirements. If you still see this, create the index via the Firebase Console link provided in the error.

#### 2. Authentication errors
- **Check**: Ensure Firebase Auth is enabled in Console
- **Email/password**: Enable Email/Password provider

#### 3. Storage errors
- **Check**: Ensure Firebase Storage rules allow authenticated users

#### 4. App won't compile
- **Run**: `flutter clean && flutter pub get`
- **Check**: `flutter analyze` for errors

---

## Support & Contributing

For issues or questions:
1. Check the Firebase Console for error logs
2. Review the code in `/lib/services`
3. Check Firestore security rules

---

*Document Version: 1.0*  
*Last Updated: 2026-03-02*
