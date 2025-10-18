import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'screens/splash_screen.dart';
import 'utils/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Debug settings configuration
  if (kDebugMode) {
    // Enable debug printing
    debugPrint('🎬 MovieVerse Wiki - Debug Mode Enabled');

    // Performance overlay settings (uncomment to enable)
    // debugProfileBuildsEnabled = true;
    // debugPaintSizeEnabled = true;
  }

  // Set system UI overlay style for immersive experience
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MovieVerseApp());
}

class MovieVerseApp extends StatelessWidget {
  const MovieVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MovieVerse Wiki',

      debugShowCheckedModeBanner: false, // Set to true to show debug banner
      showPerformanceOverlay: false, // Set to true to show performance overlay
      debugShowMaterialGrid: false, // Set to true to show material grid
      showSemanticsDebugger: false, // Set to true to show semantics debugger

      theme: AppTheme.darkTheme,
      home: const SplashScreen(),

      onGenerateRoute: (settings) {
        if (kDebugMode) {
          debugPrint('🔄 Navigating to: ${settings.name}');
        }
        return null;
      },
    );
  }
}
