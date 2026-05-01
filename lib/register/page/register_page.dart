import 'dart:io';
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logon/landing/page/landing_page.dart';
import 'package:logon/login/page/login_page.dart';
import 'package:logon/services/firebase_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _firebaseService = FirebaseService();
  bool _obscurePassword = true;
  bool _isRegistering = false;
  String? _profileImagePath;

  Route _fadeReplacementRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  Future<void> register() async {
    if (_isRegistering) return;

    final fullName = nameController.text.trim();
    if (fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your full name."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate that passwords match
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate password length
    if (passwordController.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password must be at least 6 characters!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isRegistering = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String? photoUrl;
      bool imageUploadFailed = false;
      bool profileSaveFailed = false;
      final user = credential.user;
      if (user != null) {
        if (_profileImagePath != null) {
          try {
            final ref = FirebaseStorage.instance
                .ref()
                .child('users')
                .child(user.uid)
                .child('profile')
                .child('avatar.jpg');
            // Do not block registration too long on slow uploads.
            await ref
                .putFile(File(_profileImagePath!))
                .timeout(const Duration(seconds: 5));
            photoUrl = await ref.getDownloadURL().timeout(
              const Duration(seconds: 3),
            );
          } catch (_) {
            // Do not block registration if Storage is not configured yet.
            imageUploadFailed = true;
          }
        }

        await user.updateDisplayName(fullName);
        if (photoUrl != null && photoUrl.isNotEmpty) {
          await user.updatePhotoURL(photoUrl);
        }
        try {
          await _firebaseService.saveBasicProfile(
            name: fullName,
            photoUrl: photoUrl,
          ).timeout(const Duration(seconds: 4));
        } catch (_) {
          // Do not block login flow when profile write fails.
          profileSaveFailed = true;
        }
      }

      // Firebase signs the user in after registration; sign out so they must log in next.
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            imageUploadFailed || profileSaveFailed
                ? "Account created. Some profile setup steps failed, you can update them later."
                : "Account created successfully!",
          ),
          backgroundColor:
              (imageUploadFailed || profileSaveFailed)
                  ? Colors.orange
                  : Colors.green,
        ),
      );

      // Navigate to login page after successful registration
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        _fadeReplacementRoute(const LoginPage()),
      );
    } catch (e) {
      String errorMessage = "Registration failed. Please try again.";

      if (e is FirebaseAuthException) {
        if (e.code == 'weak-password') {
          errorMessage = "The password provided is too weak.";
        } else if (e.code == 'email-already-in-use') {
          errorMessage = "An account already exists for that email.";
        } else if (e.code == 'invalid-email') {
          errorMessage = "The email address is not valid.";
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isRegistering = false);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF00441B);
    const bgBottom = darkGreen;
    const pillRadius = 30.0;
    const pillHeight = 56.0;

    return Scaffold(
      backgroundColor: bgBottom,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final frameWidth = constraints.maxWidth < 360
                ? constraints.maxWidth
                : 360.0;
            return Center(
              child: SingleChildScrollView(
                child: SizedBox(
                  width: frameWidth,
                  height: constraints.maxHeight,
                  child: Stack(
                    children: [
                      // Background image
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/eldery.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: bgBottom);
                          },
                        ),
                      ),
                      // Dark green overlay for readability
                      Positioned.fill(
                        child: Container(color: bgBottom.withOpacity(0.78)),
                      ),
                      // Top white section with diagonal edge
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: ClipPath(
                          clipper: _TopDiagonalClipper(),
                          child: Container(color: Colors.white, height: 260),
                        ),
                      ),
                      // Screen content
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, viewportConstraints) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: viewportConstraints.maxHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Register',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 34,
                                        fontWeight: FontWeight.bold,
                                        color: darkGreen,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Create Your Account',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: darkGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 34),
                                    CircleAvatar(
                                      radius: 38,
                                      backgroundColor: Colors.white,
                                      child: const Icon(
                                        Icons.person,
                                        size: 36,
                                        color: darkGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    // Pill inputs
                                    _PillInput(
                                      height: pillHeight,
                                      radius: pillRadius,
                                      prefixIcon: Icons.person_outline,
                                      prefixColor: darkGreen,
                                      hintText: 'Enter Fullname',
                                      textColor: Colors.black,
                                      controller: nameController,
                                    ),
                                    const SizedBox(height: 16),
                                    _PillInput(
                                      height: pillHeight,
                                      radius: pillRadius,
                                      prefixIcon: Icons.email_outlined,
                                      prefixColor: darkGreen,
                                      hintText: 'Enter Your Email',
                                      textColor: Colors.black,
                                      controller: emailController,
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    const SizedBox(height: 16),
                                    _PillInput(
                                      height: pillHeight,
                                      radius: pillRadius,
                                      prefixIcon: Icons.lock_outline,
                                      prefixColor: darkGreen,
                                      hintText: 'Password',
                                      textColor: Colors.black,
                                      controller: passwordController,
                                      obscureText: _obscurePassword,
                                      suffixIcon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: darkGreen,
                                      ),
                                      onSuffixTap: () {
                                        setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        );
                                      },
                                      onChanged: (value) {
                                        // Keep confirm password in sync so existing registration validation still works.
                                        if (confirmPasswordController.text !=
                                            value) {
                                          confirmPasswordController.text =
                                              value;
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 22),
                                    // Register button (pill)
                                    Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: _isRegistering ? null : register,
                                        borderRadius: BorderRadius.circular(
                                          pillRadius,
                                        ),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 280,
                                          ),
                                          curve: Curves.easeInOut,
                                          height: 52,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: _isRegistering
                                                ? Colors.white.withOpacity(0.88)
                                                : Colors.white.withOpacity(
                                                    0.96,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              pillRadius,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.12,
                                                ),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: const Text(
                                              key: ValueKey('register-idle'),
                                              'Register',
                                              style: TextStyle(
                                                fontFamily: 'Georgia',
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: darkGreen,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    // Forgot password (right aligned)
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.85),
                                          fontWeight: FontWeight.w500,
                                          fontFamily: 'Georgia',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    // Divider row with centered label
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: Colors.white24,
                                            thickness: 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Text(
                                            'Or continue with',
                                            style: TextStyle(
                                              color: Colors.white70.withOpacity(
                                                0.95,
                                              ),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Georgia',
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: Colors.white24,
                                            thickness: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 26),
                                    // Bottom text
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 20,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Already have an account? ',
                                            style: TextStyle(
                                              fontFamily: 'Georgia',
                                              fontSize: 14,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const LoginPage(),
                                                ),
                                              );
                                            },
                                            child: const Text(
                                              'Sign In',
                                              style: TextStyle(
                                                fontFamily: 'Georgia',
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationThickness: 2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (_isRegistering)
                        Positioned.fill(
                          child: AbsorbPointer(
                            absorbing: true,
                            child: Container(
                              color: Colors.black.withOpacity(0.32),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 34,
                                      height: 34,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3.0,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          darkGreen,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Creating account...',
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 25,
                        left: 8,
                        child: TextButton.icon(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LandingPage(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 20,
                            color: darkGreen,
                          ),
                          label: const Text(
                            'Back',
                            style: TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              fontFamily: 'Georgia',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopDiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // Creates a diagonal edge like the mockup: white area goes slightly down to the right.
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.68);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _PillInput extends StatelessWidget {
  const _PillInput({
    required this.height,
    required this.radius,
    required this.prefixIcon,
    required this.prefixColor,
    required this.hintText,
    required this.textColor,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffixTap,
    this.onChanged,
  });

  final double height;
  final double radius;
  final IconData prefixIcon;
  final Color prefixColor;
  final String hintText;
  final Color textColor;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixTap;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.98),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(prefixIcon, color: prefixColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                obscureText: obscureText,
                keyboardType: keyboardType,
                style: TextStyle(color: textColor, fontSize: 15),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    fontFamily: 'Georgia',
                  ),
                ),
              ),
            ),
            if (suffixIcon != null)
              IconButton(
                onPressed: onSuffixTap,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: suffixIcon!,
              ),
          ],
        ),
      ),
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({
    required this.diameter,
    required this.background,
    required this.child,
    this.borderColor,
    this.borderWidth = 0,
  });

  final double diameter;
  final Color background;
  final Widget child;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: borderWidth > 0
            ? Border.all(color: borderColor ?? Colors.white, width: borderWidth)
            : null,
      ),
      child: Center(child: child),
    );
  }
}
