# Space Invaders - Mobile Edition

A Flutter-based Space Invaders game that runs on both Android and iOS devices.

## Features

- Classic Space Invaders gameplay
- Progressive difficulty (waves)
- Multiple enemy types with different point values
- UFO bonus targets
- Destructible shields
- Particle effects and animations
- High score tracking
- Touch controls optimized for mobile

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio / Xcode for building
- A physical device or emulator

### Installation

1. **Clone or extract the project**
   ```bash
   cd space_invaders_flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   - **On Android:**
     ```bash
     flutter run -d android
     ```
   
   - **On iOS:**
     ```bash
     flutter run -d ios
     ```

   - **On connected device:**
     ```bash
     flutter run
     ```

## How to Play

### Mobile Controls
- **Move Left/Right**: Tap the LEFT/RIGHT buttons or swipe left/right on screen
- **Shoot**: Tap the SHOOT button
- **Pause/Resume**: Tap the PAUSE button

### Game Mechanics
- Destroy all enemies to advance to the next wave
- Avoid enemy bullets (red)
- Use shields for protection (they degrade when hit)
- Shoot the UFO for bonus points
- Game ends when you run out of lives
- High score is saved automatically

### Scoring
- Squid (top row): 30 points
- Crab (middle rows): 20 points
- Octopus (bottom rows): 10 points
- UFO: 50, 100, 150, 200, or 300 points (random)

## Project Structure

```
lib/
├── main.dart           # App entry point
├── game_screen.dart    # UI and rendering
└── game_engine.dart    # Game logic and entities
```

## Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS App
```bash
flutter build ios --release
```

## Game Settings

You can customize the game by modifying constants in `lib/game_engine.dart`:
- `CANVAS_WIDTH` / `CANVAS_HEIGHT`: Game area size
- `PLAYER_WIDTH` / `PLAYER_HEIGHT`: Player ship size
- `ENEMY_WIDTH` / `ENEMY_HEIGHT`: Enemy size
- `ENEMY_ROWS` / `ENEMY_COLS`: Initial enemy formation

## Performance

The game runs at ~60 FPS on most modern mobile devices. If you experience lag:
1. Reduce the number of particles
2. Simplify the drawing logic
3. Enable hardware acceleration

## License

This is a Flutter port of a classic Space Invaders game. Feel free to modify and distribute as needed.

## Future Enhancements

- [ ] Sound effects (using audioplayers package)
- [ ] Multiple difficulty levels
- [ ] Leaderboard system
- [ ] Power-up items
- [ ] Controller support
- [ ] Landscape mode support
- [ ] Multiplayer mode

## Troubleshooting

### App won't run
- Ensure Flutter is properly installed: `flutter doctor`
- Update dependencies: `flutter pub upgrade`

### Slow performance
- Check if other apps are running
- Rebuild the release version instead of debug
- Check device storage space

### Controls not responding
- Ensure touch input is enabled on device
- Check Flutter version compatibility

## Support

For issues or improvements, please refer to the Flutter documentation at https://flutter.dev
