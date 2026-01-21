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
        SoundManager.stopUfo(); // Stop UFO sound when paused
      } else if (gameEngine.gameState == GameState.paused) {
        gameEngine.gameState = GameState.playing;
      }
    });
  }

  void _updatePlayerPosition(double touchX, double scaledWidth, double canvasWidth) {
    // Convert touch position to canvas coordinates
    final canvasX = (touchX / scaledWidth) * canvasWidth;
    // Center the player on the touch position
    final playerX = canvasX - (PLAYER_WIDTH / 2);
    gameEngine.setPlayerX(playerX);
  }

  @override
  Widget build(BuildContext context) {
    const double canvasWidth = 640;
    const double canvasHeight = 480;
    
    return Scaffold(
      backgroundColor: const Color(0xFF000011),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate available height for canvas (minus header and footer)
            const headerHeight = 70.0;
            const footerHeight = 50.0;
            final availableWidth = constraints.maxWidth - 16; // 8px padding each side
            final availableHeight = constraints.maxHeight - headerHeight - footerHeight;
            
            // Calculate scale to fit canvas while maintaining aspect ratio
            final scaleX = availableWidth / canvasWidth;
            final scaleY = availableHeight / canvasHeight;
            final scale = scaleX < scaleY ? scaleX : scaleY;
            
            final scaledWidth = canvasWidth * scale;
            final scaledHeight = canvasHeight * scale;
            
            return Column(
              children: [
                // Header - Title and Stats
                SizedBox(
                  height: headerHeight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Title with glow effect
                      Text(
                        'SPACE INVADERS',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          shadows: [
                            Shadow(color: Colors.green, blurRadius: 10),
                            Shadow(color: Colors.green, blurRadius: 20),
                            Shadow(color: Colors.green, blurRadius: 30),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Stats row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStatText('SCORE:', gameEngine.score.toString(), Colors.yellow),
                          const SizedBox(width: 24),
                          _buildStatText('WAVE:', gameEngine.wave.toString(), Colors.cyan),
                          const SizedBox(width: 24),
                          _buildStatText('LIVES:', gameEngine.lives.toString(), Colors.red),
                          const SizedBox(width: 24),
                          _buildStatText('HI-SCORE:', gameEngine.hiScore.toString(), Colors.green),
                        ],
                      ),
                    ],
                  ),
                ),
                // Game Canvas
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTapDown: (details) {
                        if (gameEngine.gameState == GameState.start) {
                          _startGame();
                        } else if (gameEngine.gameState == GameState.gameOver) {
                          _restartGame();
                        } else if (gameEngine.gameState == GameState.playing) {
                          // Tap anywhere to shoot
                          setState(() => shoot = true);
                        }
                      },
                      onPanStart: (details) {
                        if (gameEngine.gameState == GameState.playing) {
                          _updatePlayerPosition(details.localPosition.dx, scaledWidth, canvasWidth);
                        }
                      },
                      onPanUpdate: (details) {
                        if (gameEngine.gameState == GameState.playing) {
                          _updatePlayerPosition(details.localPosition.dx, scaledWidth, canvasWidth);
                        }
                      },
                      child: Container(
                        width: scaledWidth,
                        height: scaledHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green, width: 4 * scale),
                          borderRadius: BorderRadius.circular(8 * scale),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6 * scale),
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: SizedBox(
                              width: canvasWidth,
                              height: canvasHeight,
                              child: CustomPaint(
                                painter: GamePainter(gameEngine, canvasWidth, canvasHeight),
                                size: const Size(canvasWidth, canvasHeight),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Footer - Controls info
                SizedBox(
                  height: footerHeight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'SWIPE to move | TAP to shoot',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          if (gameEngine.gameState == GameState.playing || gameEngine.gameState == GameState.paused)
                            GestureDetector(
                              onTap: _togglePause,
                              child: Text(
                                gameEngine.gameState == GameState.paused ? '[RESUME]' : '[PAUSE]',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        gameEngine.gameState == GameState.start 
                            ? 'Tap to start'
                            : gameEngine.gameState == GameState.gameOver 
                                ? 'Tap to restart'
                                : '',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatText(String label, String value, Color valueColor) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: valueColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class GamePainter extends CustomPainter {
  final GameEngine gameEngine;
  final double canvasWidth;
  final double canvasHeight;

  GamePainter(this.gameEngine, this.canvasWidth, this.canvasHeight);

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    final bgPaint = Paint()..color = const Color(0xFF000011);
    canvas.drawRect(Rect.fromLTWH(0, 0, canvasWidth, canvasHeight), bgPaint);

    // Stars
    final starPaint = Paint()..color = Colors.white;
    for (int i = 0; i < 50; i++) {
      final x = (i * 127 + gameEngine.frameCount * 0.1) % canvasWidth;
      final y = (i * 73) % canvasHeight;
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
      Offset(0, canvasHeight - 20),
      Offset(canvasWidth, canvasHeight - 20),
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
