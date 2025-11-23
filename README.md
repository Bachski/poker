# DogSitter AI App

A professional iOS app for dog sitters that combines an AI assistant with a custom calendar system. Manage your dog sitting bookings with the help of AI that can read and write to your schedule.

## Features

### 🤖 AI Assistant Tab
- Chat with an AI assistant tailored specifically for dog sitters
- Natural language interface powered by OpenAI's GPT-4
- AI can understand and execute calendar operations:
  - Add new bookings
  - Check availability
  - View existing bookings
  - List all scheduled dogs

### 📅 Custom Calendar Tab
- Beautiful custom calendar view (not Google Calendar)
- Color-coded bookings for easy visual organization
- 7 different color options (blue, green, orange, purple, pink, red, yellow)
- View bookings by day with detailed information
- Quick add booking functionality
- Supports multiple dogs per day (configurable max capacity)

## Technology Stack

- **SwiftUI**: Modern declarative UI framework
- **OpenAI API**: GPT-4 for AI assistant capabilities
- **Function Calling**: AI can directly interact with your calendar
- **UserDefaults**: Local data persistence
- **Native iOS Components**: No external dependencies

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- iOS 16.0 or later
- OpenAI API key ([Get one here](https://platform.openai.com/api-keys))

### Installation

1. **Clone or open the project**
   ```bash
   cd /path/to/poker/DogSitterApp
   ```

2. **Open in Xcode**
   ```bash
   open DogSitterApp.xcodeproj
   ```

3. **Build and run**
   - Select your target device or simulator
   - Press `Cmd + R` to build and run

4. **Configure OpenAI API Key**
   - Open the app
   - Tap the gear icon (⚙️) in the top-right corner
   - Enter your OpenAI API key
   - Tap "Save API Key"

## Usage Guide

### Managing Bookings via AI

The AI assistant understands natural language commands like:

- **Add a booking**: "Add a booking for Max from December 1st to December 5th, owner is John Smith"
- **Check availability**: "Am I available from January 10th to January 15th?"
- **View bookings**: "Show me all bookings next week"
- **List all dogs**: "What bookings do I have coming up?"

The AI will:
- Confirm booking details before adding them
- Check for conflicts and capacity limits
- Suggest color coding options
- Provide helpful summaries

### Using the Calendar Directly

1. **View Calendar**
   - Tap the "Calendar" tab
   - Navigate months using arrow buttons
   - Tap any day to see bookings

2. **Add Booking Manually**
   - Tap the `+` button in the calendar
   - Fill in dog name, owner name, dates
   - Choose a color for organization
   - Add optional notes
   - Tap "Save"

3. **Color Coding Strategy**
   - Use different colors for different purposes:
     - Blue: Regular clients
     - Green: First-time clients
     - Orange: Special needs dogs
     - Purple: Extended stays
     - Pink: Multiple dogs from same owner
     - Red: Important notes/alerts
     - Yellow: Pending confirmation

## Project Structure

```
DogSitterApp/
├── DogSitterApp/
│   ├── DogSitterAppApp.swift          # App entry point
│   ├── ContentView.swift              # Main tab view
│   ├── Models/
│   │   ├── Booking.swift              # Booking data model
│   │   ├── BookingStore.swift         # Data management
│   │   └── ChatMessage.swift          # Chat message model
│   ├── Views/
│   │   ├── ChatView.swift             # AI chat interface
│   │   ├── CalendarView.swift         # Custom calendar
│   │   ├── AddBookingView.swift       # Add booking form
│   │   └── SettingsView.swift         # API key settings
│   ├── ViewModels/
│   │   └── ChatViewModel.swift        # Chat logic & AI integration
│   ├── Services/
│   │   └── OpenAIService.swift        # OpenAI API communication
│   └── Assets.xcassets/               # App assets
└── README.md                          # This file
```

## Key Features Explained

### AI Function Calling

The app uses OpenAI's function calling feature to allow the AI to directly interact with your calendar. When you ask the AI to add a booking, it:

1. Extracts the relevant information from your message
2. Calls the appropriate function (`add_booking`, `check_availability`, etc.)
3. Executes the function with the BookingStore
4. Returns a natural language confirmation

### Data Persistence

Bookings are automatically saved to UserDefaults, so your data persists between app launches. No need for external databases or cloud services.

### Capacity Management

The system supports checking availability with a configurable maximum number of dogs (default: 3). The AI can tell you if you're at capacity for a given date range.

## Example Conversations

**Adding a booking:**
```
You: I have a new client! Bella, a golden retriever. Her owner Sarah wants me to watch her from March 10-15.
AI: I'll add that booking for you! Bella (owner: Sarah) from March 10 to March 15. Would you like me to add any specific notes about Bella's care?
You: Yes, she needs medication twice daily.
AI: Perfect! I've added the booking with a note about the medication. You can see it in your calendar now.
```

**Checking availability:**
```
You: Can I take on another dog from March 12-14?
AI: Let me check... You currently have Bella during that time. Since you typically handle up to 3 dogs, yes, you have availability!
```

## Security Notes

- **API Key Storage**: The API key is stored in UserDefaults. For production use, consider using the iOS Keychain for enhanced security.
- **Data Privacy**: All booking data is stored locally on the device.
- **API Costs**: Be aware that each AI conversation uses your OpenAI API credits.

## Future Enhancements

Potential features to add:
- Push notifications for upcoming bookings
- Export bookings to calendar apps
- Photo gallery for each dog
- Revenue tracking
- Client contact information
- Recurring bookings
- iCloud sync across devices
- Dark mode support

## Troubleshooting

**AI not responding:**
- Verify your API key is correct in Settings
- Check your internet connection
- Ensure you have available OpenAI API credits

**Bookings not saving:**
- Check iOS permissions for UserDefaults
- Try restarting the app

**Calendar not showing bookings:**
- Verify the date range
- Check that the BookingStore is properly initialized

## License

This project is open source and available for personal and commercial use.

## Support

For issues or questions, please create an issue in the repository.

---

Built with ❤️ for dog sitters who want to stay organized!
