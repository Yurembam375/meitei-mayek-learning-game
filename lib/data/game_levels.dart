
import 'package:meitei_game/model/game_level.dart';

import 'meitei_letters.dart';

final List<GameLevel> gameLevels = [
  GameLevel(
    name: "Beginner",
    optionsCount: 6,
    availableLetters: meiteiMayekLetters.sublist(0, 6),
  ),
  GameLevel(
    name: "Intermediate",
    optionsCount: 9,
    availableLetters: meiteiMayekLetters,
  ),
  GameLevel(
    name: "Advanced",
    optionsCount: 9,
    availableLetters: meiteiMayekLetters,
    timedMode: true,
  ),
];
