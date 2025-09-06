import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkTheme;

    return Positioned(
      top: 40,
      right: 16,
      child: IconButton(
        icon: Icon(
          isDark ? Icons.wb_sunny : Icons.nights_stay,
          color: Theme.of(context)
              .textTheme
              .bodyLarge!
              .color, // Use theme text color
        ),
        onPressed: () {
          Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
        },
      ),
    );
  }
}
