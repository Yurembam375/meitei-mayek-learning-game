import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:meitei_game/model/game_level.dart';
import '../data/game_levels.dart';

class AlphabetGameScreen extends ConsumerStatefulWidget {
  final int levelIndex;

  const AlphabetGameScreen({
    super.key,
    required this.levelIndex,
  });

  @override
  ConsumerState<AlphabetGameScreen> createState() =>
      _AlphabetGameScreenState();
}

class _AlphabetGameScreenState extends ConsumerState<AlphabetGameScreen>
    with SingleTickerProviderStateMixin {
  late String correctLetter;
  late List<String> options;
  late GameLevel currentLevel;

  int score = 0;

  final FlutterTts flutterTts = FlutterTts();

  /// Audio players
  final AudioPlayer bgPlayer = AudioPlayer();
  final AudioPlayer sfxPlayer = AudioPlayer();

  late ConfettiController confettiController;
  String selectedLetter = "";
@override
void initState() {
  super.initState();

  currentLevel = gameLevels[widget.levelIndex];

  // TTS
  flutterTts.setLanguage("en-IN");
  flutterTts.setPitch(1.0);
  flutterTts.setSpeechRate(0.4);

  // Confetti
  confettiController = ConfettiController(duration: const Duration(seconds: 1));

  // Background Audio Context (MUST HAVE)
  bgPlayer.setAudioContext(AudioContext(
    android: AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
      //options: [AVAudioSessionOptions.mixWithOthers],
    ),
  ));

  playBackgroundMusic();
  generateNewQuestion();
}

  // 🔊 Background music loop
  Future<void> playBackgroundMusic() async {
    await bgPlayer.setReleaseMode(ReleaseMode.loop);
    await bgPlayer.play(AssetSource("sounds/background.mp3"));
  }

  // 🔊 Speak the letter
  Future<void> speakLetter(String letter) async {
    await flutterTts.stop();
    await flutterTts.speak(letter);
  }

  // Create a new question
  void generateNewQuestion() {
    final random = Random();

    correctLetter = currentLevel
        .availableLetters[random.nextInt(currentLevel.availableLetters.length)];

    options = {correctLetter}.toList();

    while (options.length < currentLevel.optionsCount) {
      options.add(currentLevel.availableLetters[
          random.nextInt(currentLevel.availableLetters.length)]);
    }

    options.shuffle();
    speakLetter(correctLetter);
    setState(() {});
  }

  void checkAnswer(String selected) async {
    selectedLetter = selected;
    setState(() {});

    await speakLetter(selected);
    final theme = Theme.of(context);

    if (selected == correctLetter) {
      // 🔊 Correct sound
      await sfxPlayer.play(AssetSource("sounds/correct.mp3"));

      confettiController.play();
      score++;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: theme.colorScheme.primaryContainer,
          title: Text("Correct! ⭐",
              style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer)),
          content: Text("Good job!",
              style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                selectedLetter = "";
                generateNewQuestion();
              },
              child: const Text("Next"),
            ),
          ],
        ),
      );
    } else {
      // 🔊 Wrong sound
      await sfxPlayer.play(AssetSource("sounds/incorrect.mp3"));

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: theme.colorScheme.errorContainer,
          title: Text("Oops! ❌",
              style: TextStyle(
                  color: theme.colorScheme.onErrorContainer)),
          content: Text("Wrong letter",
              style: TextStyle(
                  color: theme.colorScheme.onErrorContainer)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                selectedLetter = "";
                setState(() {});
              },
              child: const Text("Try Again"),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    bgPlayer.stop();
    bgPlayer.dispose();
    sfxPlayer.dispose();

    confettiController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive sizes
    final letterFontSize = screenWidth * 0.2;
    final buttonFontSize = screenWidth * 0.08;
    final scoreFontSize = screenWidth * 0.05;
    final gridSpacing = screenWidth * 0.04;
    final crossAxisCount = screenWidth > 600 ? 4 : 3;
    final buttonBorderRadius = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primaryContainer,
        title: Text("Meitei Mayek – Level ${widget.levelIndex + 1}",
            style: TextStyle(fontSize: screenWidth * 0.05)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              children: [
                Text("Tap the letter:",
                    style: theme.textTheme.headlineMedium!
                        .copyWith(fontSize: screenWidth * 0.06)),
                SizedBox(height: screenHeight * 0.01),
                Text(correctLetter,
                    style: TextStyle(
                        fontSize: letterFontSize,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: screenHeight * 0.02),
                Text("Score: $score",
                    style: theme.textTheme.titleLarge!
                        .copyWith(fontSize: scoreFontSize)),
                SizedBox(height: screenHeight * 0.03),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: gridSpacing,
                    crossAxisSpacing: gridSpacing,
                    children: options.map((letter) {
                      return AnimatedScale(
                        scale: selectedLetter == letter ? 0.9 : 1.0,
                        duration: const Duration(milliseconds: 150),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.surface,
                            foregroundColor: theme.colorScheme.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(buttonBorderRadius),
                            ),
                            elevation: 3,
                          ),
                          onPressed: () => checkAnswer(letter),
                          child: Text(letter,
                              style: TextStyle(fontSize: buttonFontSize)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Confetti Animation
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
            ),
          ),
        ],
      ),
    );
  }
}
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:confetti/confetti.dart';
// import 'package:audioplayers/audioplayers.dart';

// import 'package:meitei_game/model/game_level.dart';
// import '../data/game_levels.dart';
// import '../core/controllers/timer_controller.dart';

// class AlphabetGameScreen extends ConsumerStatefulWidget {
//   final int levelIndex;
//   final bool isAdvancedMode;

//   const AlphabetGameScreen({
//     super.key,
//     required this.levelIndex,
//     this.isAdvancedMode = true,
//   });

//   @override
//   ConsumerState<AlphabetGameScreen> createState() =>
//       _AlphabetGameScreenState();
// }

// class _AlphabetGameScreenState extends ConsumerState<AlphabetGameScreen>
//     with SingleTickerProviderStateMixin {
//   late String correctLetter;
//   late List<String> options;
//   late GameLevel currentLevel;

//   int score = 0;

//   final FlutterTts flutterTts = FlutterTts();

//   final AudioPlayer bgPlayer = AudioPlayer();
//   final AudioPlayer sfxPlayer = AudioPlayer();

//   late ConfettiController confettiController;
//   String selectedLetter = "";

//   @override
//   void initState() {
//     super.initState();

//     currentLevel = gameLevels[widget.levelIndex];

//     flutterTts.setLanguage("en-IN");
//     flutterTts.setPitch(1.0);
//     flutterTts.setSpeechRate(0.4);

//     confettiController = ConfettiController(duration: const Duration(seconds: 1));

//     bgPlayer.setAudioContext(
//       AudioContext(
//         android: AudioContextAndroid(
//           isSpeakerphoneOn: false,
//           stayAwake: false,
//           contentType: AndroidContentType.music,
//           usageType: AndroidUsageType.media,
//           audioFocus: AndroidAudioFocus.none,
//         ),
//         iOS: AudioContextIOS(
//           category: AVAudioSessionCategory.ambient,
//         ),
//       ),
//     );

//     playBackgroundMusic();

//     /// 🔥 FIX: No provider updates inside initState
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       generateNewQuestion();
//     });
//   }

//   Future<void> playBackgroundMusic() async {
//     await bgPlayer.setReleaseMode(ReleaseMode.loop);
//     await bgPlayer.play(AssetSource("sounds/background.mp3"));
//   }

//   Future<void> speakLetter(String letter) async {
//     await flutterTts.stop();
//     await flutterTts.speak(letter);
//   }

//   void generateNewQuestion() {
//     final timerCtrl = ref.read(timerProvider.notifier);

//     if (widget.isAdvancedMode) {
//       timerCtrl.reset();
//       timerCtrl.start(); // SAFE NOW
//     }

//     final random = Random();
//     correctLetter = currentLevel
//         .availableLetters[random.nextInt(currentLevel.availableLetters.length)];

//     options = {correctLetter}.toList();

//     while (options.length < currentLevel.optionsCount) {
//       options.add(currentLevel.availableLetters[
//           random.nextInt(currentLevel.availableLetters.length)]);
//     }

//     options.shuffle();

//     speakLetter(correctLetter);

//     setState(() {});
//   }

//   void checkAnswer(String selected) async {
//     final timerCtrl = ref.read(timerProvider.notifier);

//     if (widget.isAdvancedMode) timerCtrl.pause();

//     selectedLetter = selected;
//     setState(() {});

//     await speakLetter(selected);
//     final theme = Theme.of(context);

//     if (selected == correctLetter) {
//       await sfxPlayer.play(AssetSource("sounds/correct.mp3"));
//       confettiController.play();
//       score++;

//       showDialog(
//         context: context,
//         builder: (_) => AlertDialog(
//           backgroundColor: theme.colorScheme.primaryContainer,
//           title: Text("Correct! ⭐",
//               style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
//           content: Text("Good job!",
//               style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 selectedLetter = "";
//                 generateNewQuestion();
//               },
//               child: const Text("Next"),
//             ),
//           ],
//         ),
//       );
//     } else {
//       await sfxPlayer.play(AssetSource("sounds/incorrect.mp3"));

//       showDialog(
//         context: context,
//         builder: (_) => AlertDialog(
//           backgroundColor: theme.colorScheme.errorContainer,
//           title: Text("Oops! ❌",
//               style: TextStyle(color: theme.colorScheme.onErrorContainer)),
//           content: Text("Wrong letter",
//               style: TextStyle(color: theme.colorScheme.onErrorContainer)),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 selectedLetter = "";
//                 setState(() {});
//               },
//               child: const Text("Try Again"),
//             ),
//           ],
//         ),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     bgPlayer.stop();
//     bgPlayer.dispose();
//     sfxPlayer.dispose();
//     confettiController.dispose();
//     flutterTts.stop();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;

//     final timer = ref.watch(timerProvider);

//     final letterFontSize = screenWidth * 0.2;
//     final scoreFontSize = screenWidth * 0.05;
//     final gridSpacing = screenWidth * 0.04;
//     final crossAxisCount = screenWidth > 600 ? 4 : 3;
//     final buttonBorderRadius = screenWidth * 0.05;
//     final buttonFontSize = screenWidth * 0.08;

//     return Scaffold(
//       backgroundColor: theme.colorScheme.surface,
//       appBar: AppBar(
//         backgroundColor: theme.colorScheme.primaryContainer,
//         title: Text(
//           "Level ${widget.levelIndex + 1}",
//           style: TextStyle(fontSize: screenWidth * 0.05),
//         ),
//         centerTitle: true,
//       ),
//       body: Stack(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(screenWidth * 0.04),
//             child: Column(
//               children: [
//                 Text(
//                   "Tap the letter:",
//                   style: theme.textTheme.headlineMedium!
//                       .copyWith(fontSize: screenWidth * 0.06),
//                 ),

//                 SizedBox(height: screenHeight * 0.015),

//                 if (widget.isAdvancedMode)
//                   Text(
//                     "⏱ Time: ${timer.seconds}s",
//                     style: TextStyle(
//                       fontSize: screenWidth * 0.06,
//                       fontWeight: FontWeight.bold,
//                       color: theme.colorScheme.primary,
//                     ),
//                   ),

//                 SizedBox(height: screenHeight * 0.02),

//                 Text(
//                   correctLetter,
//                   style: TextStyle(
//                     fontSize: letterFontSize,
//                     color: theme.colorScheme.primary,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),

//                 SizedBox(height: screenHeight * 0.015),

//                 Text(
//                   "Score: $score",
//                   style: theme.textTheme.titleLarge!
//                       .copyWith(fontSize: scoreFontSize),
//                 ),

//                 SizedBox(height: screenHeight * 0.03),

//                 Expanded(
//                   child: GridView.count(
//                     crossAxisCount: crossAxisCount,
//                     mainAxisSpacing: gridSpacing,
//                     crossAxisSpacing: gridSpacing,
//                     children: options.map((letter) {
//                       return AnimatedScale(
//                         scale: selectedLetter == letter ? 0.9 : 1.0,
//                         duration: const Duration(milliseconds: 150),
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: theme.colorScheme.surface,
//                             foregroundColor: theme.colorScheme.onSurface,
//                             shape: RoundedRectangleBorder(
//                               borderRadius:
//                                   BorderRadius.circular(buttonBorderRadius),
//                             ),
//                             elevation: 3,
//                           ),
//                           onPressed: () => checkAnswer(letter),
//                           child: Text(
//                             letter,
//                             style: TextStyle(fontSize: buttonFontSize),
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           Align(
//             alignment: Alignment.topCenter,
//             child: ConfettiWidget(
//               confettiController: confettiController,
//               blastDirection: pi / 2,
//               emissionFrequency: 0.05,
//               numberOfParticles: 20,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
