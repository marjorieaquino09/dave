class LevelData {
  final int levelNumber;
  final int timerSeconds;
  final int targetScore;
  final int numberOfColors; // Bilang ng kulay (4=Madali, 6=Mahirap)

  LevelData({
    required this.levelNumber,
    required this.timerSeconds,
    required this.targetScore,
    required this.numberOfColors,
  });
}

final List<LevelData> gameLevels = [
  LevelData(levelNumber: 1, timerSeconds: 30, targetScore: 250, numberOfColors: 4),
  LevelData(levelNumber: 2, timerSeconds: 60, targetScore: 500, numberOfColors: 5),
  LevelData(levelNumber: 3, timerSeconds: 90, targetScore: 750, numberOfColors: 6),
  LevelData(levelNumber: 4, timerSeconds: 120, targetScore: 1000, numberOfColors: 6),
  LevelData(levelNumber: 5, timerSeconds: 150, targetScore: 1250, numberOfColors: 6),
  LevelData(levelNumber: 6, timerSeconds: 160, targetScore: 1500, numberOfColors: 6),
  LevelData(levelNumber: 7, timerSeconds: 170, targetScore: 1750, numberOfColors: 6),
  LevelData(levelNumber: 8, timerSeconds: 180, targetScore: 2000, numberOfColors: 6),
  LevelData(levelNumber: 9, timerSeconds: 190, targetScore: 2250, numberOfColors: 6),
  LevelData(levelNumber: 10, timerSeconds: 200, targetScore: 2500, numberOfColors: 6),
  LevelData(levelNumber: 11, timerSeconds: 210, targetScore: 2750, numberOfColors: 6),
  LevelData(levelNumber: 12, timerSeconds: 220, targetScore: 3000, numberOfColors: 6),
  LevelData(levelNumber: 13, timerSeconds: 230, targetScore: 3250, numberOfColors: 6),
  LevelData(levelNumber: 14, timerSeconds: 240, targetScore: 3500, numberOfColors: 6),
  LevelData(levelNumber: 15, timerSeconds: 250, targetScore: 3750, numberOfColors: 6),
  LevelData(levelNumber: 16, timerSeconds: 260, targetScore: 4000, numberOfColors: 6),
  LevelData(levelNumber: 17, timerSeconds: 270, targetScore: 4250, numberOfColors: 6),
  LevelData(levelNumber: 18, timerSeconds: 280, targetScore: 4500, numberOfColors: 6),
  LevelData(levelNumber: 19, timerSeconds: 290, targetScore: 4750, numberOfColors: 6),
  LevelData(levelNumber: 20, timerSeconds: 300, targetScore: 5000, numberOfColors: 6),
  LevelData(levelNumber: 21, timerSeconds: 300, targetScore: 5250, numberOfColors: 6),
  LevelData(levelNumber: 22, timerSeconds: 300, targetScore: 5500, numberOfColors: 6),
  LevelData(levelNumber: 23, timerSeconds: 300, targetScore: 5750, numberOfColors: 6),
  LevelData(levelNumber: 24, timerSeconds: 300, targetScore: 6000, numberOfColors: 6),
  LevelData(levelNumber: 25, timerSeconds: 300, targetScore: 6250, numberOfColors: 6),
  LevelData(levelNumber: 26, timerSeconds: 300, targetScore: 6500, numberOfColors: 6),
  LevelData(levelNumber: 27, timerSeconds: 300, targetScore: 6750, numberOfColors: 6),
  LevelData(levelNumber: 28, timerSeconds: 300, targetScore: 7000, numberOfColors: 6),
  LevelData(levelNumber: 29, timerSeconds: 300, targetScore: 7250, numberOfColors: 6),
  LevelData(levelNumber: 30, timerSeconds: 300, targetScore: 7500, numberOfColors: 6),
];