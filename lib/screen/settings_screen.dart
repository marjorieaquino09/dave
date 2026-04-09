import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double musicVolume = 0.7;
  double soundVolume = 0.5;
  bool gameTips = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Light Blue Sky background
      backgroundColor: const Color(0xFFB3E5FC),
      body: Stack(
        children: [
          // 1. Cat Ears (Background Shapes)
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildEar(),
                const SizedBox(width: 140),
                _buildEar(),
              ],
            ),
          ),

          // 2. Main Dialog Box
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              height: 450,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF81D4FA), width: 8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header Title
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB74D), // Orange like the screenshot
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Text(
                        "SETTINGS",
                        style: GoogleFonts.bungee(
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Music Slider
                          _buildSliderRow(Icons.music_note, musicVolume, (v) {
                            setState(() => musicVolume = v);
                          }),

                          // Sound Slider
                          _buildSliderRow(Icons.volume_up, soundVolume, (v) {
                            setState(() => soundVolume = v);
                          }),

                          // Checkbox Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Game tips", 
                                style: GoogleFonts.fredoka(fontSize: 18, color: Colors.blue, fontWeight: FontWeight.bold)),
                              Checkbox(
                                value: gameTips, 
                                activeColor: Colors.green,
                                onChanged: (v) => setState(() => gameTips = v!),
                              ),
                              Text("Notice", 
                                style: GoogleFonts.fredoka(fontSize: 18, color: Colors.blue, fontWeight: FontWeight.bold)),
                              const Icon(Icons.notifications_active, color: Colors.redAccent),
                            ],
                          ),

                          // Bottom Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildActionBtn("Connect", const Color(0xFFFF8A80)),
                              _buildActionBtn("Ok", const Color(0xFFFFB74D), isOk: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Back Button
          SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  // Widget para sa Tenga ng Pusa
  Widget _buildEar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFF81D4FA),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        border: Border.all(color: Colors.white, width: 4),
      ),
    );
  }

  Widget _buildSliderRow(IconData icon, double value, Function(double) onChanged) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue, size: 30),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.blueAccent,
              inactiveTrackColor: Colors.grey[300],
              thumbColor: Colors.white,
              trackHeight: 12,
            ),
            child: Slider(value: value, onChanged: onChanged),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn(String label, Color color, {bool isOk = false}) {
    return GestureDetector(
      onTap: isOk ? () => Navigator.pop(context) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: const Offset(0, 4))],
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }
}