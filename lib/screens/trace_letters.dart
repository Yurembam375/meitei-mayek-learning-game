import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../data/meitei_letters.dart';

class TraceLettersScreen extends StatefulWidget {
  const TraceLettersScreen({super.key});

  @override
  State<TraceLettersScreen> createState() => _TraceLettersScreenState();
}

class _TraceLettersScreenState extends State<TraceLettersScreen> {
  List<Offset?> points = [];
  String currentLetter = meiteiMayekLetters[0];
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _speakLetter(currentLetter);
  }

  Future<void> _speakLetter(String letter) async {
    await flutterTts.stop();
    await flutterTts.setLanguage("en-IN");
    await flutterTts.setPitch(1.1);
    await flutterTts.setSpeechRate(0.4);
    await flutterTts.speak(letter);
  }

  void _nextLetter() {
    final currentIndex = meiteiMayekLetters.indexOf(currentLetter);
    final nextIndex = (currentIndex + 1) % meiteiMayekLetters.length;
    setState(() {
      currentLetter = meiteiMayekLetters[nextIndex];
      points.clear();
    });
    _speakLetter(currentLetter);
  }

  void _previousLetter() {
    final currentIndex = meiteiMayekLetters.indexOf(currentLetter);
    final prevIndex = (currentIndex - 1 + meiteiMayekLetters.length) %
        meiteiMayekLetters.length;
    setState(() {
      currentLetter = meiteiMayekLetters[prevIndex];
      points.clear();
    });
    _speakLetter(currentLetter);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive font sizes
    final headlineFont = screenWidth * 0.07; // e.g., 7% of width
    final letterFontSize = screenWidth * 0.5; // letter takes half screen width

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text("Trace Letters"),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          SizedBox(height: screenHeight * 0.02),
          Text("Trace this letter:",
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontSize: headlineFont)),
          SizedBox(height: screenHeight * 0.01),
          Expanded(
            child: Center(
              child: Stack(
                children: [
                  // Letter outline
                  Center(
                    child: Text(
                      currentLetter,
                      style: TextStyle(
                        fontSize: letterFontSize,
                        color: theme.colorScheme.primary.withOpacity(0.2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Drawing layer
                  GestureDetector(
                    onPanUpdate: (details) {
                      RenderBox renderBox =
                          context.findRenderObject() as RenderBox;
                      setState(() {
                        points.add(
                            renderBox.globalToLocal(details.globalPosition));
                      });
                    },
                    onPanEnd: (details) => points.add(null),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: SimpleLetterPainter(points: points),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _previousLetter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.08,
                      vertical: screenHeight * 0.015),
                ),
                child: const Text("Previous"),
              ),
              ElevatedButton(
                onPressed: _nextLetter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.08,
                      vertical: screenHeight * 0.015),
                ),
                child: const Text("Next"),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }
}

class SimpleLetterPainter extends CustomPainter {
  final List<Offset?> points;

  SimpleLetterPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SimpleLetterPainter oldDelegate) => true;
}
