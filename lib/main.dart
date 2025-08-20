import 'package:flutter/material.dart';
import 'package:watelevel/screens/SignupScreen.dart';
import 'package:watelevel/screens/home_selector_screen.dart';
import 'services/auth_service.dart';       // added
import 'screens/login_screen.dart';        // added

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WaterLevelApp());
}

class WaterLevelApp extends StatelessWidget {
  const WaterLevelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Level BLE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const AuthGate(), // decides Login vs HomeSelector
    );
  }
}

/// Chooses which screen to show based on saved session.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _userEmail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final email = await AuthService.currentUser();
    if (!mounted) return;
    setState(() {
      _userEmail = email;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    // If logged in → go to your HomeSelectorScreen, else show Login
    return HomeSelectorScreen();
  }
}
