import 'package:flutter/material.dart';
import 'package:meitei_game/screens/alphabet_game.dart';
import '../data/game_levels.dart';

class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final cardMargin = screenWidth * 0.03; // margin around cards
    final titleFontSize = screenWidth * 0.055; // responsive title
    final subtitleFontSize = screenWidth * 0.04; // responsive subtitle
    final iconSize = screenWidth * 0.06; // trailing icon size

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Select Level",
          style: TextStyle(fontSize: screenWidth * 0.06),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: gameLevels.length,
        itemBuilder: (context, index) {
          final level = gameLevels[index];
          return Card(
            margin: EdgeInsets.all(cardMargin),
            child: ListTile(
              title: Text(
                level.name,
                style: TextStyle(fontSize: titleFontSize, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                level.timedMode
                    ? "Timed Mode"
                    : "${level.optionsCount} letters",
                style: TextStyle(fontSize: subtitleFontSize),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: iconSize,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AlphabetGameScreen(levelIndex: index),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
