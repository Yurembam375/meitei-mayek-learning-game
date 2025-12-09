import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitei_game/core/provider/settings_provider.dart'
    show settingsProvider;
import 'package:meitei_game/screens/level_screen.dart';
import 'package:meitei_game/widget/drawer.dart';
import 'trace_letters.dart';
import 'letter_word_matching.dart';
import 'memory_card_game.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(settingsProvider).isDarkMode;

    final games = [
      {'title': 'Alphabet Tap Game', 'screen': const LevelScreen()},
      {'title': 'Trace Letters', 'screen': const TraceLettersScreen()},
      {
        'title': 'Letter → Word Matching',
        'screen': const LetterWordMatchingScreen(),
      },
      {'title': 'Memory Card Game', 'screen': const MemoryCardGameScreen()},
    ];
    // MediaQuery for responsive design
    final screenWidth = MediaQuery.of(context).size.width;

    final crossAxisCount = screenWidth > 600 ? 3 : 2; // more columns on tablets
    final cardFontSize = screenWidth * 0.05; // scales with width
    final gridSpacing = screenWidth * 0.04;
    final cardPadding = screenWidth * 0.03;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Meitei Mayek Learning",
          style: TextStyle(fontSize: screenWidth * 0.05),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              size: screenWidth * 0.07,
            ),
            onPressed: () {
              ref.read(settingsProvider.notifier).toggleDarkMode();
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: GridView.builder(
        padding: EdgeInsets.all(gridSpacing),
        itemCount: games.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: gridSpacing,
          crossAxisSpacing: gridSpacing,
          childAspectRatio: 1.0, // square cards
        ),
        itemBuilder: (context, index) {
          final game = games[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => game['screen'] as Widget),
              );
            },
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.04),
              ),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Text(
                    game['title'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: cardFontSize,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
