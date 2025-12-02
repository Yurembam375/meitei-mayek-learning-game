import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/meitei_letters.dart';

class MemoryCardGameScreen extends ConsumerStatefulWidget {
  const MemoryCardGameScreen({super.key});

  @override
  ConsumerState<MemoryCardGameScreen> createState() =>
      _MemoryCardGameScreenState();
}

class _MemoryCardGameScreenState extends ConsumerState<MemoryCardGameScreen> {
  late List<String> cards;
  late List<bool> cardFlipped;
  late List<bool> cardMatched;
  int? firstCardIndex; // keep track of the first flipped card
  int score = 0;
  bool canTap = true; // prevent tapping during delay

  @override
  void initState() {
    super.initState();
    initializeCards();
  }

  void initializeCards() {
    final random = Random();
    final selectedLetters = <String>[];

    while (selectedLetters.length < 8) {
      final letter =
          meiteiMayekLetters[random.nextInt(meiteiMayekLetters.length)];
      if (!selectedLetters.contains(letter)) selectedLetters.add(letter);
    }

    cards = [...selectedLetters, ...selectedLetters];
    cards.shuffle();

    cardFlipped = List.filled(cards.length, false);
    cardMatched = List.filled(cards.length, false);
    firstCardIndex = null;
    score = 0;
    canTap = true;
  }

  void flipCard(int index) async {
    if (!canTap) return; // prevent tapping during animation
    if (cardFlipped[index] || cardMatched[index]) return;

    setState(() {
      cardFlipped[index] = true;
    });

    if (firstCardIndex == null) {
      firstCardIndex = index; // first card selected
    } else {
      // second card selected, check match
      final secondCardIndex = index;
      if (cards[firstCardIndex!] == cards[secondCardIndex]) {
        // match found
        setState(() {
          cardMatched[firstCardIndex!] = true;
          cardMatched[secondCardIndex] = true;
          score++;
        });
      } else {
        // not matched → flip back after 1 second
        canTap = false;
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          cardFlipped[firstCardIndex!] = false;
          cardFlipped[secondCardIndex] = false;
        });
        canTap = true;
      }
      firstCardIndex = null; // reset first card
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // MediaQuery for responsiveness
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final gridSpacing = screenWidth * 0.02;
    final gridPadding = screenWidth * 0.04;
    final cardFontSize = screenWidth * 0.08; // 8% of screen width
    final borderRadius = screenWidth * 0.04;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text("Memory Card Game"),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: EdgeInsets.all(gridPadding),
        child: Column(
          children: [
            Text(
              "Score: $score",
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: screenWidth * 0.06,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Expanded(
              child: GridView.builder(
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: gridSpacing,
                  crossAxisSpacing: gridSpacing,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final isFlipped = cardFlipped[index] || cardMatched[index];
                  return GestureDetector(
                    onTap: () => flipCard(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isFlipped
                            ? theme.colorScheme.primaryContainer
                            : theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(borderRadius),
                      ),
                      alignment: Alignment.center,
                      child: isFlipped
                          ? Text(
                              cards[index],
                              style: TextStyle(
                                fontSize: cardFontSize,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            ElevatedButton(
              onPressed: () => setState(initializeCards),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                padding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.015,
                  horizontal: screenWidth * 0.08,
                ),
              ),
              child: Text(
                "Restart",
                style: TextStyle(fontSize: screenWidth * 0.05),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}
