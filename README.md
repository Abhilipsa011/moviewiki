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

## 🙏 Acknowledgments

- **OMDb API** for comprehensive movie database
- **Google Fonts** for beautiful typography
- **Flutter Team** for the amazing framework
- **Community packages** for additional functionality

---

**Built with ❤️ using Flutter**
