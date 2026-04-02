import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models/tamagotchi.dart';
import '../../logic/tamagotchi_notifier.dart';
import '../../logic/settings_notifier.dart';
import '../common/pixel_painter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedCommandIndex = 0;
  Timer? _displayTimer;
  bool _isFoodMenuOpen = false;
  int _selectedFoodMenuIndex = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<String, Map<String, String>> _translations = {
    'en': {
      'FOOD': 'FOOD',
      'LIGHT': 'LIGHT',
      'PLAY': 'PLAY',
      'MED': 'MED',
      'CLEANUP': 'CLEANUP',
      'SCOLD': 'SCOLD',
      'STATUS': 'STATUS',
      'BACK': 'BACK',
      'RICE': 'RICE',
      'SNACK': 'SNACK',
      'AGE': 'AGE',
      'WEIGHT': 'WEIGHT',
      'DISCIPLINE': 'DISCIPL.',
      'HUNGER': 'HUNGER',
      'HAPPY': 'HAPPY',
      'ENERGY': 'ENERGY',
      'SETTINGS': 'SETTINGS',
      'LCD_FILTER': 'LCD Filter',
      'LANGUAGE': 'Language',
      'SOUND': 'Sound',
      'VOLUME': 'Volume',
      'CLOSE': 'Close',
      'START_GAME': 'Start New Game',
    },
    'jp': {
      'FOOD': 'ごはん',
      'LIGHT': 'でんき',
      'PLAY': 'あそぶ',
      'MED': 'ちゅうしゃ',
      'CLEANUP': 'おそうじ',
      'SCOLD': 'しつけ',
      'STATUS': 'ステータス',
      'BACK': 'もどる',
      'RICE': 'ごはん',
      'SNACK': 'おやつ',
      'AGE': 'とし',
      'WEIGHT': 'おもさ',
      'DISCIPLINE': 'しつけ',
      'HUNGER': 'おなか',
      'HAPPY': 'ごきげん',
      'ENERGY': 'パワー',
      'SETTINGS': 'せってい',
      'LCD_FILTER': 'LCDフィルター',
      'LANGUAGE': 'ことば',
      'SOUND': 'おと',
      'VOLUME': 'おんりょう',
      'CLOSE': 'とじる',
      'START_GAME': 'はじめる',
    }
  };

  static const List<String> _commandKeys = [
    'FOOD', 'LIGHT', 'PLAY', 'MED', 'CLEANUP', 'SCOLD', 'STATUS'
  ];

  static const List<IconData> _commandIcons = [
    Icons.restaurant,
    Icons.lightbulb_outline,
    Icons.sports_esports_outlined,
    Icons.medication_outlined,
    Icons.cleaning_services_outlined,
    Icons.campaign_outlined,
    Icons.bar_chart_rounded,
  ];

  static const List<String> _foodOptionKeys = [
    'BACK', 'RICE', 'SNACK'
  ];

  static const List<IconData> _foodOptionIcons = [
    Icons.arrow_back,
    Icons.rice_bowl,
    Icons.cookie,
  ];

  @override
  void initState() {
    super.initState();
    _displayTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _displayTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playActionSound(String fileName) async {
    final settings = ref.read(settingsProvider);
    if (!settings.soundEnabled) return;
    try {
      await _audioPlayer.setVolume(settings.volume);
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/$fileName'));
    } catch (e) {
      // Silently fail
    }
  }

  String _t(String key) {
    final lang = ref.watch(settingsProvider).language;
    return _translations[lang]?[key] ?? key;
  }

  void _onLeftButton() {
    _playActionSound('nav.wav');
    setState(() {
      if (_isFoodMenuOpen) {
        _selectedFoodMenuIndex = (_selectedFoodMenuIndex - 1 + _foodOptionKeys.length) % _foodOptionKeys.length;
      } else {
        _selectedCommandIndex = (_selectedCommandIndex - 1 + _commandKeys.length) % _commandKeys.length;
      }
    });
  }

  void _onRightButton() {
    _playActionSound('nav.wav');
    setState(() {
      if (_isFoodMenuOpen) {
        _selectedFoodMenuIndex = (_selectedFoodMenuIndex + 1) % _foodOptionKeys.length;
      } else {
        _selectedCommandIndex = (_selectedCommandIndex + 1) % _commandKeys.length;
      }
    });
  }

  void _onSelectButton() {
    final notifier = ref.read(tamagotchiProvider.notifier);
    final tamagotchi = ref.read(tamagotchiProvider);
    
    if (_isFoodMenuOpen) {
      switch (_selectedFoodMenuIndex) {
        case 0: // BACK
          _playActionSound('food_select.wav');
          setState(() {
             _isFoodMenuOpen = false;
          });
          break;
        case 1: // RICE
          _playActionSound('feeding.wav');
          notifier.feedRice();
          break;
        case 2: // SNACK
          _playActionSound('feeding.wav');
          notifier.feedSnack();
          break;
      }
      return;
    }

    switch (_selectedCommandIndex) {
      case 0: // FOOD
        _playActionSound('food_select.wav');
        setState(() {
          _isFoodMenuOpen = true;
          _selectedFoodMenuIndex = 0;
        });
        break;
      case 1: // LIGHT
        if (tamagotchi != null) {
          _playActionSound(tamagotchi.isLightOff ? 'lights_on.wav' : 'lights_off.wav');
        }
        notifier.toggleLight();
        break;
      case 2: // PLAY
        _playActionSound('playing.mp3');
        notifier.play();
        break;
      case 3: // MED
        _playActionSound('nav.wav');
        notifier.heal();
        break;
      case 4: // TOILET
        _playActionSound('cleanup.wav');
        notifier.clean();
        break;
      case 5: // SCOLD
        _playActionSound('nav.wav');
        notifier.scold();
        break;
      case 6: // STATUS
        _playActionSound('nav.wav');
        _showStatus();
        break;
    }
  }

  void _showStatus() {
    final tamagotchi = ref.read(tamagotchiProvider);
    if (tamagotchi == null) return;

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('STATUS')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Character: ${tamagotchi.type.name}'),
              Text('Stage: ${tamagotchi.stage.name}'),
              Text('${_t('DISCIPLINE')}: ${tamagotchi.discipline}%'),
              Text('Sickness: ${tamagotchi.isSick ? "SICK" : "HEALTHY"}'),
              Text('Poop: ${tamagotchi.poopCount}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('CLOSE')),
            ),
          ],
        );
      },
    );
  }

  void _showSettings() {
    final tamagotchi = ref.read(tamagotchiProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final currentSettings = ref.watch(settingsProvider);
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _t('SETTINGS'),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(_t('LCD_FILTER'), style: const TextStyle(color: Colors.white)),
                    value: currentSettings.useLcdFilter,
                    activeColor: Colors.orange,
                    onChanged: (val) => settingsNotifier.setLcdFilter(val),
                  ),
                  ListTile(
                    title: Text(_t('LANGUAGE'), style: const TextStyle(color: Colors.white)),
                    trailing: DropdownButton<String>(
                      dropdownColor: const Color(0xFF333333),
                      value: currentSettings.language,
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English', style: TextStyle(color: Colors.white))),
                        DropdownMenuItem(value: 'jp', child: Text('日本語', style: TextStyle(color: Colors.white))),
                      ],
                      onChanged: (val) {
                        if (val != null) settingsNotifier.setLanguage(val);
                      },
                    ),
                  ),
                  SwitchListTile(
                    title: Text(_t('SOUND'), style: const TextStyle(color: Colors.white)),
                    value: currentSettings.soundEnabled,
                    activeColor: Colors.orange,
                    onChanged: (val) => settingsNotifier.setSoundEnabled(val),
                  ),
                  if (currentSettings.soundEnabled)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.volume_down, color: Colors.white54),
                          Expanded(
                            child: Slider(
                              value: currentSettings.volume,
                              activeColor: Colors.orange,
                              onChanged: (val) => settingsNotifier.setVolume(val),
                            ),
                          ),
                          const Icon(Icons.volume_up, color: Colors.white54),
                        ],
                      ),
                    ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    title: const Text('Reset Game', style: TextStyle(color: Colors.redAccent)),
                    onTap: () {
                      ref.read(tamagotchiProvider.notifier).resetGame();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final tamagotchi = ref.watch(tamagotchiProvider);
    final settings = ref.watch(settingsProvider);
    
    final lcdBgColor = settings.useLcdFilter ? const Color(0xFFB5C78A) : Colors.white;
    const _lcdTextColor = Color(0xFF28311F);
    final lcdBorderColor = settings.useLcdFilter ? const Color(0xFF6D7757) : Colors.orange;

    if (tamagotchi == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF333333),
        body: Center(
          child: ElevatedButton(
            onPressed: () => ref.read(tamagotchiProvider.notifier).resetGame(),
            child: Text(_t('START_GAME')),
          ),
        ),
      );
    }

    final activeTitle = _isFoodMenuOpen 
        ? _t(_foodOptionKeys[_selectedFoodMenuIndex]) 
        : _t(_commandKeys[_selectedCommandIndex]);

    return Scaffold(
      backgroundColor: const Color(0xFF333333),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white70),
                        onPressed: _showSettings,
                      ),
                      const Text(
                        'TAMAGOTCHI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: TextButton(
                          onPressed: () {
                            final currentSpeed = tamagotchi.gameSpeed;
                            double nextSpeed = 1.0;
                            if (currentSpeed == 1.0) {
                              nextSpeed = 60.0;
                            } else if (currentSpeed == 60.0) {
                              nextSpeed = 3600.0;
                            }
                            ref.read(tamagotchiProvider.notifier).setGameSpeed(nextSpeed);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.1),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            '${tamagotchi.gameSpeed.toInt()}x',
                            style: const TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Stats HUD
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(label: _t('AGE'), value: '${tamagotchi.age}'),
                          _StatItem(label: _t('WEIGHT'), value: '${tamagotchi.weight}g'),
                          _StatItem(label: _t('DISCIPLINE'), value: '${tamagotchi.discipline}%'),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatIcons(label: _t('HUNGER'), value: tamagotchi.hunger.floor(), icon: Icons.lunch_dining),
                          _StatIcons(label: _t('HAPPY'), value: tamagotchi.happiness.floor(), icon: Icons.favorite),
                          _StatIcons(label: _t('ENERGY'), value: tamagotchi.energy.floor(), icon: Icons.bolt),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // LCD Screen
                Container(
                  width: 280,
                  height: 380,
                  decoration: BoxDecoration(
                    color: lcdBgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: lcdBorderColor, width: 12),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          Container(
                            height: 40,
                            alignment: Alignment.center,
                            child: Text(
                              activeTitle,
                              style: const TextStyle(
                                color: _lcdTextColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Center(
                            child: SizedBox(
                              width: 140,
                              height: 140,
                              child: _buildCharacter(tamagotchi, settings.useLcdFilter),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 36),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0, left: 4, right: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(_commandKeys.length, (index) {
                                return Icon(
                                  _commandIcons[index],
                                  size: 20,
                                  color: !_isFoodMenuOpen && _selectedCommandIndex == index
                                      ? Colors.black
                                      : Colors.black26,
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                      if (_isFoodMenuOpen)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 40,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: List.generate(_foodOptionKeys.length, (index) {
                              final isSelected = _selectedFoodMenuIndex == index;
                              return Icon(
                                _foodOptionIcons[index],
                                size: 20,
                                color: isSelected ? Colors.black : Colors.black26,
                              );
                            }),
                          ),
                        ),
                      if (tamagotchi.poopCount > 0)
                        ...List.generate(tamagotchi.poopCount, (index) {
                          const totalWidth = 256.0;
                          final spacing = totalWidth / 4;
                          return Positioned(
                            left: 10.0 + (index * spacing),
                            bottom: 80.0,
                            child: const SizedBox(
                              width: 28,
                              height: 28,
                              child: Icon(
                                Icons.pets,
                                size: 28,
                                color: _lcdTextColor,
                              ),
                            ),
                          );
                        }),
                      if (tamagotchi.isLightOff)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Physical Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HardwareButton(
                      icon: Icons.arrow_left,
                      label: 'LEFT',
                      onPressed: _onLeftButton,
                      iconSize: 55,
                    ),
                    _HardwareButton(
                      icon: Icons.circle,
                      label: 'SELECT',
                      onPressed: _onSelectButton,
                      iconSize: 30,
                    ),
                    _HardwareButton(
                      icon: Icons.arrow_right,
                      label: 'RIGHT',
                      onPressed: _onRightButton,
                      iconSize: 55,
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Text(
                  'TIME: ${_formatDuration(tamagotchi.accumulatedTime)}',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCharacter(Tamagotchi tamagotchi, bool useFilter) {
    if (tamagotchi.stage == GrowthStage.dead) {
      return Image.asset('assets/gravestone.png');
    }

    if (tamagotchi.stage == GrowthStage.egg) {
      return CustomPaint(
        painter: PixelPainter(
          pixels: _getCharacterPixels(tamagotchi),
          color: const Color(0xFF28311F),
        ),
      );
    }

    String folder = '';
    if (tamagotchi.type == CharacterType.kid) {
      folder = 'kid';
    } else if (tamagotchi.type == CharacterType.rabbit) {
      folder = 'rabbit';
    } else {
      return const Icon(Icons.help_outline, size: 100);
    }

    String fileName = 'normal.png';
    switch (tamagotchi.mood) {
      case Mood.angry:
        fileName = 'angry.png';
        break;
      case Mood.crying:
        fileName = 'crying.png';
        break;
      case Mood.shocked:
        fileName = 'shocked.png';
        break;
      case Mood.sleeping:
        fileName = 'sleeping.png';
        break;
      default:
        fileName = tamagotchi.type == CharacterType.rabbit ? 'happy.png' : 'normal.png';
        break;
    }

    final image = Image.asset(
      'assets/$folder/$fileName',
      fit: BoxFit.contain,
    );

    if (useFilter) {
      return ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFFB5C78A),
          BlendMode.multiply,
        ),
        child: image,
      );
    } else {
      return image;
    }
  }

  List<String> _getCharacterPixels(Tamagotchi tamagotchi) {
    switch (tamagotchi.stage) {
      case GrowthStage.egg:
        return [
          "      1111      ",
          "    11    11    ",
          "   1        1   ",
          "  1          1  ",
          "  1          1  ",
          " 1            1 ",
          " 1            1 ",
          " 1            1 ",
          " 1            1 ",
          "  1          1  ",
          "  1          1  ",
          "   1        1   ",
          "    11    11    ",
          "      1111      ",
          "                ",
          "                ",
        ];
      case GrowthStage.baby:
        return [
          "                ",
          "      1111      ",
          "    11    11    ",
          "   1  1  1  1   ",
          "   1        1   ",
          "   1  1111  1   ",
          "    1      1    ",
          "     111111     ",
          "    1      1    ",
          "   1        1   ",
          "   1        1   ",
          "    1      1    ",
          "     111111     ",
          "                ",
          "                ",
          "                ",
        ];
      default:
        return List.generate(16, (index) => "1111111111111111");
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HardwareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double iconSize;
  final double containerSize;

  const _HardwareButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconSize = 30,
    this.containerSize = 70,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: containerSize,
            height: containerSize,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white10, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  offset: Offset(0, 4),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                color: Colors.white,
                size: iconSize,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _StatIcons extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;

  const _StatIcons({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: List.generate(4, (index) {
            return Icon(
              index < value ? icon : Icons.radio_button_unchecked,
              size: 14,
              color: index < value ? Colors.redAccent : Colors.white24,
            );
          }),
        ),
      ],
    );
  }
}
