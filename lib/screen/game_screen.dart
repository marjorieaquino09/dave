import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore

// --- 1. LEVEL DATA ---
class LevelData {
  final int levelNumber, timerSeconds, targetScore, numberOfColors;
  LevelData({
    required this.levelNumber,
    required this.timerSeconds,
    required this.targetScore,
    required this.numberOfColors,
  });
}

final List<LevelData> gameLevels = List.generate(30, (index) {
  int lvl = index + 1;
  return LevelData(
    levelNumber: lvl,
    timerSeconds: (lvl * 30).clamp(30, 300),
    targetScore: lvl * 250,
    numberOfColors: (lvl <= 2) ? 4 : (lvl <= 5 ? 5 : 6),
  );
});

// --- 2. GAME SCREEN ---
class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int _secondsRemaining, _targetScore, _maxTimer;
  int _score = 0;
  Timer? _timer;
  bool _isProcessing = false;

  final List<Color> _vibrantColors = [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.greenAccent.shade700,
    Colors.yellowAccent.shade700,
    Colors.purpleAccent,
    Colors.orangeAccent,
  ];

  late List<int> _gridItems;
  final int rows = 10;
  final int cols = 7;

  @override
  void initState() {
    super.initState();
    _startNewLevel();
  }

  void _startNewLevel() {
    final data = gameLevels.firstWhere(
      (l) => l.levelNumber == widget.level,
      orElse: () => gameLevels.first,
    );
    _secondsRemaining = data.timerSeconds;
    _maxTimer = data.timerSeconds;
    _targetScore = data.targetScore;
    _score = 0;
    _isProcessing = false;
    _initializeGrid(data.numberOfColors);
    _startTimer();
  }

  void _initializeGrid(int colorCount) {
    _gridItems = List.generate(
      rows * cols,
      (index) => Random().nextInt(colorCount),
    );
    while (_findMatches().isNotEmpty) {
      _gridItems = List.generate(
        rows * cols,
        (index) => Random().nextInt(colorCount),
      );
    }
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else if (_secondsRemaining == 0) {
        timer.cancel();
        _showGameOver();
      }
    });
  }

  List<int> _findMatches() {
    Set<int> matchIndices = {};
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols - 2; c++) {
        int i = r * cols + c;
        if (_gridItems[i] != -1 &&
            _gridItems[i] == _gridItems[i + 1] &&
            _gridItems[i] == _gridItems[i + 2]) {
          matchIndices.addAll([i, i + 1, i + 2]);
        }
      }
    }
    for (int c = 0; c < cols; c++) {
      for (int r = 0; r < rows - 2; r++) {
        int i = r * cols + c;
        if (_gridItems[i] != -1 &&
            _gridItems[i] == _gridItems[i + cols] &&
            _gridItems[i] == _gridItems[i + (2 * cols)]) {
          matchIndices.addAll([i, i + cols, i + (2 * cols)]);
        }
      }
    }
    return matchIndices.toList();
  }

  Future<void> _swapTiles(int i1, int i2) async {
    if (_isProcessing) return;
    if (i1 < 0 || i1 >= _gridItems.length || i2 < 0 || i2 >= _gridItems.length)
      return;

    setState(() => _isProcessing = true);
    _performSwap(i1, i2);
    await Future.delayed(const Duration(milliseconds: 300));

    if (_findMatches().isEmpty) {
      _performSwap(i1, i2);
    } else {
      await _handleMatches();
    }
    if (mounted) setState(() => _isProcessing = false);
  }

  void _performSwap(int i1, int i2) {
    setState(() {
      int temp = _gridItems[i1];
      _gridItems[i1] = _gridItems[i2];
      _gridItems[i2] = temp;
    });
  }

  Future<void> _handleMatches() async {
    List<int> matches = _findMatches();
    if (matches.isEmpty) return;

    setState(() {
      for (int i in matches) {
        _gridItems[i] = -1;
        _score += 10;
      }
    });
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 300));

    for (int c = 0; c < cols; c++) {
      List<int> columnContent = [];
      for (int r = 0; r < rows; r++) {
        if (_gridItems[r * cols + c] != -1) {
          columnContent.add(_gridItems[r * cols + c]);
        }
      }

      int missingCount = rows - columnContent.length;
      final data = gameLevels.firstWhere((l) => l.levelNumber == widget.level);

      List<int> newTiles = List.generate(
        missingCount,
        (_) => Random().nextInt(data.numberOfColors),
      );
      List<int> finalColumn = newTiles + columnContent;

      for (int r = 0; r < rows; r++) {
        _gridItems[r * cols + c] = finalColumn[r];
      }
    }

    setState(() {});
    await Future.delayed(const Duration(milliseconds: 300));

    if (_findMatches().isNotEmpty) {
      await _handleMatches();
    }

    if (_score >= _targetScore) {
      _timer?.cancel();
      _showLevelUp(); // Dito tatawagin ang update logic
    }
  }

  void _showLevelPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A2A3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "SELECT LEVEL",
                style: TextStyle(
                  color: Colors.yellowAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 300,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: gameLevels.length,
                  itemBuilder: (context, index) {
                    int lvl = index + 1;
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GameScreen(level: lvl),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.level == lvl
                              ? Colors.yellowAccent
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "$lvl",
                          style: TextStyle(
                            color: widget.level == lvl
                                ? Colors.black
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.yellowAccent, Color(0xFFFDD835), Color(0xFF263238)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(child: _buildGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          _infoBox("SCORE", "$_score", Colors.orangeAccent),
          _buildTimerCircle(),
          GestureDetector(
            onTap: _showLevelPicker,
            child: _infoBox("LEVEL", "${widget.level}", Colors.pinkAccent),
          ),
          IconButton(
            icon: const Icon(
              Icons.format_list_bulleted_rounded,
              color: Colors.black,
            ),
            onPressed: _showLevelPicker,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: LinearProgressIndicator(
          value: (_score / _targetScore).clamp(0.0, 1.0),
          backgroundColor: Colors.black12,
          valueColor: const AlwaysStoppedAnimation(Colors.deepOrangeAccent),
        ),
      ),
    );
  }

  Widget _buildTimerCircle() {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircularProgressIndicator(
          value: _secondsRemaining / _maxTimer,
          color: _secondsRemaining < 10 ? Colors.red : Colors.blueGrey,
          strokeWidth: 5,
        ),
        Text(
          "$_secondsRemaining",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _infoBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: rows * cols,
        itemBuilder: (context, index) => _buildTile(index),
      ),
    );
  }

  Widget _buildTile(int index) {
    int colorIdx = _gridItems[index];
    bool isEmpty = colorIdx == -1;
    return GestureDetector(
      onPanUpdate: (d) {
        if (_isProcessing) return;
        if (d.delta.dx > 10) {
          _swapTiles(index, index + 1);
        } else if (d.delta.dx < -10) {
          _swapTiles(index, index - 1);
        } else if (d.delta.dy > 10) {
          _swapTiles(index, index + cols);
        } else if (d.delta.dy < -10) {
          _swapTiles(index, index - cols);
        }
      },
      child: AnimatedScale(
        scale: isEmpty ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: isEmpty ? Colors.transparent : _vibrantColors[colorIdx],
            borderRadius: BorderRadius.circular(10),
            boxShadow: isEmpty
                ? []
                : [
                    const BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(2, 2),
                    ),
                  ],
          ),
          child: const Icon(
            Icons.star_rounded,
            color: Colors.white54,
            size: 16,
          ),
        ),
      ),
    );
  }

  // --- UPDATED: LEVEL UP LOGIC WITH FIREBASE ---
  void _showLevelUp() async {
    try {
      int nextLevel = widget.level + 1;

      // I-check muna ang current progress sa Firebase
      var doc = await FirebaseFirestore.instance
          .collection('players')
          .doc('user_123')
          .get();

      int currentFirestoreLevel = 1;
      if (doc.exists && doc.data() != null) {
        currentFirestoreLevel = doc.data()!['completedLevel'] ?? 1;
      }

      // I-uunlock lang ang bago kung mas mataas ang natapos na level
      if (nextLevel > currentFirestoreLevel) {
        await FirebaseFirestore.instance
            .collection('players')
            .doc('user_123')
            .set({'completedLevel': nextLevel}, SetOptions(merge: true));
        debugPrint("Progress saved: Unlocked Level $nextLevel");
      }
    } catch (e) {
      debugPrint("Firebase Save Error: $e");
    }

    if (!mounted) return;

    _showDialog(
      "LEVEL COMPLETE! 🎉",
      "Target reached!",
      Colors.greenAccent,
      () {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GameScreen(level: widget.level + 1),
          ),
        );
      },
    );
  }

  void _showGameOver() {
    _showDialog("GAME OVER 💀", "Time's up!", Colors.redAccent, () {
      Navigator.pop(context);
      _startNewLevel();
    });
  }

  void _showDialog(
    String title,
    String body,
    Color color,
    VoidCallback onAction,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2A3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        content: Text(body, style: const TextStyle(color: Colors.white70)),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: color),
            onPressed: onAction,
            child: const Text(
              "CONTINUE",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
