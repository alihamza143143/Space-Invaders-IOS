import 'package:flutter/material.dart';
import 'dart:async';
import 'game_engine.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameEngine gameEngine;
  late AnimationController _animationController;
  late Timer _gameTimer;
  bool moveLeft = false;
  bool moveRight = false;
  bool shoot = false;

  @override
  void initState() {
    super.initState();
    gameEngine = GameEngine();

    // Game update loop
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      setState(() {
        gameEngine.update(moveLeft, moveRight, shoot);
        shoot = false; // Reset shoot after one frame
      });
    });
  }

  @override
  void dispose() {
    _gameTimer.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      gameEngine.gameState = GameState.playing;
      gameEngine.initGame();
    });
  }

  void _restartGame() {
    setState(() {
      gameEngine.reset();
    });
  }

  void _togglePause() {
    setState(() {
      if (gameEngine.gameState == GameState.playing) {
        gameEngine.gameState = GameState.paused;
      } else if (gameEngine.gameState == GameState.paused) {
        gameEngine.gameState = GameState.playing;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // UI Panel
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(
                    'SPACE INVADERS',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatBox('SCORE', gameEngine.score.toString(),
                          Colors.yellow),
                      _buildStatBox('WAVE', gameEngine.wave.toString(), Colors.cyan),
                      _buildStatBox(
                          'LIVES', gameEngine.lives.toString(), Colors.red),
                      _buildStatBox('HI-SCORE',
                          gameEngine.hiScore.toString(), Colors.green),
                    ],
                  ),
                ],
              ),
            ),
            // Game Canvas
            Expanded(
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: CustomPaint(
                    painter: GamePainter(gameEngine),
                    size: Size(CANVAS_WIDTH, CANVAS_HEIGHT),
                  ),
                ),
              ),
            ),
            // Control Panel
            Container(
              color: Colors.grey[900],
              padding: const EdgeInsets.all(16),
              child: gameEngine.gameState == GameState.start
                  ? ElevatedButton(
                      onPressed: _startGame,
                      child: const Text('TAP TO START'),
                    )
                  : gameEngine.gameState == GameState.gameOver
                      ? ElevatedButton(
                          onPressed: _restartGame,
                          child: const Text('TAP TO RESTART'),
                        )
                      : Column(
                          children: [
                            const Text(
                              'Move: Swipe Left/Right | Shoot: Tap Bottom | Pause: P',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                GestureDetector(
                                  onTapDown: (_) => setState(() => moveLeft = true),
                                  onTapUp: (_) => setState(() => moveLeft = false),
                                  onTapCancel: () => setState(() => moveLeft = false),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    child: const Text(
                                      '◄ LEFT',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => setState(() => shoot = true),
                                  child: const Text('SHOOT'),
                                ),
                                GestureDetector(
                                  onTapDown: (_) => setState(() => moveRight = true),
                                  onTapUp: (_) => setState(() => moveRight = false),
                                  onTapCancel: () => setState(() => moveRight = false),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    child: const Text(
                                      'RIGHT ►',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _togglePause,
                              child: Text(
                                gameEngine.gameState == GameState.paused
                                    ? 'RESUME'
                                    : 'PAUSE',
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class GamePainter extends CustomPainter {
  final GameEngine gameEngine;

  GamePainter(this.gameEngine);

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    final bgPaint = Paint()..color = const Color(0xFF000011);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Stars
    final starPaint = Paint()..color = Colors.white;
    for (int i = 0; i < 50; i++) {
      final x = (i * 127 + gameEngine.frameCount * 0.1) % CANVAS_WIDTH;
      final y = (i * 73) % CANVAS_HEIGHT;
      canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), starPaint);
    }

    if (gameEngine.gameState == GameState.start) {
      _drawStartScreen(canvas, size);
      return;
    }

    if (gameEngine.gameState == GameState.gameOver) {
      _drawGameOverScreen(canvas, size);
      return;
    }

    // Draw shields
    for (final shield in gameEngine.shields) {
      shield.draw(canvas);
    }

    // Draw player
    if (gameEngine.gameState != GameState.gameOver) {
      gameEngine.player.draw(canvas);
    }

    // Draw enemies
    for (final enemy in gameEngine.enemies) {
      enemy.draw(canvas);
    }

    // Draw UFO
    if (gameEngine.ufo != null) {
      gameEngine.ufo!.draw(canvas);
    }

    // Draw bullets
    for (final bullet in gameEngine.bullets) {
      bullet.draw(canvas);
    }

    for (final bullet in gameEngine.enemyBullets) {
      bullet.draw(canvas);
    }

    // Draw particles
    for (final particle in gameEngine.particles) {
      particle.draw(canvas);
    }

    // Draw ground line
    final linePaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(0, CANVAS_HEIGHT - 20),
      Offset(CANVAS_WIDTH, CANVAS_HEIGHT - 20),
      linePaint,
    );

    // Draw game state messages
    if (gameEngine.gameState == GameState.paused) {
      _drawMessage(canvas, 'PAUSED', Colors.yellow, size);
    } else if (gameEngine.gameState == GameState.waveComplete) {
      _drawMessage(canvas, 'WAVE ${gameEngine.wave - 1} COMPLETE!', Colors.green, size);
    }
  }

  void _drawStartScreen(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'PRESS SPACE TO START',
        style: TextStyle(
          color: Colors.green,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        size.height / 2 - 20,
      ),
    );
  }

  void _drawGameOverScreen(Canvas canvas, Size size) {
    _drawMessage(canvas, 'GAME OVER', Colors.red, size);
  }

  void _drawMessage(Canvas canvas, String message, Color color, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: message,
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(GamePainter oldDelegate) => true;
}
