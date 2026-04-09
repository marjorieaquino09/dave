import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'edit_profile_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  void _simulateLoading() {
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) {
        setState(() {
          _progress += 0.02;
        });

        if (_progress < 1.0) {
          _simulateLoading();
        } else {
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            );
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep background Yellow
      backgroundColor: Colors.yellow,
      body: Stack(
        children: [
          // 1. Center Content - Updated text to "Color Crush"
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildShadowedText("Color"),
                _buildShadowedText("Crush"),
              ],
            ),
          ),

          // 2. Bottom Progress Bar
          Positioned(
            bottom: 60,
            left: 40,
            right: 40,
            child: Column(
              children: [
                Text(
                  "Loading... ${(_progress * 100).toInt()}%",
                  style: GoogleFonts.poppins(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 25,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: _progress,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF59B38A),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShadowedText(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.freckleFace(
        fontSize: 70,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF8CC63F),
        shadows: [
          const Shadow(
            offset: Offset(0, 6),
            blurRadius: 2.0,
            color: Color(0xFF2D5A27),
          ),
        ],
      ),
    );
  }
}