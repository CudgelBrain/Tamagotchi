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
      'STATUS': 'STATUS',
      'BACK': 'BACK',
      'RICE': 'RICE',
      'SNACK': 'SNACK',
      'AGE': 'AGE',
      'WEIGHT': 'WEIGHT',
      'HEALTH': 'HEALTH',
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
      'POINTS': 'PT',
    },
    'jp': {
      'FOOD': '食事',
      'LIGHT': '照明',
      'PLAY': '遊ぶ',
      'MED': '治療',
      'CLEANUP': '掃除',
      'STATUS': '状態',
      'BACK': '戻る',
      'RICE': '御飯',
      'SNACK': '菓子',
      'AGE': '年齢',
      'WEIGHT': '体重',
      'HEALTH': '健康',
      'HUNGER': '空腹',
      'HAPPY': '幸福',
      'ENERGY': '気力',
      'SETTINGS': '設定',
      'LCD_FILTER': '液晶風フィルタ',
      'LANGUAGE': '言語',
      'SOUND': '音響',
      'VOLUME': '音量',
      'CLOSE': '閉じる',
      'START_GAME': '新しく始める',
      'POINTS': 'PT',
    },
  };

  static const List<String> _commandKeys = [
    'FOOD',
    'LIGHT',
    'PLAY',
    'MED',
    'CLEANUP',
    'STATUS',
  ];

  static const List<IconData> _commandIcons = [
    Icons.restaurant,
    Icons.lightbulb_outline,
    Icons.sports_esports_outlined,
    Icons.medication_outlined,
    Icons.cleaning_services_outlined,
    Icons.bar_chart_rounded,
  ];

  static const List<String> _foodOptionKeys = ['BACK', 'RICE', 'SNACK'];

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
        _selectedFoodMenuIndex =
            (_selectedFoodMenuIndex - 1 + _foodOptionKeys.length) %
            _foodOptionKeys.length;
      } else {
        _selectedCommandIndex =
            (_selectedCommandIndex - 1 + _commandKeys.length) %
            _commandKeys.length;
      }
    });
  }

  void _onRightButton() {
    _playActionSound('nav.wav');
    setState(() {
      if (_isFoodMenuOpen) {
        _selectedFoodMenuIndex =
            (_selectedFoodMenuIndex + 1) % _foodOptionKeys.length;
      } else {
        _selectedCommandIndex =
            (_selectedCommandIndex + 1) % _commandKeys.length;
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
          _playActionSound(
            tamagotchi.isLightOff ? 'lights_on.wav' : 'lights_off.wav',
          );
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
      case 5: // STATUS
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
              Text('${_t('HEALTH')}: ${tamagotchi.health.toInt()}%'),
              Text('Condition: ${tamagotchi.isSick ? "SICK" : "HEALTHY"}'),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(
                      _t('LCD_FILTER'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    value: currentSettings.useLcdFilter,
                    activeThumbColor: Colors.orange,
                    onChanged: (val) => settingsNotifier.setLcdFilter(val),
                  ),
                  ListTile(
                    title: Text(
                      _t('LANGUAGE'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: DropdownButton<String>(
                      dropdownColor: const Color(0xFF333333),
                      value: currentSettings.language,
                      items: const [
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(
                            'English',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'jp',
                          child: Text(
                            '日本語',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) settingsNotifier.setLanguage(val);
                      },
                    ),
                  ),
                  SwitchListTile(
                    title: Text(
                      _t('SOUND'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    value: currentSettings.soundEnabled,
                    activeThumbColor: Colors.orange,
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
                              onChanged: (val) =>
                                  settingsNotifier.setVolume(val),
                            ),
                          ),
                          const Icon(Icons.volume_up, color: Colors.white54),
                        ],
                      ),
                    ),
                  const Divider(color: Colors.white10),
                  ListTile(
                    title: const Text(
                      'Reset Game',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    onTap: () {
                      ref.read(tamagotchiProvider.notifier).resetGame();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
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

  int? _selectedActionPointCost() {
    if (_isFoodMenuOpen) {
      switch (_foodOptionKeys[_selectedFoodMenuIndex]) {
        case 'RICE':
          return TamagotchiNotifier.costFeedRice;
        case 'SNACK':
          return TamagotchiNotifier.costFeedSnack;
        default:
          return null;
      }
    }

    switch (_commandKeys[_selectedCommandIndex]) {
      case 'PLAY':
        return TamagotchiNotifier.costPlay;
      case 'MED':
        return TamagotchiNotifier.costHeal;
      case 'CLEANUP':
        return TamagotchiNotifier.costClean;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tamagotchi = ref.watch(tamagotchiProvider);
    final settings = ref.watch(settingsProvider);

    final lcdBgColor = settings.useLcdFilter
        ? const Color(0xFFB5C78A)
        : Colors.white;
    const lcdTextColor = Color(0xFF28311F);
    final lcdBorderColor = settings.useLcdFilter
        ? const Color(0xFF6D7757)
        : Colors.orange;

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
    final selectedActionCost = _selectedActionPointCost();

    Widget lcdContent = Stack(
      children: [
        Column(
          children: [
            Container(
              height: 56,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 14,
                    child: selectedActionCost == null
                        ? const SizedBox.shrink()
                        : _PixelText(
                            text: '${selectedActionCost}PT',
                            color: lcdTextColor.withAlpha(204),
                            pixelSize: 2,
                            spacing: 2,
                          ),
                  ),
                  Text(
                    activeTitle,
                    style: const TextStyle(
                      color: lcdTextColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Center(
              child: SizedBox(
                width: 140,
                height: 140,
                child: _buildCharacter(tamagotchi),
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
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                  child: Text('💩', style: TextStyle(fontSize: 24)),
                ),
              ),
            );
          }),
        if (tamagotchi.isLightOff)
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(204),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
      ],
    );

    if (settings.useLcdFilter) {
      lcdContent = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFFB5C78A),
          BlendMode.multiply,
        ),
        child: lcdContent,
      );
    }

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
                        'WELPCHI',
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
                            ref
                                .read(tamagotchiProvider.notifier)
                                .setGameSpeed(nextSpeed);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withAlpha(26),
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
                    color: Colors.white.withAlpha(13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(
                            label: _t('AGE'),
                            value: '${tamagotchi.age}',
                          ),
                          _StatItem(
                            label: _t('WEIGHT'),
                            value: '${tamagotchi.weight}g',
                          ),
                          _StatItem(
                            label: _t('HEALTH'),
                            value: '${tamagotchi.health.toInt()}%',
                          ),
                          _StatItem(
                            label: _t('POINTS'),
                            value: '${tamagotchi.points}',
                            valueColor: Colors.amber,
                            valueKey: const Key('points_value'),
                          ),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatIcons(
                            label: _t('HUNGER'),
                            value: tamagotchi.hunger.floor(),
                            icon: Icons.lunch_dining,
                          ),
                          _StatIcons(
                            label: _t('HAPPY'),
                            value: tamagotchi.happiness.floor(),
                            icon: Icons.favorite,
                          ),
                          _StatIcons(
                            label: _t('ENERGY'),
                            value: tamagotchi.energy.floor(),
                            icon: Icons.bolt,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // LCD Screen
                Container(
                  key: const Key('lcd_screen'),
                  width: 280,
                  height: 380,
                  decoration: BoxDecoration(
                    color: lcdBgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: lcdBorderColor, width: 12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: lcdContent,
                  ),
                ),
                const SizedBox(height: 30),
                // Physical Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HardwareButton(
                      buttonKey: const Key('button_left'),
                      icon: Icons.arrow_left,
                      label: 'LEFT',
                      onPressed: _onLeftButton,
                      iconSize: 55,
                    ),
                    _HardwareButton(
                      buttonKey: const Key('button_select'),
                      icon: Icons.circle,
                      label: 'SELECT',
                      onPressed: _onSelectButton,
                      iconSize: 30,
                    ),
                    _HardwareButton(
                      buttonKey: const Key('button_right'),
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

  Widget _buildCharacter(Tamagotchi tamagotchi) {
    if (tamagotchi.stage == GrowthStage.dead) {
      return Image.asset('assets/gravestone.png');
    }

    if (tamagotchi.stage == GrowthStage.egg) {
      return Image.asset('assets/egg.png', fit: BoxFit.contain);
    }

    String folder = '';
    if (tamagotchi.type == CharacterType.kid) {
      folder = 'kid';
    } else if (tamagotchi.type == CharacterType.rabbit) {
      folder = 'rabbit';
    } else if (tamagotchi.type == CharacterType.gecko) {
      folder = 'gecko';
    } else if (tamagotchi.type == CharacterType.sloth) {
      folder = 'sloth';
    } else {
      return const Icon(Icons.help_outline, size: 100);
    }

    final subfolder = tamagotchi.age < 3
        ? '1year'
        : (tamagotchi.age < 6 ? '3years' : '6years');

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
      case Mood.sick:
        fileName = (tamagotchi.type == CharacterType.gecko || tamagotchi.type == CharacterType.sloth)
            ? 'sick.png'
            : 'shocked.png';
        break;
      case Mood.sleeping:
        fileName = 'sleeping.png';
        break;
      default:
        fileName = 'normal.png';
        break;
    }

    return Image.asset(
      'assets/$folder/$subfolder/$fileName',
      fit: BoxFit.contain,
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final Key? valueKey;

  const _StatItem({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueKey,
  });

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
          key: valueKey,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PixelText extends StatelessWidget {
  final String text;
  final Color color;
  final double pixelSize;
  final double spacing;

  const _PixelText({
    required this.text,
    required this.color,
    this.pixelSize = 2,
    this.spacing = 2,
  });

  static const Map<String, List<String>> _glyphs = {
    '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
    '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '10000', '11110', '00001', '00001', '11110'],
    '6': ['01110', '10000', '10000', '11110', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00001', '01110'],
    'P': ['11110', '10001', '10001', '11110', '10000', '10000', '10000'],
    'T': ['11111', '00100', '00100', '00100', '00100', '00100', '00100'],
  };

  @override
  Widget build(BuildContext context) {
    final glyphWidgets = text.toUpperCase().split('').map((character) {
      final pixels = _glyphs[character];
      if (pixels == null) {
        return SizedBox(width: spacing + (3 * pixelSize));
      }

      return Padding(
        padding: EdgeInsets.only(right: spacing),
        child: SizedBox(
          width: pixels.first.length * pixelSize,
          height: pixels.length * pixelSize,
          child: CustomPaint(
            painter: PixelPainter(
              pixels: pixels,
              color: color,
              gridWidth: pixels.first.length,
              gridHeight: pixels.length,
            ),
          ),
        ),
      );
    }).toList();

    if (glyphWidgets.isNotEmpty) {
      glyphWidgets.removeLast();
    }

    return Semantics(
      label: text.toUpperCase(),
      child: ExcludeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, children: glyphWidgets),
      ),
    );
  }
}

class _HardwareButton extends StatelessWidget {
  final Key? buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double iconSize;

  const _HardwareButton({
    this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconSize = 30,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          key: buttonKey,
          onTap: onPressed,
          child: Container(
            width: 70,
            height: 70,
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
              child: Icon(icon, color: Colors.white, size: iconSize),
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

  const _StatIcons({
    required this.label,
    required this.value,
    required this.icon,
  });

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
              icon,
              size: 14,
              color: index < value ? Colors.redAccent : Colors.black,
            );
          }),
        ),
      ],
    );
  }
}
