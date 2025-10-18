# MovieVerse Wiki 🎬

A futuristic, cinematic movie discovery platform built with Flutter, featuring stunning neon aesthetics, glassmorphism effects, and smooth 60fps animations.

![MovieVerse Wiki](https://img.shields.io/badge/Flutter-3.9.2-blue?style=for-the-badge&logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20iOS%20%7C%20Android-green?style=for-the-badge)
![API](https://img.shields.io/badge/API-OMDb-orange?style=for-the-badge)

## ✨ Features

- 🔍 **Smart Movie Search** - Discover movies and series with intelligent search
- 📈 **Trending Carousel** - Stay updated with trending content in a beautiful 3D parallax carousel
- ❤️ **Personal Favorites** - Save and manage your favorite movies
- 📱 **Responsive Design** - Optimized for all screen sizes
- 🎨 **Futuristic UI** - Neon gradients, glassmorphism panels, and glow effects
- ⚡ **Smooth Animations** - 60fps animations powered by Flutter Animate
- 🌟 **Cinematic Experience** - Movie detail pages with parallax effects and hero animations

## 🎨 Design Elements

- **Color Palette**: Dark background (#0A0A0F) with neon accents
  - Neon Cyan (#00F5FF)
  - Neon Pink (#FF007F) 
  - Neon Gold (#FFD700)
  - Neon Purple (#8A2BE2)
  - Neon Green (#39FF14)

- **Typography**: 
  - Orbitron (Headers)
  - Poppins (Titles)
  - Inter (Body text)

- **Effects**:
  - Glassmorphism containers
  - Neon glow effects
  - Parallax scrolling
  - 3D carousel transitions
  - Smooth page transitions

## 🛠️ Tech Stack

- **Framework**: Flutter 3.9.2
- **Language**: Dart
- **State Management**: Built-in setState
- **API**: OMDb API for movie data
- **Animations**: Flutter Animate
- **UI Components**: 
  - Glassmorphism
  - Cached Network Image
  - Carousel Slider
  - Shimmer Loading
- **Storage**: SharedPreferences for favorites
- **Web Support**: Optimized for web deployment

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- OMDb API Key (free from [omdbapi.com](https://www.omdbapi.com/apikey.aspx))

### Installation

1. **Get your OMDb API Key**
   - Visit [OMDb API](https://www.omdbapi.com/apikey.aspx)
   - Sign up for a free API key
   - Copy your API key

2. **Add your API Key**
   - Open `lib/services/omdb_service.dart`
   - Replace `YOUR_API_KEY` with your actual API key:
   ```dart
   static const String _apiKey = 'your_actual_api_key_here';
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the application**
   ```bash
   # For web
   flutter run -d chrome
   
   # For mobile (with device connected)
   flutter run
   ```

## 📱 Screenshots & Features

### Splash Screen
- Animated neon particles floating across the screen
- Gradient logo with pulsing animation
- Smooth loading progression

### Home Screen
- Glassmorphic search bar with real-time results
- Auto-playing trending movies carousel with 3D effects
- Genre selection cards with neon glow effects
- Responsive movie grid with hover animations

### Movie Details
- Parallax hero section with movie poster
- Comprehensive movie information with glassmorphic panels
- Interactive rating displays and genre tags
- Direct links to IMDb and sharing functionality

### Favorites
- Personal movie collection with swipe-to-delete
- Beautiful empty state with call-to-action
- Persistent storage across app sessions

### About
- App information with floating animations
- Technology stack showcase
- Credits and external links

## 🔧 Configuration

### Important: API Setup
1. Get your free OMDb API key from [https://www.omdbapi.com/apikey.aspx](https://www.omdbapi.com/apikey.aspx)
2. Open `lib/services/omdb_service.dart`
3. Replace the placeholder with your key:
   ```dart
   static const String _apiKey = 'YOUR_API_KEY'; // Replace this!
   ```

### Building for Production

```bash
# Web build
flutter build web --release

# Android APK
flutter build apk --release

# Windows
flutter build windows --release
```

## 📂 Project Structure

```
lib/
├── main.dart                 # App entry point with theme setup
├── models/
│   └── movie.dart           # Movie data model
├── services/
│   ├── omdb_service.dart    # OMDb API integration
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

## 🎯 Key Features Implementation

### Neon Aesthetics
- Custom color palette with vibrant neon colors
- Glow effects using BoxShadow and gradients
- Glassmorphism effects with opacity and blur

### Smooth Animations
- 60fps animations using Flutter Animate
- Custom animation controllers for complex sequences
- Parallax scrolling effects
- Smooth page transitions

### Responsive Design
- Mobile-first approach
- Flexible grid layouts
- Adaptive typography and spacing
- Cross-platform compatibility

## 🎨 Customization

### Modify Colors
Edit `lib/utils/theme.dart` to change the color scheme:
```dart
static const Color neonCyan = Color(0xFF00F5FF);
static const Color neonPink = Color(0xFFFF007F);
```

### Adjust Animations
Modify animation durations in the same file:
```dart
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
}
```

## 🐛 Troubleshooting

1. **API Key Issues**: Make sure you've replaced the placeholder API key
2. **Dependencies**: Run `flutter clean` and `flutter pub get` if you encounter build issues
3. **Performance**: The app is optimized for 60fps - ensure hardware acceleration is enabled

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- **OMDb API** for comprehensive movie database
- **Google Fonts** for beautiful typography
- **Flutter Team** for the amazing framework
- **Community packages** for additional functionality

---

**Built with ❤️ using Flutter**

*Experience the future of movie discovery with MovieVerse Wiki!*

**Note**: Don't forget to add your OMDb API key to make the app fully functional!
