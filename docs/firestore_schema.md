# Firestore Database Schema - Production Ready

## Collections Overview

```
/users                    # User profiles
  /{user_id}             # Document ID = Firebase Auth UID
  
/employers               # Employer profiles
  /{employer_id}         # Document ID = Firebase Auth UID
  
/companies               # Company information
  /{company_id}          # Auto-generated document ID
    jobs[subcollection]  # Subcollection of jobs
  
/jobs                    # Job listings
  /{job_id}              # Auto-generated document ID
  
/categories              # Job categories
  /{category_id}        # Auto-generated document ID
  
/applications            # Job applications
  /{application_id}     # Auto-generated document ID
  
/saved_jobs             # User saved jobs
  /{saved_job_id}       # Auto-generated document ID
  
/resumes                # User resumes
  /{resume_id}          # Auto-generated document ID
  
/notifications          # User notifications
  /{notification_id}   # Auto-generated document ID
```

## Collection Details

### 1. users/{user_id}
```json
{
  "uid": "firebase_auth_uid",
  "email": "user@example.com",
  "display_name": "John Doe",
  "phone": "+855 12 345 678",
  "role": "job_seeker",  // "job_seeker" | "employer"
  "profile_image_url": "https://...",
  "headline": "Senior Developer",
  "bio": "About me...",
  "location": "Phnom Penh, Cambodia",
  "skills": ["Flutter", "Dart", "Firebase"],
  "resume_url": "https://firebasestorage...",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "is_profile_complete": false,
  "is_email_verified": false
}
```

### 2. employers/{employer_id}
```json
{
  "uid": "firebase_auth_uid",
  "email": "employer@company.com",
  "display_name": "John Employer",
  "company_id": "company_doc_id",
  "role": "employer",
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "is_verified": false
}
```

### 3. companies/{company_id}
```json
{
  "name": "Tech Company",
  "description": "Leading tech company in Cambodia",
  "industry": "Technology",
  "company_size": "50-200",
  "location": "Phnom Penh",
  "website": "https://company.com",
  "logo_url": "https://...",
  "cover_image_url": "https://...",
  "employer_id": "employer_uid",
  "founded_year": 2020,
  "is_verified": false,
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z"
}
```

### 4. jobs/{job_id}
```json
{
  "title": "Senior Flutter Developer",
  "description": "Job description...",
  "requirements": ["5+ years experience", "Flutter expertise"],
  "benefits": ["Health insurance", "Remote work"],
  "salary_min": 1500,
  "salary_max": 3000,
  "salary_currency": "USD",
  "salary_type": "monthly",  // "hourly" | "monthly" | "yearly"
  "location": "Phnom Penh, Cambodia",
  "job_type": "full_time",   // "full_time" | "part_time" | "contract" | "internship"
  "work_mode": "onsite",      // "onsite" | "remote" | "hybrid"
  "experience_level": "senior", // "entry" | "mid" | "senior" | "lead"
  "category_id": "category_doc_id",
  "company_id": "company_doc_id",
  "employer_id": "employer_uid",
  "status": "active",         // "active" | "closed" | "draft"
  "application_count": 0,
  "view_count": 0,
  "is_featured": false,
  "is_urgent": false,
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "expires_at": "2024-12-31T23:59:59Z"
}
```

### 5. categories/{category_id}
```json
{
  "name": "Software Development",
  "name_km": "ការអភិវឌ្ឍន៍សំណាង",
  "icon": "code",
  "slug": "software-development",
  "job_count": 150,
  "is_active": true,
  "sort_order": 1,
  "created_at": "2024-01-01T00:00:00Z"
}
```

### 6. applications/{application_id}
```json
{
  "job_id": "job_doc_id",
  "job_title": "Senior Flutter Developer",
  "company_name": "Tech Company",
  "user_id": "user_uid",
  "user_name": "John Doe",
  "user_email": "john@example.com",
  "user_phone": "+855 12 345 678",
  "resume_url": "https://firebasestorage...",
  "cover_letter": "Dear Hiring Manager...",
  "status": "pending",  // "pending" | "reviewing" | "shortlisted" | "interview" | "rejected" | "withdrawn"
  "employer_id": "employer_uid",
  "applied_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z",
  "notes": "Internal notes from employer",
  "interview_date": "2024-01-15T10:00:00Z"
}
```

### 7. saved_jobs/{saved_job_id}
```json
{
  "user_id": "user_uid",
  "job_id": "job_doc_id",
  "saved_at": "2024-01-01T00:00:00Z",
  "notes": "Want to apply later"
}
```

### 8. resumes/{resume_id}
```json
{
  "user_id": "user_uid",
  "title": "Software Engineer Resume",
  "file_url": "https://firebasestorage...",
  "file_name": "resume_2024.pdf",
  "file_size": 1048576,
  "file_type": "application/pdf",
  "is_default": true,
  "created_at": "2024-01-01T00:00:00Z",
  "updated_at": "2024-01-01T00:00:00Z"
}
```

### 9. notifications/{notification_id}
```json
{
  "user_id": "user_uid",
  "type": "application_status",  // "application_status" | "job_match" | "job_alert" | "system"
  "title": "Application Update",
  "body": "Your application has been reviewed",
  "data": {
    "job_id": "job_doc_id",
    "application_id": "application_doc_id"
  },
  "is_read": false,
  "created_at": "2024-01-01T00:00:00Z"
}
```

## Indexes (firestore.indexes.json)
```json
{
  "indexes": [
    {
      "collectionGroup": "jobs",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "status", "order": "ASC"},
        {"fieldPath": "created_at", "order": "DESC"}
      ]
    },
    {
      "collectionGroup": "jobs",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "category_id", "order": "ASC"},
        {"fieldPath": "status", "order": "ASC"},
        {"fieldPath": "created_at", "order": "DESC"}
      ]
    },
    {
      "collectionGroup": "applications",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "user_id", "order": "ASC"},
        {"fieldPath": "applied_at", "order": "DESC"}
      ]
    },
    {
      "collectionGroup": "applications",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "job_id", "order": "ASC"},
        {"fieldPath": "applied_at", "order": "DESC"}
      ]
    }
  ]
}
```

## Security Rules (firestore.rules)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isEmployer() {
      return isAuthenticated() && 
        get(/databases/$(database)/documents/employers/$(request.auth.uid)).data.role == 'employer';
    }
    
    function isJobSeeker() {
      return isAuthenticated() && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'job_seeker';
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function isEmployerOfJob() {
      return isAuthenticated() && 
        request.auth.uid == resource.data.employer_id;
    }
    
    // Users can read any profile, but only update their own
    match /users/{userId} {
      allow read: if true;
      allow write: if isOwner(userId);
    }
    
    // Employers
    match /employers/{employerId} {
      allow read: if true;
      allow write: if isOwner(employerId);
    }
    
    // Companies - employers can manage their own companies
    match /companies/{companyId} {
      allow read: if true;
      allow create: if isEmployer();
      allow update, delete: if isAuthenticated() && resource.data.employer_id == request.auth.uid;
    }
    
    // Jobs - employers can manage their own, all can read active
    match /jobs/{jobId} {
      allow read: if resource.data.status == 'active' || isAuthenticated();
      allow create: if isEmployer();
      allow update, delete: if isEmployerOfJob();
    }
    
    // Applications
    match /applications/{applicationId} {
      allow read: if isAuthenticated() && 
        (resource.data.user_id == request.auth.uid || resource.data.employer_id == request.auth.uid);
      allow create: if isJobSeeker();
      allow update: if isAuthenticated() && 
        (resource.data.user_id == request.auth.uid || resource.data.employer_id == request.auth.uid);
    }
    
    // Saved Jobs
    match /saved_jobs/{savedJobId} {
      allow read: if isAuthenticated() && resource.data.user_id == request.auth.uid;
      allow create, delete: if isAuthenticated() && request.data.user_id == request.auth.uid;
    }
    
    // Resumes
    match /resumes/{resumeId} {
      allow read: if isAuthenticated() && resource.data.user_id == request.auth.uid;
      allow create, update, delete: if isAuthenticated() && resource.data.user_id == request.auth.uid;
    }
    
    // Notifications
    match /notifications/{notificationId} {
      allow read, update: if isAuthenticated() && resource.data.user_id == request.auth.uid;
      allow create: if isAuthenticated();
    }
    
    // Categories - public read only
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if false; // Admin only via Firebase Admin SDK
    }
  }
}
```

## Data Flow

### Job Seeker Flow:
1. Sign up/Login → User document created in `users` collection
2. Upload Resume → Resume stored in Firebase Storage, metadata in `resumes` collection
3. Browse Jobs → Query `jobs` collection (status = active)
4. Save Job → Document added to `saved_jobs` collection
5. Apply for Job → Document added to `applications` collection
6. Receive Notifications → Notifications stored in `notifications` collection

### Employer Flow:
1. Sign up/Login → User + Employer documents created
2. Create Company → Document added to `companies` collection
3. Post Job → Document added to `jobs` collection with company reference
4. View Applications → Query `applications` collection by employer_id
5. Update Application Status → Update document in `applications` collection

### Key Relationships:
- `jobs.company_id` → `companies.company_id`
- `jobs.employer_id` → `employers.employer_id`
- `applications.job_id` → `jobs.job_id`
- `applications.user_id` → `users.user_id`
- `saved_jobs.user_id` → `users.user_id`
- `saved_jobs.job_id` → `jobs.job_id`
