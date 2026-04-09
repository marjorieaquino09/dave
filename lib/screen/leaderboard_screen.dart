import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LeaderboardOverlay extends StatelessWidget {
  const LeaderboardOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> players = [
      {
        "name": "You",
        "score": "12500",
        "icon": Icons.catching_pokemon,
        "color": Colors.green,
      },
      {
        "name": "Aly",
        "score": "10500",
        "icon": Icons.ac_unit,
        "color": Colors.lightBlue[200],
      },
      {
        "name": "Prince",
        "score": "9500",
        "icon": Icons.pets,
        "color": Colors.purple[300],
      },
      {
        "name": "Alejo",
        "score": "8500",
        "icon": Icons.face,
        "color": Colors.purple[700],
      },
      {
        "name": "Ali",
        "score": "7500",
        "icon": Icons.catching_pokemon,
        "color": Colors.green[800],
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF337CCF), // Darker blue from screenshot
      body: Stack(
        children: [
          // Background "Cloud" Bubbles from screenshot
          Positioned(top: -20, left: -30, child: _buildCloudBubble()),
          Positioned(top: -20, right: -30, child: _buildCloudBubble()),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildHeader(context),
                const SizedBox(height: 10),

                // The White Container (The "Cloud" Base)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(25, 0, 25, 40),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9D9D9), // Light grey interior
                      borderRadius: BorderRadius.circular(35),
                    ),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: players.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final player = players[index];
                        return _buildLeaderboardRow(player);
                      },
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

  Widget _buildCloudBubble() {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Center(
            child: Text(
              "Leaderboard",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 48), // Spacer to balance the back button
      ],
    );
  }

  Widget _buildLeaderboardRow(Map<String, dynamic> player) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: player['color'],
            child: Icon(player['icon'], color: Colors.white, size: 20),
          ),
          const SizedBox(width: 15),
          Text(
            player['name'],
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const Spacer(),
          Text(
            player['score'],
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF5AB68C), // The teal color
            ),
          ),
        ],
      ),
    );
  }
}
