import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_elevated_button.dart';

class PulseMonitorScreen extends StatelessWidget {
  const PulseMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor Pulse'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.scaffoldGradient,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Pulse Monitor',
                  style: AppTheme.headingStyle,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pulse monitoring feature coming soon!',
                  style: AppTheme.bodyStyle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                AnimatedElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
