// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:confetti/confetti.dart';
// import 'package:audioplayers/audioplayers.dart';
// import '../data/meitei_letters.dart';

// class MemoryCardGameScreen extends ConsumerStatefulWidget {
//   const MemoryCardGameScreen({super.key});

//   @override
//   ConsumerState<MemoryCardGameScreen> createState() =>
//       _MemoryCardGameScreenState();
// }

// class _MemoryCardGameScreenState extends ConsumerState<MemoryCardGameScreen> {
//   late List<String> cards;
//   late List<bool> cardFlipped;
//   late List<bool> cardMatched;
//   int? firstCardIndex;
//   int score = 0;
//   bool canTap = true;

//   late ConfettiController _confettiController;
//   final AudioPlayer _audioPlayer = AudioPlayer();

//   @override
//   void initState() {
//     super.initState();
//     initializeCards();
//     _confettiController = ConfettiController(
//       duration: const Duration(seconds: 1),
//     );
//   }

//   @override
//   void dispose() {
//     _confettiController.dispose();
//     _audioPlayer.dispose();
//     super.dispose();
//   }

//   void initializeCards() {
//     final random = Random();
//     final selectedLetters = <String>[];

//     while (selectedLetters.length < 8) {
//       final letter =
//           meiteiMayekLetters[random.nextInt(meiteiMayekLetters.length)];
//       if (!selectedLetters.contains(letter)) selectedLetters.add(letter);
//     }

//     cards = [...selectedLetters, ...selectedLetters];
//     cards.shuffle();

//     cardFlipped = List.filled(cards.length, false);
//     cardMatched = List.filled(cards.length, false);
//     firstCardIndex = null;
//     score = 0;
//     canTap = true;
//   }

//   void playSound(String assetPath) async {
//     await _audioPlayer.play(AssetSource(assetPath));
//   }
//   void flipCard(int index) async {
//     if (!canTap) return; // prevent tapping during animation
//     if (cardFlipped[index] || cardMatched[index]) return;
//  //   // Tap sound
//     playSound('sounds/tap.mp3');
//     setState(() {
//       cardFlipped[index] = true;
//     });

//     if (firstCardIndex == null) {
//       firstCardIndex = index; // first card selected
//     } else {
//       final secondCardIndex = index;
//       final localFirstIndex = firstCardIndex; // capture first index safely

//       if (cards[localFirstIndex!] == cards[secondCardIndex]) {
//         // Match found
//         setState(() {
//           cardMatched[localFirstIndex] = true;
//           cardMatched[secondCardIndex] = true;
//           score++;
//         });
        

//         // Play confetti
//         _confettiController.play();

//         // Play correct match sound
//         playSound('sounds/correct.mp3');

//         // Reset first card before showing dialog
//         firstCardIndex = null;

//         // Show match dialog after short delay
//         await Future.delayed(const Duration(milliseconds: 300));
//         if (mounted) {
//           showDialog(
//             context: context,
//             builder: (_) => AlertDialog(
//               title: const Text("It's a Match!"),
//               content: Text("Matched: ${cards[localFirstIndex]}"),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   child: const Text("OK"),
//                 ),
//               ],
//             ),
//           );
//         }
//       } else {
//         // Not matched → flip back after 1 second
//         canTap = false;
//         await Future.delayed(const Duration(seconds: 1));
//         setState(() {
//           cardFlipped[localFirstIndex] = false;
//           cardFlipped[secondCardIndex] = false;
//         });
//         firstCardIndex = null;
//         canTap = true;
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;

//     final gridSpacing = screenWidth * 0.02;
//     final gridPadding = screenWidth * 0.04;
//     final cardFontSize = screenWidth * 0.08;
//     final borderRadius = screenWidth * 0.04;

//     return Scaffold(
//       backgroundColor: theme.colorScheme.surface,
//       appBar: AppBar(
//         title: const Text("Memory Card Game"),
//         centerTitle: true,
//         backgroundColor: theme.colorScheme.primaryContainer,
//       ),
//       body: Stack(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(gridPadding),
//             child: Column(
//               children: [
//                 Text(
//                   "Score: $score",
//                   style: theme.textTheme.titleLarge?.copyWith(
//                     fontSize: screenWidth * 0.06,
//                   ),
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//                 Expanded(
//                   child: GridView.builder(
//                     itemCount: cards.length,
//                     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 4,
//                       mainAxisSpacing: gridSpacing,
//                       crossAxisSpacing: gridSpacing,
//                       childAspectRatio: 1,
//                     ),
//                     itemBuilder: (context, index) {
//                       final isFlipped =
//                           cardFlipped[index] || cardMatched[index];
//                       return GestureDetector(
//                         onTap: () => flipCard(index),
//                         child: AnimatedContainer(
//                           duration: const Duration(milliseconds: 300),
//                           decoration: BoxDecoration(
//                             color: isFlipped
//                                 ? theme.colorScheme.primaryContainer
//                                 : theme.colorScheme.secondaryContainer,
//                             borderRadius: BorderRadius.circular(borderRadius),
//                           ),
//                           alignment: Alignment.center,
//                           child: isFlipped
//                               ? Text(
//                                   cards[index],
//                                   style: TextStyle(
//                                     fontSize: cardFontSize,
//                                     fontWeight: FontWeight.bold,
//                                     color: theme.colorScheme.onPrimaryContainer,
//                                   ),
//                                 )
//                               : const SizedBox.shrink(),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//                 ElevatedButton(
//                   onPressed: () => setState(initializeCards),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: theme.colorScheme.primaryContainer,
//                     foregroundColor: theme.colorScheme.onPrimaryContainer,
//                     padding: EdgeInsets.symmetric(
//                       vertical: screenHeight * 0.015,
//                       horizontal: screenWidth * 0.08,
//                     ),
//                   ),
//                   child: Text(
//                     "Restart",
//                     style: TextStyle(fontSize: screenWidth * 0.05),
//                   ),
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//               ],
//             ),
//           ),
//           Align(
//             alignment: Alignment.topCenter,
//             child: ConfettiWidget(
//               confettiController: _confettiController,
//               blastDirectionality: BlastDirectionality.explosive,
//               shouldLoop: false,
//               colors: const [
//                 Colors.green,
//                 Colors.blue,
//                 Colors.orange,
//                 Colors.pink,
//                 Colors.purple,
//               ],
//               emissionFrequency: 0.05,
//               numberOfParticles: 20,
//               gravity: 0.1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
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
  int? firstCardIndex;
  int score = 0;
  bool canTap = true;

  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    initializeCards();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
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

  void playSound(String assetPath) async {
    await _audioPlayer.play(AssetSource(assetPath));
  }

  void flipCard(int index) async {
    if (!canTap) return;
    if (cardFlipped[index] || cardMatched[index]) return;

    playSound('sounds/tap.mp3');

    if (!mounted) return;
    setState(() {
      cardFlipped[index] = true;
    });

    if (firstCardIndex == null) {
      firstCardIndex = index;
    } else {
      final secondCardIndex = index;
      final localFirstIndex = firstCardIndex;

      if (cards[localFirstIndex!] == cards[secondCardIndex]) {
        if (!mounted) return;
        setState(() {
          cardMatched[localFirstIndex] = true;
          cardMatched[secondCardIndex] = true;
          score++;
        });

        _confettiController.play();
        playSound('sounds/correct.mp3');

        firstCardIndex = null;

        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("It's a Match!"),
            content: Text("Matched: ${cards[localFirstIndex]}"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      } else {
        canTap = false;
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return;

        setState(() {
          cardFlipped[localFirstIndex] = false;
          cardFlipped[secondCardIndex] = false;
        });

        firstCardIndex = null;
        canTap = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final gridSpacing = screenWidth * 0.02;
    final gridPadding = screenWidth * 0.04;
    final cardFontSize = screenWidth * 0.08;
    final borderRadius = screenWidth * 0.04;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text("Memory Card Game"),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: Stack(
        children: [
          Padding(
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
                      final isFlipped =
                          cardFlipped[index] || cardMatched[index];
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
                                    color:
                                        theme.colorScheme.onPrimaryContainer,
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
                  onPressed: () {
                    if (!mounted) return;
                    setState(() => initializeCards());
                  },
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
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.orange,
                Colors.pink,
                Colors.purple,
              ],
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
