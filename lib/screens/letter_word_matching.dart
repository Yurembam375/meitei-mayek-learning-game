import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/meitei_letter_words.dart';

class LetterWordMatchingScreen extends ConsumerStatefulWidget {
  const LetterWordMatchingScreen({super.key});

  @override
  ConsumerState<LetterWordMatchingScreen> createState() =>
      _LetterWordMatchingScreenState();
}

class _LetterWordMatchingScreenState
    extends ConsumerState<LetterWordMatchingScreen> {
  late String currentLetter;
  late List<String> options; // 4 words to choose from
  int score = 0;

  @override
  void initState() {
    super.initState();
    generateNewQuestion();
  }

  void generateNewQuestion() {
    final allLetters = meiteiLetterWords.keys.toList()..shuffle();
    currentLetter = allLetters.first;

    // Correct word
    final correctWord = meiteiLetterWords[currentLetter]!;

    // Pick 3 wrong words randomly
    final wrongWords =
        meiteiLetterWords.values.where((w) => w != correctWord).toList()
          ..shuffle();

    options = [correctWord, ...wrongWords.take(3)];
    options.shuffle();

    setState(() {});
  }

  void checkAnswer(String selectedWord) {
    final theme = Theme.of(context);
    final correctWord = meiteiLetterWords[currentLetter]!;

    if (selectedWord == correctWord) {
      setState(() {
        score++;
      });
      showDialog(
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
      showDialog(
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // MediaQuery for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final scoreFontSize = screenWidth * 0.06;
    final instructionFontSize = screenWidth * 0.05;
    final letterFontSize = screenWidth * 0.25;
    final buttonFontSize = screenWidth * 0.045;
    final buttonPadding = screenHeight * 0.02;
    final gridSpacing = screenWidth * 0.04;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          "Letter → Word Matching",
          style: TextStyle(fontSize: screenWidth * 0.055),
        ),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          children: [
            Text("Score: $score",
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontSize: scoreFontSize)),
            SizedBox(height: screenHeight * 0.03),
            Text(
              "Tap the correct word for:",
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontSize: instructionFontSize),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              currentLetter,
              style: TextStyle(
                fontSize: letterFontSize,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: gridSpacing,
                crossAxisSpacing: gridSpacing,
                children: options.map((word) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor:
                          theme.colorScheme.onSecondaryContainer,
                      padding: EdgeInsets.symmetric(vertical: buttonPadding),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => checkAnswer(word),
                    child: Text(
                      word,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontSize: buttonFontSize),
                      textAlign: TextAlign.center,
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            ElevatedButton(
              onPressed: generateNewQuestion,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                padding: EdgeInsets.symmetric(vertical: buttonPadding * 0.8),
              ),
              child: Text(
                "Next Question",
                style: TextStyle(fontSize: buttonFontSize),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
