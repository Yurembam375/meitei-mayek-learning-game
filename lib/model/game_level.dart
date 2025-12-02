class GameLevel {
  final String name;
  final int optionsCount;
  final List<String> availableLetters;
  final bool timedMode;

  GameLevel({
    required this.name,
    required this.optionsCount,
    required this.availableLetters,
    this.timedMode = false,
  });
}
