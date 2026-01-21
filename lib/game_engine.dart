import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
// Sound Manager
class SoundManager {
  static AudioPlayer? _player;
  static AudioPlayer? _ufoPlayer;
  static bool _initialized = false;

  static Future<void> _init() async {
    if (!_initialized) {
      _initialized = true;
      _player = AudioPlayer();
      _ufoPlayer = AudioPlayer();
      await _player!.setPlayerMode(PlayerMode.lowLatency);
      await _ufoPlayer!.setPlayerMode(PlayerMode.lowLatency);
    }
  }

  static Future<void> _ensurePlayer() async {
    if (_player == null || _ufoPlayer == null) {
      _initialized = false;
      await _init();
    }
  }

  static Future<void> play(String name) async {
    try {
      await _ensurePlayer();
      double volume = 1.0;
      if (name == 'ufo') {
        await _ufoPlayer!.setReleaseMode(ReleaseMode.loop);
        await _ufoPlayer!.setVolume(volume);
        await _ufoPlayer!.play(AssetSource('sounds/ufo.mp3'));
      } else {
        // Create a new player for each sound effect to avoid conflicts
        final effectPlayer = AudioPlayer();
        await effectPlayer.setPlayerMode(PlayerMode.lowLatency);
        await effectPlayer.setVolume(volume);
        await effectPlayer.play(AssetSource('sounds/$name.mp3'));
        // Release the player after sound finishes
        effectPlayer.onPlayerComplete.listen((_) {
          effectPlayer.dispose();
        });
      }
    } catch (e) {
      print('[SOUND] Error playing $name: $e');
    }
  }

  static Future<void> stopUfo() async {
    try {
      if (_ufoPlayer != null) {
        await _ufoPlayer!.stop();
      }
    } catch (e) {
      print('[SOUND] Error stopping ufo: $e');
    }
  }

  static Future<void> reset() async {
    try {
      if (_player != null) {
        await _player!.stop();
        await _player!.dispose();
        _player = null;
      }
      if (_ufoPlayer != null) {
        await _ufoPlayer!.stop();
        await _ufoPlayer!.dispose();
        _ufoPlayer = null;
      }
      _initialized = false;
      // Reinitialize for fresh state
      await _init();
    } catch (e) {
      print('[SOUND] Error resetting sound manager: $e');
    }
  }
}

// Game Constants
const double CANVAS_WIDTH = 640;
const double CANVAS_HEIGHT = 480;
const double PLAYER_WIDTH = 40;
const double PLAYER_HEIGHT = 24;
const double BULLET_WIDTH = 4;
const double BULLET_HEIGHT = 12;
const double ENEMY_WIDTH = 32;
const double ENEMY_HEIGHT = 24;
const int ENEMY_ROWS = 5;
const int ENEMY_COLS = 11;
const double SHIELD_WIDTH = 60;
const double SHIELD_HEIGHT = 40;

// Player Class
class Player {
  late double x;
  late double y;
  double width = PLAYER_WIDTH;
  double height = PLAYER_HEIGHT;
  double speed = 5;
  bool canShoot = true;
  int shootCooldown = 0;

  Player() {
    x = CANVAS_WIDTH / 2 - width / 2;
    y = CANVAS_HEIGHT - height - 10;
  }

  void update(bool moveLeft, bool moveRight) {
    if (moveLeft && x > 0) x -= speed;
    if (moveRight && x < CANVAS_WIDTH - width) x += speed;

    if (shootCooldown > 0) shootCooldown--;
    if (shootCooldown == 0) canShoot = true;
  }

  void draw(Canvas canvas) {
    final paint = Paint()..color = Colors.green;

    // Ship body
    canvas.drawRect(Rect.fromLTWH(x + 15, y, 10, height), paint);
    canvas.drawRect(Rect.fromLTWH(x + 5, y + 8, 30, 16), paint);
    canvas.drawRect(Rect.fromLTWH(x, y + 16, 40, 8), paint);
    // Cannon
    canvas.drawRect(Rect.fromLTWH(x + 18, y - 6, 4, 10), paint);
  }
}

// Bullet Class
class Bullet {
  late double x;
  late double y;
  double width = BULLET_WIDTH;
  double height = BULLET_HEIGHT;
  double speed;
  bool isEnemy;

  Bullet(double startX, double startY, this.speed, {this.isEnemy = false}) {
    x = startX;
    y = startY;
  }

  void update() {
    y += speed;
  }

  void draw(Canvas canvas) {
    final paint = Paint()
      ..color = isEnemy ? Colors.red : Colors.yellow;

    canvas.drawRect(Rect.fromLTWH(x, y, width, height), paint);

    if (!isEnemy) {
      final whitePaint = Paint()..color = Colors.white;
      canvas.drawRect(Rect.fromLTWH(x + 1, y, 2, 4), whitePaint);
    }
  }
}

// Enemy Class
class Enemy {
  late double x;
  late double y;
  double width = ENEMY_WIDTH;
  double height = ENEMY_HEIGHT;
  int type; // 0, 1, 2
  int frame = 0;
  late int points;

  Enemy(double startX, double startY, this.type) {
    x = startX;
    y = startY;
    points = [30, 20, 10][type];
  }

  void draw(Canvas canvas) {
   final colors = [Colors.purple, Colors.cyan, Colors.yellow];

    final paint = Paint()..color = colors[type];

    if (type == 0) {
      // Squid
      canvas.drawRect(Rect.fromLTWH(x + 12, y, 8, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 8, y + 4, 16, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 4, y + 8, 24, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 4, y + 12, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 12, y + 12, 8, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 24, y + 12, 4, 4), paint);
      if (frame == 0) {
        canvas.drawRect(Rect.fromLTWH(x, y + 16, 4, 4), paint);
        canvas.drawRect(Rect.fromLTWH(x + 28, y + 16, 4, 4), paint);
      } else {
        canvas.drawRect(Rect.fromLTWH(x + 8, y + 16, 4, 4), paint);
        canvas.drawRect(Rect.fromLTWH(x + 20, y + 16, 4, 4), paint);
      }
    } else if (type == 1) {
      // Crab
      canvas.drawRect(Rect.fromLTWH(x + 4, y, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 24, y, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 8, y + 4, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 20, y + 4, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 4, y + 8, 24, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x, y + 12, 32, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x, y + 16, 4, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 8, y + 16, 16, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 28, y + 16, 4, 4), paint);
    } else {
      // Octopus
      canvas.drawRect(Rect.fromLTWH(x + 8, y, 16, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 4, y + 4, 24, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x, y + 8, 32, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x, y + 12, 8, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 12, y + 12, 8, 4), paint);
      canvas.drawRect(Rect.fromLTWH(x + 24, y + 12, 8, 4), paint);
      if (frame == 0) {
        canvas.drawRect(Rect.fromLTWH(x + 4, y + 16, 8, 4), paint);
        canvas.drawRect(Rect.fromLTWH(x + 20, y + 16, 8, 4), paint);
      } else {
        canvas.drawRect(Rect.fromLTWH(x, y + 16, 8, 4), paint);
        canvas.drawRect(Rect.fromLTWH(x + 24, y + 16, 8, 4), paint);
      }
    }
  }
}

// UFO Class
class UFO {
  late double x;
  late double y;
  double width = 48;
  double height = 20;
  int direction = 1;

  double speed = 2;
  late int points;

  UFO() {
    direction = Random().nextBool() ? 1 : -1;
    x = direction == 1 ? -width : CANVAS_WIDTH;
    y = 40;
    points = [50, 100, 150, 200, 300][Random().nextInt(5)];
  }

  void update() {
    x += speed * direction;
  }

  void draw(Canvas canvas) {
    final paint = Paint()..color = Colors.red;

    canvas.drawRect(Rect.fromLTWH(x + 16, y, 16, 4), paint);
    canvas.drawRect(Rect.fromLTWH(x + 8, y + 4, 32, 4), paint);
    canvas.drawRect(Rect.fromLTWH(x + 4, y + 8, 40, 4), paint);
    canvas.drawRect(Rect.fromLTWH(x, y + 12, 48, 4), paint);
    canvas.drawRect(Rect.fromLTWH(x + 8, y + 16, 8, 4), paint);
    canvas.drawRect(Rect.fromLTWH(x + 32, y + 16, 8, 4), paint);

    // Lights
    final lightPaint = Paint()..color = Colors.yellow;
    canvas.drawRect(Rect.fromLTWH(x + 12, y + 8, 4, 4), lightPaint);
    canvas.drawRect(Rect.fromLTWH(x + 22, y + 8, 4, 4), lightPaint);
    canvas.drawRect(Rect.fromLTWH(x + 32, y + 8, 4, 4), lightPaint);
  }
}

// Particle Class
class Particle {
  late double x;
  late double y;
  late Color color;
  late double vx;
  late double vy;
  int life = 30;

  Particle(double startX, double startY, this.color) {
    x = startX;
    y = startY;
    vx = (Random().nextDouble() - 0.5) * 8;
    vy = (Random().nextDouble() - 0.5) * 8;
  }

  void update() {
    x += vx;
    y += vy;
    life--;
  }

  void draw(Canvas canvas) {
    final paint = Paint()
      ..color = color.withOpacity(life / 30)
      ..isAntiAlias = false;
    canvas.drawRect(Rect.fromLTWH(x, y, 4, 4), paint);
  }
}

// Shield Class
class Shield {
  late double x;
  late double y;
  double width = SHIELD_WIDTH;
  double height = SHIELD_HEIGHT;
  late List<ShieldPixel> pixels;

  Shield(double startX, double startY) {
    x = startX;
    y = startY;
    pixels = [];

    for (double py = 0; py < height; py += 4) {
      for (double px = 0; px < width; px += 4) {
        final centerX = width / 2;
        final distFromCenter = (px - centerX + 2).abs();
        final archHeight = 8;

        if (py < height - archHeight || distFromCenter > 12) {
          if (py > 8 || distFromCenter < width / 2 - 8) {
            pixels.add(ShieldPixel(px, py));
          }
        }
      }
    }
  }

  void draw(Canvas canvas) {
    final paint = Paint()..color = Colors.green;
    for (final p in pixels) {
      if (p.alive) {
        canvas.drawRect(Rect.fromLTWH(x + p.x, y + p.y, 4, 4), paint);
      }
    }
  }

  bool checkCollision(Bullet bullet) {
    for (final p in pixels) {
      if (p.alive) {
        if (bullet.x < x + p.x + 4 &&
            bullet.x + bullet.width > x + p.x &&
            bullet.y < y + p.y + 4 &&
            bullet.y + bullet.height > y + p.y) {
          for (final p2 in pixels) {
            final dx = (x + p.x - (x + p2.x)).abs();
            final dy = (y + p.y - (y + p2.y)).abs();
            if (dx < 8 && dy < 8 && Random().nextDouble() < 0.7) {
              p2.alive = false;
            }
          }
          return true;
        }
      }
    }
    return false;
  }
}

class ShieldPixel {
  double x;
  double y;
  bool alive = true;

  ShieldPixel(this.x, this.y);
}

// Game State
class GameState {
  static const String start = 'start';
  static const String playing = 'playing';
  static const String paused = 'paused';
  static const String gameOver = 'gameOver';
  static const String waveComplete = 'waveComplete';
}

// Game Engine
class GameEngine {
  String gameState = GameState.start;
  int score = 0;
  int hiScore = 0;
  int lives = 3;
  int wave = 1;
  bool isGameOver = false;
  late Player player;
  List<Bullet> bullets = [];
  List<Bullet> enemyBullets = [];
  List<Enemy> enemies = [];
  List<Shield> shields = [];
  UFO? ufo;
  List<Particle> particles = [];
  int enemyDirection = 1;
  int enemyMoveTimer = 0;
  int enemyMoveInterval = 60;
  int enemyShootTimer = 0;
  int ufoTimer = 0;
  int frameCount = 0;

  GameEngine() {
    initGame();
  }

  void initGame() {
    player = Player();
    bullets = [];
    enemyBullets = [];
    particles = [];
    ufo = null;
    enemyDirection = 1;
    enemyMoveTimer = 0;
    enemyMoveInterval = (60 - wave * 5).toInt().clamp(10, 60);
    initEnemies();
    initShields();
  }

  void initEnemies() {
    enemies = [];
    const double startX = 50;
    const double startY = 80;

    for (int row = 0; row < ENEMY_ROWS; row++) {
      for (int col = 0; col < ENEMY_COLS; col++) {
        int type = row == 0 ? 0 : (row < 3 ? 1 : 2);
        enemies.add(Enemy(
          startX + col * (ENEMY_WIDTH + 12),
          startY + row * (ENEMY_HEIGHT + 12),
          type,
        ));
      }
    }
  }

  void initShields() {
    shields = [];
    // Center 4 shields across 640px canvas (matching web: 80, 200, 360, 480)
    const List<double> shieldPositions = [80, 200, 360, 480];
    for (final x in shieldPositions) {
      shields.add(Shield(x, CANVAS_HEIGHT - 120));
    }
  }

  void setPlayerX(double x) {
    player.x = x.clamp(0, CANVAS_WIDTH - player.width);
  }

  void update(bool moveLeft, bool moveRight, bool shoot) {
    if (gameState != GameState.playing || isGameOver) return;

    frameCount++;

    // Update player
    player.update(moveLeft, moveRight);

    if (shoot && player.canShoot) {
      bullets.add(Bullet(player.x + player.width / 2 - 2, player.y - 10, -8));
      player.canShoot = false;
      player.shootCooldown = 15;
      print('[DEBUG] Player fired a bullet');
      SoundManager.play('shoot');
    }

    // Update bullets
    bullets.removeWhere((b) => b.y < -20);
    for (final b in bullets) {
      b.update();
    }

    enemyBullets.removeWhere((b) => b.y > CANVAS_HEIGHT + 20);
    for (final b in enemyBullets) {
      b.update();
    }

    // Update particles
    particles.removeWhere((p) => p.life <= 0);
    for (final p in particles) {
      p.update();
    }

    // Update enemies
    enemyMoveTimer++;
    if (enemyMoveTimer >= enemyMoveInterval) {
      enemyMoveTimer = 0;
      moveEnemies();
      print('[DEBUG] Invaders moved');
      SoundManager.play('invaderMove');
    }

    // Enemy shooting
    enemyShootTimer++;
    if (enemyShootTimer >= (90 - wave * 10).clamp(30, 90)) {
      enemyShootTimer = 0;
      enemyShoot();
    }

    // UFO spawning
    ufoTimer++;
    if (ufo == null && ufoTimer >= 600 && Random().nextDouble() < 0.01) {
      ufo = UFO();
      ufoTimer = 0;
      print('[DEBUG] UFO appeared');
      SoundManager.play('ufo');
    }

    // Update UFO
    if (ufo != null) {
      ufo!.update();
      if (ufo!.x < -ufo!.width - 10 || ufo!.x > CANVAS_WIDTH + 10) {
        print('[DEBUG] UFO vanished');
        ufo = null;
        SoundManager.stopUfo();
      }
    }

    checkCollisions();

    if (enemies.isEmpty) {
      wave++;
      gameState = GameState.waveComplete;
      Future.delayed(const Duration(seconds: 2), () {
        initGame();
        gameState = GameState.playing;
      });
    }
  }

  void moveEnemies() {
    bool moveDown = false;
    double leftMost = CANVAS_WIDTH;
    double rightMost = 0;

    for (final e in enemies) {
      leftMost = min(leftMost, e.x);
      rightMost = max(rightMost, e.x + e.width);
    }

    if ((enemyDirection == 1 && rightMost >= CANVAS_WIDTH - 10) ||
        (enemyDirection == -1 && leftMost <= 10)) {
      moveDown = true;
      enemyDirection *= -1;
    }

    for (final e in enemies) {
      if (moveDown) {
        e.y += 16;
      } else {
        e.x += enemyDirection * 8;
      }
      e.frame = 1 - e.frame;
    }

    // Only check for game over if any enemy reaches player after moving down
    if (moveDown) {
      for (final e in enemies) {
        if (e.y + e.height >= player.y) {
          gameOver();
          break;
        }
      }
    }

    enemyMoveInterval = max(
      5,
      ((60 - wave * 5) * (enemies.length / (ENEMY_ROWS * ENEMY_COLS))).floor(),
    );
    // Play invader move sound every move
    SoundManager.play('invaderMove');
  }

  void enemyShoot() {
    if (enemies.isEmpty) return;

    final Map<int, Enemy> columns = {};
    for (final e in enemies) {
      final col = (e.x / 44).floor();
      if (columns[col] == null || e.y > columns[col]!.y) {
        columns[col] = e;
      }
    }

    final bottomEnemies = columns.values.toList();
    if (bottomEnemies.isNotEmpty) {
      final shooter = bottomEnemies[Random().nextInt(bottomEnemies.length)];

      if (enemyBullets.length < 5 + wave) {
        enemyBullets.add(Bullet(
          shooter.x + shooter.width / 2 - 2,
          shooter.y + shooter.height,
          4 + wave * 0.5,
          isEnemy: true,
        ));
      }
    }
  }

  void checkCollisions() {
    // Player bullets vs enemies
    for (int i = bullets.length - 1; i >= 0; i--) {
      final bullet = bullets[i];

      for (int j = enemies.length - 1; j >= 0; j--) {
        final enemy = enemies[j];

        if (bullet.x < enemy.x + enemy.width &&
            bullet.x + bullet.width > enemy.x &&
            bullet.y < enemy.y + enemy.height &&
            bullet.y + bullet.height > enemy.y) {
            score += enemy.points;
            print('[DEBUG] Enemy killed, score: $score');
            createExplosion(enemy.x + enemy.width / 2, enemy.y + enemy.height / 2,
              [Colors.purple, Colors.cyan, Colors.yellow][enemy.type]);
            SoundManager.play('invaderKill');
            enemies.removeAt(j);
            bullets.removeAt(i);
            break;
        }
      }
    }

    // Player bullets vs UFO
    if (ufo != null) {
      for (int i = bullets.length - 1; i >= 0; i--) {
        final bullet = bullets[i];

        if (bullet.x < ufo!.x + ufo!.width &&
            bullet.x + bullet.width > ufo!.x &&
            bullet.y < ufo!.y + ufo!.height &&
            bullet.y + bullet.height > ufo!.y) {
            score += ufo!.points;
            print('[DEBUG] UFO hit, score: $score');
            createExplosion(ufo!.x + ufo!.width / 2, ufo!.y + ufo!.height / 2,
              Colors.red);
            SoundManager.play('powerup');
            SoundManager.stopUfo();
            ufo = null;
            bullets.removeAt(i);
            break;
        }
      }
    }

    // Player bullets vs shields
    for (int i = bullets.length - 1; i >= 0; i--) {
      for (final shield in shields) {
        if (shield.checkCollision(bullets[i])) {
          bullets.removeAt(i);
          break;
        }
      }
    }

    // Enemy bullets vs player
    for (int i = enemyBullets.length - 1; i >= 0; i--) {
      final bullet = enemyBullets[i];

      if (bullet.x < player.x + player.width &&
          bullet.x + bullet.width > player.x &&
          bullet.y < player.y + player.height &&
          bullet.y + bullet.height > player.y) {
        lives--;
        print('[DEBUG] Player hit, lives: $lives');
        createExplosion(player.x + player.width / 2, player.y + player.height / 2,
            Colors.green);
        SoundManager.play('explosion');
        enemyBullets.removeAt(i);

        if (lives <= 0) {
          print('[DEBUG] Game over');
          gameOver();
        } else {
          player.x = CANVAS_WIDTH / 2 - player.width / 2;
        }
        break;
      }
    }

    // Enemy bullets vs shields
    for (int i = enemyBullets.length - 1; i >= 0; i--) {
      for (final shield in shields) {
        if (shield.checkCollision(enemyBullets[i])) {
          enemyBullets.removeAt(i);
          break;
        }
      }
    }
  }

  void createExplosion(double x, double y, Color color) {
    for (int i = 0; i < 12; i++) {
      particles.add(Particle(x, y, color));
    }
  }

  void gameOver() {
    gameState = GameState.gameOver;
    isGameOver = true;
    print('[DEBUG] Game over, final score: $score');
    SoundManager.play('explosion');
    SoundManager.stopUfo();
    // Save hiScore
    if (score > hiScore) {
      hiScore = score;
      // Save to persistent storage if needed
    }
  }

  void reset() {
    score = 0;
    lives = 3;
    wave = 1;
    isGameOver = false;
    gameState = GameState.playing;
    // Reset sound manager to ensure sounds work after restart
    SoundManager.reset();
    initGame();
    print('[DEBUG] Game reset');
  }
}
