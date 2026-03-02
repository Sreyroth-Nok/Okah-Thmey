# AI Interview Coach - Implementation Plan

## 1. Feature Overview

**AI Interview Coach** is an in-app chat assistant that helps users prepare for job interviews by:
- Providing interview tips and strategies
- Suggesting answers to common interview questions
- Giving feedback on interview techniques
- Offering industry-specific advice
- Helping with salary negotiation tips

## 2. Architecture Design

```mermaid
graph TB
    subgraph Flutter_App
        UI[Interview Coach Screen]
        SC[Service Layer]
        Cache[(Local Cache)]
    end
    
    subgraph AI_Integration
        API[AI API Service]
        Prompt[Prompt Engineering]
    end
    
    subgraph Backend
        Firebase[Firestore - Chat History]
    end
    
    UI --> SC
    SC --> API
    SC --> Cache
    SC --> Firebase
    API --> Prompt
```

## 3. AI Provider Options

| Provider | Pros | Cons | Cost |
|----------|------|------|------|
| **Google Gemini** | Free tier, good quality, multi-language | Rate limits | Free tier available |
| **OpenAI GPT-4** | Best quality, well-documented | Paid, requires API key | Pay-per-token |
| **Claude** | Excellent reasoning, helpful | Less known | Free tier available |
| **Firebase Genkit** | Integrated with Firebase | Newer, less docs | Free tier available |

**Recommendation**: Start with **Google Gemini** (free tier, supports Khmer & English)

## 4. Data Models

### Message Model
```dart
class ChatMessage {
  String id;
  String role;        // 'user' | 'assistant'
  String content;
  DateTime timestamp;
  String? context;    // Optional: job title, industry
}
```

### Conversation Model
```dart
class InterviewConversation {
  String id;
  String userId;
  List<ChatMessage> messages;
  String? focusArea;  // 'technical', 'behavioral', 'salary', etc.
  DateTime createdAt;
  DateTime updatedAt;
}
```

## 5. UI/UX Design

### Screen Structure
```
Interview Coach Screen
├── Header
│   ├── Title: "AI Interview Coach"
│   └── Focus Area Selector (dropdown)
├── Chat Messages List
│   ├── User Message Bubble (right-aligned)
│   ├── AI Message Bubble (left-aligned)
│   └── Typing Indicator (when AI is responding)
└── Input Area
    ├── TextField
    ├── Quick Tips Buttons
    └── Send Button
```

### Quick Tips Buttons
- "Common Questions"
- "Body Language Tips"
- "STAR Method"
- "Salary Negotiation"
- "Thank You Notes"

## 6. Implementation Steps

### Phase 1: Setup & Infrastructure
- [ ] Add required dependencies (http, shared_preferences)
- [ ] Create AI service abstraction layer
- [ ] Implement Gemini API integration
- [ ] Add environment variable for API key

### Phase 2: Data Layer
- [ ] Create ChatMessage model
- [ ] Create InterviewConversation model
- [ ] Implement Firestore service for chat history
- [ ] Add local caching for offline access

### Phase 3: UI Implementation
- [ ] Create InterviewCoachScreen
- [ ] Build chat bubble widgets
- [ ] Implement message input area
- [ ] Add quick tips button chips
- [ ] Add loading/typing indicators

### Phase 4: AI Integration
- [ ] Implement prompt engineering for interview context
- [ ] Add context awareness (user's target job/industry)
- [ ] Handle rate limiting and errors gracefully
- [ ] Add conversation history context

### Phase 5: Polish
- [ ] Add conversation history list
- [ ] Implement "New Conversation" feature
- [ ] Add localization support (EN/KH)
- [ ] Optimize for performance

## 7. Sample Prompts

### System Prompt
```
You are an AI Career Coach specializing in interview preparation. 
You help job seekers in Cambodia and globally with:
- Interview tips and strategies
- Common interview questions and answers
- Body language and presentation advice
- STAR method guidance
- Salary negotiation tips
- Industry-specific advice

Be encouraging, professional, and provide actionable advice.
Keep responses concise but helpful. Use bullet points when appropriate.
```

### Example User Messages
- "What are common interview questions for a software developer?"
- "How do I answer 'Tell me about yourself'?"
- "Tips for salary negotiation?"
- "What should I wear for an interview?"

## 8. Dependencies Needed

```yaml
dependencies:
  http: ^1.1.0              # API calls
  shared_preferences: ^2.2.0 # Local storage
  intl: ^0.18.0              # Date formatting
  flutter_markdown: ^0.6.18  # Render AI responses
```

## 9. Firebase Firestore Schema

```javascript
// collections/conversations/{conversationId}
{
  userId: "user_123",
  focusArea: "technical",
  createdAt: timestamp,
  updatedAt: timestamp,
  messages: [
    {
      id: "msg_1",
      role: "user",
      content: "Tips for interviews?",
      timestamp: timestamp
    },
    {
      id: "msg_2", 
      role: "assistant",
      content: "Here are some tips...",
      timestamp: timestamp
    }
  ]
}
```

## 10. Security Considerations

1. **API Key Protection**: Store in Firebase Remote Config or environment variables
2. **Rate Limiting**: Implement client-side limits to prevent abuse
3. **Input Sanitization**: Validate user inputs before sending to AI
4. **Content Filtering**: Add inappropriate content detection
5. **Data Privacy**: Don't store sensitive personal info in conversations

## 11. Estimated Effort

- **Phase 1**: 1-2 hours
- **Phase 2**: 2-3 hours
- **Phase 3**: 3-4 hours
- **Phase 4**: 2-3 hours
- **Phase 5**: 1-2 hours

**Total**: ~9-14 hours

## 12. Next Steps

1. Confirm AI provider choice (recommend Google Gemini)
2. Get API key from Google AI Studio
3. Begin Phase 1 implementation
