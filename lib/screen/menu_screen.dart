import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'level_screen.dart';
import 'edit_profile_screen.dart';

class MenuScreen extends StatefulWidget {
  final String userName;
  const MenuScreen({super.key, this.userName = "User Name"});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  
  // --- FUNCTION PARA MAG-SAVE SA FIREBASE ---
  Future<void> _startGame() async {
    try {
      // I-save ang initial progress sa Firestore
      await FirebaseFirestore.instance.collection('players').doc('user_123').set({
        'playerName': widget.userName,
        'completedLevel': 1, 
        'lastPlayed': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint("Player Profile Initialized!");

      if (!mounted) return;
      
      // Lilipat sa Level Selection Screen
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LevelScreen()),
      );
    } catch (e) {
      debugPrint("Firebase Error: $e");
      // Optional: Magpakita ng SnackBar kung may error sa internet/connection
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error connecting to server: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFFFD700), // Golden Yellow Background
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // 1. TOP ROW: Settings and Avatar
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // SETTINGS BUTTON (Updated to be more clickable)
                        _buildIconBtn(context, Icons.settings, () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          );
                        }),
                        
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Hello,",
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  widget.userName,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 20,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        // AVATAR (Clickable din para sa Profile)
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                            );
                          },
                          child: const CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person, color: Colors.purple, size: 35),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                  
                  // 2. GAME TITLE
                  Text("COLOR", style: _titleStyle(const Color(0xFFE91E63))),
                  Text("CRUSH", style: _titleStyle(const Color(0xFF2196F3))),
                  
                  const SizedBox(height: 30),

                  // 3. BOTTOM SECTION (Buttons Container)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 40),
                    decoration: const BoxDecoration(
                      color: Colors.white70,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
                    ),
                    child: Column(
                      children: [
                        _buildMenuBtn(context, "PLAY", const Color(0xFF5AB68C), () {
                          _startGame();
                        }),
                        const SizedBox(height: 15),
                        _buildMenuBtn(context, "QUIT", const Color(0xFFE2745D), () {
                          // Isasara ang app (Gumagana sa Android)
                          SystemNavigator.pop();
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _titleStyle(Color mainColor) {
    return GoogleFonts.bangers(
      fontSize: 90,
      color: mainColor,
      letterSpacing: 5,
      shadows: [
        const Shadow(offset: Offset(4, 4), color: Colors.black26, blurRadius: 2),
      ],
    );
  }

  Widget _buildMenuBtn(BuildContext context, String label, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: const BorderSide(color: Colors.white, width: 3),
          ),
          elevation: 8,
        ),
        child: Text(
          label, 
          style: GoogleFonts.fredoka(
            fontSize: 28, 
            fontWeight: FontWeight.bold, 
            color: Colors.white
          )
        ),
      ),
    );
  }

  // UPDATED: Mas "Responsive" at madaling pindutin na Icon Button
  Widget _buildIconBtn(BuildContext context, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      elevation: 4, // Nagdagdag ng konting shadow para mukhang pindutan talaga
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: const Color(0xFF5AB68C), size: 30),
        ),
      ),
    );
  }
}