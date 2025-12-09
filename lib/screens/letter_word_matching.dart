import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/meitei_letter_words.dart';

class LetterWordMatchingScreen extends StatefulWidget {
  const LetterWordMatchingScreen({super.key});

  @override
  State<LetterWordMatchingScreen> createState() =>
      _LetterWordMatchingScreenState();
}

class _LetterWordMatchingScreenState extends State<LetterWordMatchingScreen> {
  late String currentLetter;
  late List<String> options;
  late ConfettiController confettiController;

  int score = 0;

  final AudioPlayer bgPlayer = AudioPlayer();
  final AudioPlayer sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );

    bgPlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );

    playBackgroundMusic();
    generateNewQuestion();
  }

  Future<void> playBackgroundMusic() async {
    bgPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    await bgPlayer.stop();
    bgPlayer.setReleaseMode(ReleaseMode.loop);
    await bgPlayer.play(AssetSource("sounds/background.mp3"));
  }

  void generateNewQuestion() {
    final allLetters = meiteiLetterWords.keys.toList()..shuffle();
    currentLetter = allLetters.first;

    final correctWord = meiteiLetterWords[currentLetter]!;
    final wrongWords =
        meiteiLetterWords.values.where((w) => w != correctWord).toList()
          ..shuffle();

    options = [correctWord, ...wrongWords.take(3)];
    options.shuffle();

    setState(() {});
  }

  Future<void> checkAnswer(String selectedWord) async {
    final theme = Theme.of(context);
    final correctWord = meiteiLetterWords[currentLetter]!;

    if (selectedWord == correctWord) {
      await sfxPlayer.play(AssetSource("sounds/correct.mp3"));
      confettiController.play();
      score++;

      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: theme.colorScheme.primaryContainer,
          title: Text(
            "Correct! ⭐",
            style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
          ),
          content: Text(
            "$currentLetter → $selectedWord is correct!",
            style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                generateNewQuestion();
              },
              child: const Text("Next"),
            ),
          ],
        ),
      );
    } else {
      await sfxPlayer.play(AssetSource("sounds/incorrect.mp3"));
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: theme.colorScheme.errorContainer,
          title: Text(
            "Oops! ❌",
            style: TextStyle(color: theme.colorScheme.onErrorContainer),
          ),
          content: Text(
            "$currentLetter → $selectedWord is wrong!",
            style: TextStyle(color: theme.colorScheme.onErrorContainer),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "Letter → Word Matching",
          style: TextStyle(fontSize: w * 0.055),
        ),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(w * 0.04),
            child: Column(
              children: [
                Text(
                  "Score: $score",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: w * 0.06,
                  ),
                ),
                SizedBox(height: h * 0.03),
                Text(
                  "Tap the correct word for:",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: w * 0.05,
                  ),
                ),
                SizedBox(height: h * 0.02),
                Text(
                  currentLetter,
                  style: TextStyle(
                    fontSize: w * 0.25,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                SizedBox(height: h * 0.03),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: w * 0.04,
                    crossAxisSpacing: w * 0.04,
                    children: options.map((word) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          foregroundColor:
                              theme.colorScheme.onSecondaryContainer,
                          padding: EdgeInsets.symmetric(vertical: h * 0.02),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => checkAnswer(word),
                        child: Text(
                          word,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: w * 0.045,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: h * 0.02),
                ElevatedButton(
                  onPressed: generateNewQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    padding: EdgeInsets.symmetric(
                      vertical: h * 0.015,
                      horizontal: w * 0.08,
                    ),
                  ),
                  child: Text(
                    "Next Question",
                    style: TextStyle(fontSize: w * 0.045),
                  ),
                ),
              ],
            ),
          ),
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
