import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
// kIsWeb is no longer needed for this
// import 'package:flutter/foundation.dart' show kIsWeb;
import 'screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/providers/movie_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- FIX: Always load from the 'assets' folder ---
  const String fileName = 'assets/.env';

  try {
    await dotenv.load(fileName: fileName);
  } catch (e) {
    print('Could not load .env file: $e');
  }

  runApp(MovieApp());
}

class MovieApp extends StatelessWidget {
  // ... (rest of your MovieApp class)
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap your MaterialApp with the provider
    return ChangeNotifierProvider(
      create: (context) => MovieProvider(), // Creates an instance of your provider
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Movie App',
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.red,
        ),
        home:  HomeScreen(),
      ),
    );
  }
}