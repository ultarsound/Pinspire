Pinspire – Pinterest Clone App

Pinspire is a modern mobile application inspired by Pinterest, built using Flutter.
The app allows users to explore, save, and organize ideas in a visually engaging way.

---

Features
Discover and explore pins based on interests
Save pins to personal boards
Create and manage boards
User authentication (Email & Social Login)
Personalized feed based on user interests
Search for pins easliy
Clean and modern UI matching to Pinterest
Smooth animations and responsive design
Tech Stack
Flutter (Mobile Development)
Dart
Firebase Authentication
Firebase Core
State Management (Provider)
Cached Network Images
Masonry Grid Layout

---

UI Preview

![Home Screen](assets/App_UI/homescreen.png)

![Chat Screen](assets/App_UI/chats.png)

![intrest Screen](assets/App_UI/intrestscreen.png)

![signup Screen](assets/App_UI/signupscreen.png)

![pin-details screen](assets/App_UI/createnewboard.png)

---

How to Run the Project

1. Clone the repository
   git clone https://github.com/your-username/pinspire.git
2. Navigate to the project directory
   cd pinspire
3. Install dependencies
   flutter pub get
4. Run the application
   flutter run

---

Prerequisites
Flutter SDK installed
Dart SDK configured
Android Studio or VS Code
Emulator or physical device
Environment Setup

If you're using Firebase:

1. Add Firebase configuration file
   Android → google-services.json inside /android/app
2. Enable Authentication
   Email & Password
   Google Sign-In
   Facebook Login
   Security Note

Sensitive data like API keys and Firebase configs should not be exposed publicly.
Use .gitignore to protect them.
