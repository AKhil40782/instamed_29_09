import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/monitor_pulse_screen.dart';
import 'providers/user_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';
import 'package:flutter/services.dart' show rootBundle;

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
      if (!kIsWeb) {
        await Permission.location.request();
      }
      setState(() {
        _isFirebaseInitialized = true;
      });
    } catch (e) {
      print('Firebase initialization failed: $e');
      setState(() {
        _firebaseError = 'Failed to initialize Firebase: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isFirebaseInitialized && _firebaseError == null) {
      return const MaterialApp(
        home: SplashScreen(),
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
            initialRoute: '/login',
            routes: {
              '/login': (context) => const LoginScreen(),
              '/monitor_pulse': (context) => const MonitorPulseScreen(),
            },
            home: const MainScreen(), // Use custom navigation
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

// Splash Screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<String> _loadLogo() async {
    return await rootBundle.loadString('assets/images/logo.txt');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<String>(
        future: _loadLogo(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 150,
                  height: 150,
                ),
                const SizedBox(height: 20),
                const Text(
                  'InstaMed',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Main Screen with Bottom Navigation
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  static const List<Widget> _widgetOptions = <Widget>[
    LoginScreen(),
    MonitorPulseScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            label: 'Login',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_heart),
            label: 'Pulse Monitor',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}
