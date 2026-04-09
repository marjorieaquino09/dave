import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import para sa Full Screen control
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:game_1/screen/game_screen.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  int unlockedLevel = 1;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // 1. GAWING FULL SCREEN: Itatago ang Status Bar at Navigation Bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _fetchProgress();
  }

  // --- KUKUHA NG DATA MULA SA FIREBASE ---
  Future<void> _fetchProgress() async {
    try {
      var doc = await FirebaseFirestore.instance
          .collection('players')
          .doc('user_123') // Palitan ng actual Unique ID kung may Auth ka na
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          unlockedLevel = doc.data()!['completedLevel'] ?? 1;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Firebase Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Extend para sagad ang kulay sa taas kahit naka-full screen
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFF1E5B81), // Light blue sa gitna
              Color(0xFF0A1931), // Dark blue sa gilid
            ],
          ),
        ),
        child: SafeArea(
          // Binawasan ang top padding para mas "Game Mode" ang dating
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.yellow))
              : Column(
                  children: [
                    // --- TOP BAR WITH BACK BUTTON ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              // I-pop ang screen para bumalik sa Menu
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),

                    // "Levels" Title
                    _buildStrokedText("Levels"),
                    const SizedBox(height: 30),

                    // Grid ng Levels
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: GridView.builder(
                          itemCount: 25,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                          ),
                          itemBuilder: (context, index) {
                            int levelNumber = index + 1;
                            bool isUnlocked = levelNumber <= unlockedLevel;
                            return _buildLevelButton(levelNumber, isUnlocked);
                          },
                        ),
                      ),
                    ),

                    // Bottom Navigation Arrows
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildNavButton(Icons.arrow_back),
                          const SizedBox(width: 60),
                          _buildNavButton(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // Widget para sa stylized text na may outline (Yellow & Black)
  Widget _buildStrokedText(String text) {
    return Stack(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 55,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..color = Colors.black,
          ),
        ),
        Text(
          text,
          style: const TextStyle(
            fontSize: 55,
            fontWeight: FontWeight.w900,
            color: Colors.yellow,
          ),
        ),
      ],
    );
  }

  // Optimized Level Button
  Widget _buildLevelButton(int level, bool isUnlocked) {
    return GestureDetector(
      onTap: isUnlocked
          ? () async {
              // Lipat sa GameScreen
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GameScreen(level: level),
                ),
              );
              // Refresh unlocked status pagbalik galing sa laro
              _fetchProgress();
            }
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Locked! Tapusin ang previous level."),
                  duration: Duration(seconds: 1),
                ),
              );
            },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isUnlocked ? Colors.white : Colors.white24,
            width: 3,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isUnlocked
                ? [const Color(0xFF4FC3F7), const Color(0xFF01579B)]
                : [const Color(0xFF455A64), const Color(0xFF263238)],
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Center(
          child: isUnlocked
              ? Text(
                  "$level",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : const Icon(Icons.lock, color: Colors.white38, size: 22),
        ),
      ),
    );
  }

  // Navigation buttons sa baba
  Widget _buildNavButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Icon(icon, color: Colors.yellowAccent, size: 35),
    );
  }
}