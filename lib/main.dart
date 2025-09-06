import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'screens/auth/login_screen.dart';
import 'providers/user_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

// Firebase options for web
const firebaseWebOptions = FirebaseOptions(
  apiKey: "AIzaSyDeCOwSw2JJqWHsjf6bJLzM6THN5EJqTUU",
  authDomain: "instamed-f253a.firebaseapp.com",
  projectId: "instamed-f253a",
  storageBucket: "instamed-f253a.firebasestorage.app",
  messagingSenderId: "305621335227",
  appId: "1:305621335227:web:46a541e4f1e9887f637d9e",
  measurementId: "G-SY04F9E711",
);

void main() {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Scaffold(
      body: Center(
        child: Text(
          'Error: ${details.exceptionAsString()}\n\nPlease restart the app.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  };

  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const MyApp());
  }, (error, stackTrace) {
    print('Uncaught error: $error');
    print('Stack trace: $stackTrace');
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isFirebaseInitialized = false;
  String? _firebaseError;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await Firebase.initializeApp(
        options: kIsWeb ? firebaseWebOptions : null,
      );
      await _notificationService.initialize();
      setState(() {
        _isFirebaseInitialized = true;
      });
    } catch (e) {
      print('Firebase initialization failed: $e');
      setState(() {
        _firebaseError = 'Failed to initialize Firebase: $e';
      });
    }

    if (!kIsWeb) {
      await Permission.location.request();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isFirebaseInitialized && _firebaseError == null) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_firebaseError != null) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              _firebaseError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'InstaMed',
            theme: themeProvider.themeData,
            home: const LoginScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
