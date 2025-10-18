# MovieVerse Wiki - Setup Instructions

## 🚀 Quick Start

Your futuristic MovieVerse Wiki app is now ready! Here's what you need to do to complete the setup:

### 1. Get Your OMDb API Key
Before the app can fetch real movie data, you need to get a free API key:

1. Visit: https://www.omdbapi.com/apikey.aspx
2. Choose the "FREE!" option
3. Enter your email address
4. You'll receive an API key in your email

### 2. Add Your API Key
1. Open `lib/services/omdb_service.dart`
2. Find line 6: `static const String _apiKey = 'YOUR_API_KEY';`
3. Replace `'YOUR_API_KEY'` with your actual API key (keep the quotes)
4. Save the file

### 3. Run the App
```bash
# For web (Chrome)
flutter run -d chrome

# For mobile (with device connected)
flutter run

# Build for web production
flutter build web --release
```

## 🎨 Features Implemented

✅ **Splash Screen**
- Animated neon particles
- Gradient logo with pulsing animation
- Smooth loading progression

✅ **Home Screen**
- Glassmorphic search bar with real-time search
- Custom trending movies carousel with page view
- Genre category cards with neon glow
- Responsive movie grid with shimmer loading

✅ **Movie Detail Screen**
- Parallax hero section with movie poster
- Comprehensive movie information panels
- Interactive rating displays and genre tags
- Direct links to IMDb and sharing functionality

✅ **Favorites Screen**
- Personal movie collection with swipe-to-delete
- Beautiful empty state with call-to-action
- Persistent storage across app sessions

✅ **About Screen**
- App information with floating animations
- Technology stack showcase
- Credits and external links

## 🎯 Design Features

✅ **Futuristic Aesthetics**
- Dark theme with neon color palette
- Gradient backgrounds and glowing elements
- Glassmorphism effects throughout

✅ **Smooth Animations**
- 60fps animations using Flutter Animate
- Custom animation controllers
- Parallax scrolling effects
- Smooth page transitions

✅ **Responsive Design**
- Mobile-first approach
- Flexible grid layouts
- Adaptive typography and spacing

## 🛠️ Tech Stack

- **Flutter 3.9.2** - Cross-platform framework
- **Dart** - Programming language
- **Google Fonts** - Typography (Orbitron, Poppins, Inter)
- **OMDb API** - Movie database
- **SharedPreferences** - Local storage for favorites
- **Cached Network Image** - Optimized image loading
- **Flutter Animate** - Smooth animations
- **HTTP** - API communication

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point with theme setup
├── models/
│   └── movie.dart           # Movie data model
├── services/
│   ├── omdb_service.dart    # OMDb API integration (ADD YOUR API KEY HERE!)
│   └── favorites_service.dart # Local storage for favorites
├── screens/
│   ├── splash_screen.dart   # Animated splash screen
│   ├── home_screen.dart     # Main search and trending
│   ├── movie_detail_screen.dart # Movie details with parallax
│   ├── favorites_screen.dart # Saved movies
│   └── about_screen.dart    # App information
├── widgets/
│   └── common_widgets.dart  # Reusable UI components
└── utils/
    └── theme.dart          # App theme and styling
```

## 🎮 Usage

1. **Search Movies**: Use the search bar to find movies, series, or actors
2. **Browse Trending**: Swipe through the trending carousel on the home screen
3. **View Details**: Tap any movie to see detailed information with parallax effects
4. **Save Favorites**: Tap the heart icon to save movies to your favorites
5. **Manage Favorites**: View and organize your saved movies in the favorites section

## 🔧 Customization

### Change Colors
Edit `lib/utils/theme.dart` to modify the color scheme:
```dart
static const Color neonCyan = Color(0xFF00F5FF);
static const Color neonPink = Color(0xFFFF007F);
// Add your custom colors here
```

### Adjust Animations
Modify animation durations in the same file:
```dart
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
}
```

## 🌐 Deployment

### Web Deployment
```bash
flutter build web --release
# Deploy the build/web folder to your web server
```

### Mobile Apps
```bash
# Android
flutter build apk --release

# iOS (requires Xcode and developer account)
flutter build ios --release
```

## 🎬 Demo Experience

The app provides a cinematic movie browsing experience with:
- Smooth 60fps animations
- Neon-lit interface with glassmorphism
- Parallax effects and 3D transformations
- Responsive design for all devices
- Real movie data from OMDb API

## 📞 Support

If you encounter any issues:
1. Make sure your API key is correctly added
2. Check your internet connection
3. Ensure Flutter is properly installed
4. Run `flutter doctor` to check for issues

---

**🎬 Enjoy exploring the MovieVerse! 🌟**

*Don't forget to add your OMDb API key to start browsing real movies!*