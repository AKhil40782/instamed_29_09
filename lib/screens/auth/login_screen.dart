import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../home_screen.dart';
import 'register_screen.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../models/user_model.dart';
import '../../widgets/theme_toggle_button.dart';
import 'dart:math' as math;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();
  bool _isLoading = false;
  double _errorOpacity = 0.0;
  bool _obscureText = true; // For password visibility toggle

  @override
  void initState() {
    super.initState();
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorOpacity = 0.0;
    });

    try {
      AppUser? user = await _authService.signIn(
        _emailController.text,
        _passwordController.text,
      );
      if (user != null) {
        Provider.of<UserProvider>(context, listen: false).setUser(user);
        await _notificationService.showNotification(
          'Welcome Back!',
          'You’ve successfully logged in to InstaMed at (Time.dart), 10 Jun 2025.',
        );
        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const HomeScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _errorOpacity = 1.0;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Background (Space in Dark Mode, Sun in Light Mode)
          CustomPaint(
            painter: BackgroundPainter(
              isDarkMode: isDarkMode,
            ),
            child: const SizedBox.expand(),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Theme.of(context)
                      .cardColor
                      .withOpacity(0.9), // Slight transparency for effect
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Holographic Logo
                        HolographicLogo(isDarkMode: isDarkMode),
                        const SizedBox(height: 24),
                        // Email Field
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: GoogleFonts.poppins(
                              color:
                                  Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).dividerColor,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: GoogleFonts.poppins(
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        // Password Field with Visibility Toggle
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: GoogleFonts.poppins(
                              color:
                                  Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).dividerColor,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureText
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureText = !_obscureText;
                                });
                              },
                            ),
                          ),
                          obscureText: _obscureText,
                          style: GoogleFonts.poppins(
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Error Message with Fade Animation
                        AnimatedOpacity(
                          opacity: _errorOpacity,
                          duration: const Duration(milliseconds: 300),
                          child: _errorMessage != null
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Text(
                                    _errorMessage!,
                                    style: GoogleFonts.poppins(
                                      color:
                                          Theme.of(context).colorScheme.error,
                                      fontSize: 14,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        // Login Button
                        GestureDetector(
                          onTapDown: (_) {
                            if (!_isLoading) _login();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Login',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Register Link
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  pageBuilder: (context, animation,
                                          secondaryAnimation) =>
                                      const RegisterScreen(),
                                  transitionsBuilder: (context, animation,
                                      secondaryAnimation, child) {
                                    return FadeTransition(
                                        opacity: animation, child: child);
                                  },
                                ),
                              );
                            },
                            child: Text(
                              'Don’t have an account? Register',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Theme.of(context).primaryColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Theme Toggle Button
          const Positioned(
            top: 16,
            right: 16,
            child: ThemeToggleButton(),
          ),
          // Developed By Text with Glitter Effect
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: GlitterText(
                text: 'Developed and Created by AKHIL AND TEAM',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      offset: const Offset(1, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget for Glittery Blinking Text
class GlitterText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const GlitterText({super.key, required this.text, required this.style});

  @override
  _GlitterTextState createState() => _GlitterTextState();
}

class _GlitterTextState extends State<GlitterText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Colors.yellow,
                Colors.white,
                Colors.grey,
                Colors.white,
                Colors.yellow,
              ],
              stops: [
                0.0,
                _animation.value * 0.5,
                _animation.value,
                (1.0 - _animation.value * 0.5),
                1.0,
              ],
            ).createShader(bounds);
          },
          child: Text(
            widget.text,
            style: widget.style.copyWith(
                color: Colors
                    .white), // Base color (will be overridden by gradient)
          ),
        );
      },
    );
  }
}

// Holographic Logo Widget with Animation
class HolographicLogo extends StatefulWidget {
  final bool isDarkMode;

  const HolographicLogo({super.key, required this.isDarkMode});

  @override
  _HolographicLogoState createState() => _HolographicLogoState();
}

class _HolographicLogoState extends State<HolographicLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _pulseAnimation,
          child: CustomPaint(
            painter: LogoPainter(isDarkMode: widget.isDarkMode),
            child: const SizedBox(
              width: 200,
              height: 60,
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Painter for Holographic Logo
class LogoPainter extends CustomPainter {
  final bool isDarkMode;

  LogoPainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    // Glow Effect
    final glowPaint = Paint()
      ..color = (isDarkMode ? Colors.blue : Colors.yellow).withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(8),
      ),
      glowPaint,
    );

    // Logo Text ("InstaMed")
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'InstaMed',
        style: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.blue[300] : Colors.yellow[700],
          shadows: [
            Shadow(
              color:
                  (isDarkMode ? Colors.blue : Colors.yellow).withOpacity(0.5),
              offset: const Offset(0, 0),
              blurRadius: 8,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
        canvas,
        Offset((size.width - textPainter.width) / 2,
            (size.height - textPainter.height) / 2));

    // Medical Cross Symbol (✚) on the left side of the text
    final crossPainter = TextPainter(
      text: TextSpan(
        text: '✚',
        style: GoogleFonts.poppins(
          fontSize: 32,
          color: isDarkMode ? Colors.blue[300] : Colors.yellow[700],
          shadows: [
            Shadow(
              color:
                  (isDarkMode ? Colors.blue : Colors.yellow).withOpacity(0.5),
              offset: const Offset(0, 0),
              blurRadius: 8,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    crossPainter.layout();
    crossPainter.paint(
        canvas,
        Offset((size.width - textPainter.width) / 2 - 40,
            (size.height - crossPainter.height) / 2));
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) {
    return oldDelegate.isDarkMode != isDarkMode;
  }
}

// Custom Painter for Background (Space in Dark Mode, Sun in Light Mode)
class BackgroundPainter extends CustomPainter {
  final bool isDarkMode;

  BackgroundPainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    if (isDarkMode) {
      // Dark Mode: Space Background with Stars and Planets
      final backgroundPaint = Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.fill;
      canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

      // Stars
      final starPaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.fill;
      final random = math.Random();
      for (int i = 0; i < 50; i++) {
        final x = random.nextDouble() * size.width;
        final y = random.nextDouble() * size.height;
        final radius = random.nextDouble() * 2 + 1;
        canvas.drawCircle(Offset(x, y), radius, starPaint);
      }

      // Planets
      final planetPaint1 = Paint()
        ..color = Colors.blueGrey.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
          Offset(size.width * 0.8, size.height * 0.2), 30, planetPaint1);

      final planetPaint2 = Paint()
        ..color = Colors.purple.withOpacity(0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
          Offset(size.width * 0.3, size.height * 0.7), 20, planetPaint2);

      // Planet Rings (for the first planet)
      final ringPaint = Paint()
        ..color = Colors.blueGrey.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.8, size.height * 0.2),
          width: 60,
          height: 20,
        ),
        ringPaint,
      );
    } else {
      // Light Mode: Sun with Glow
      final backgroundPaint = Paint()
        ..color = Colors.lightBlue[100]!
        ..style = PaintingStyle.fill;
      canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

      // Sun (Center of the Screen)
      final sunCenter = Offset(size.width * 0.5, size.height * 0.3);

      // Glow Effect (Outer Layer)
      final glowPaint = Paint()
        ..color = Colors.yellow.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(sunCenter, 60, glowPaint);

      // Sun Body
      final sunPaint = Paint()
        ..color = Colors.yellow[700]!
        ..style = PaintingStyle.fill;
      canvas.drawCircle(sunCenter, 40, sunPaint);

      // Sun Rays (Simple Lines)
      final rayPaint = Paint()
        ..color = Colors.yellow[600]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (int i = 0; i < 8; i++) {
        final angle = (i * math.pi / 4);
        final start =
            sunCenter + Offset(math.cos(angle) * 40, math.sin(angle) * 40);
        final end =
            sunCenter + Offset(math.cos(angle) * 60, math.sin(angle) * 60);
        canvas.drawLine(start, end, rayPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) {
    return oldDelegate.isDarkMode != isDarkMode;
  }
}
