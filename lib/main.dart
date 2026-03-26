import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _appBackground = Color(0xFF0E1628);
const _shellColor = Color(0xFFE4D1B1);
const _shellBorderColor = Color(0xFFC1A47B);
const _lcdColor = Color(0xFFB5C78A);
const _lcdBorderColor = Color(0xFF6D7757);
const _lcdTextColor = Color(0xFF28311F);
const _buttonColor = Color(0xFF2A2A2A);
const _buttonShadowColor = Color(0xFF1A1A1A);
const _accentColor = Color(0xFF6F8B46);
const _warningColor = Color(0xFFC76A3D);

const List<_CommandVisual> _commands = [
  _CommandVisual(label: 'FOOD', icon: Icons.restaurant),
  _CommandVisual(label: 'LIGHT', icon: Icons.lightbulb_outline),
  _CommandVisual(label: 'PLAY', icon: Icons.sports_esports_outlined),
  _CommandVisual(label: 'MED', icon: Icons.medication_outlined),
  _CommandVisual(label: 'TOILET', icon: Icons.cleaning_services_outlined),
  _CommandVisual(label: 'SCOLD', icon: Icons.campaign_outlined),
  _CommandVisual(label: 'STATUS', icon: Icons.bar_chart_rounded),
];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tamagotchi',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accentColor,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: _appBackground,
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _maxStat = 4;
  static const _maxPoopCount = 4;
  static const _tickDuration = Duration(seconds: 5);

  int hunger = 2;
  int happiness = 2;
  int energy = 2;
  int age = 0;
  int poopCount = 0;
  int selectedCommandIndex = 0;
  bool isDead = false;
  bool isSick = false;

  Timer? _statTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_initGame());
  }

  @override
  void dispose() {
    _statTimer?.cancel();
    super.dispose();
  }

  Future<void> _initGame() async {
    await loadData();
    if (!mounted) {
      return;
    }
    _startStatTimer();
  }

  void _startStatTimer() {
    _statTimer?.cancel();
    _statTimer = Timer.periodic(_tickDuration, (timer) {
      if (!mounted || isDead) {
        timer.cancel();
        return;
      }

      setState(() {
        hunger = (hunger - 1).clamp(0, _maxStat);
        happiness = (happiness - 1).clamp(0, _maxStat);
        energy = (energy - 1).clamp(0, _maxStat);
        age += 1;
        poopCount = (poopCount + 1).clamp(0, _maxPoopCount);
        if (poopCount >= _maxPoopCount) {
          isSick = true;
        }
        _refreshLifeState();
      });

      unawaited(saveData());

      if (isDead) {
        timer.cancel();
      }
    });
  }

  String get currentImage {
    if (isDead) {
      return 'gravestone.png';
    }
    if (isSick || poopCount >= 2) {
      return 'angry.png';
    }
    if (hunger == 0 || happiness == 0) {
      return 'crying.png';
    }
    if (hunger == 1 || happiness == 1 || energy == 1) {
      return 'shocked.png';
    }
    if (isSleeping) {
      return 'sleeping.png';
    }
    return 'normal.png';
  }

  bool get isSleeping => !isDead && energy >= _maxStat;

  String get moodLabel {
    if (isDead) {
      return 'STATE: GAME OVER';
    }
    if (isSick) {
      return 'STATE: NEEDS MEDICINE';
    }
    if (poopCount > 0) {
      return 'STATE: CLEAN UP';
    }
    if (isSleeping) {
      return 'STATE: SLEEP MODE';
    }
    if (hunger <= 1 || happiness <= 1 || energy <= 1) {
      return 'STATE: NEEDS CARE';
    }
    return 'STATE: CONTENT';
  }

  String get currentCommandLabel => 'CMD: ${_commands[selectedCommandIndex].label}';

  String get messLabel => isSick ? 'MESS x$poopCount | SICK' : 'MESS x$poopCount';

  void feedPet() {
    if (isDead) {
      return;
    }

    setState(() {
      hunger = (hunger + 1).clamp(0, _maxStat);
      happiness = (happiness + 1).clamp(0, _maxStat);
      _refreshLifeState();
    });

    unawaited(saveData());
  }

  void playWithPet() {
    if (isDead) {
      return;
    }

    setState(() {
      happiness = (happiness + 1).clamp(0, _maxStat);
      energy = (energy - 1).clamp(0, _maxStat);
      _refreshLifeState();
    });

    unawaited(saveData());
  }

  void sleepPet() {
    if (isDead) {
      return;
    }

    setState(() {
      energy = (energy + 2).clamp(0, _maxStat);
      hunger = (hunger - 1).clamp(0, _maxStat);
      _refreshLifeState();
    });

    unawaited(saveData());
  }

  void giveMedicine() {
    if (isDead) {
      return;
    }

    if (!isSick) {
      _showSnack('No medicine needed right now.');
      return;
    }

    setState(() {
      isSick = false;
    });

    _showSnack('Medicine worked.');
    unawaited(saveData());
  }

  void cleanPoop() {
    if (isDead) {
      return;
    }

    if (poopCount == 0) {
      _showSnack('Nothing to clean.');
      return;
    }

    setState(() {
      poopCount = 0;
    });

    _showSnack(isSick ? 'Floor cleaned. Medicine still needed.' : 'All clean.');
    unawaited(saveData());
  }

  Future<void> resetGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) {
      return;
    }

    setState(() {
      hunger = 2;
      happiness = 2;
      energy = 2;
      age = 0;
      poopCount = 0;
      isDead = false;
      isSick = false;
      selectedCommandIndex = 0;
    });

    _startStatTimer();
  }

  void selectPreviousCommand() {
    setState(() {
      selectedCommandIndex =
          (selectedCommandIndex - 1 + _commands.length) % _commands.length;
    });
    unawaited(saveData());
  }

  void selectNextCommand() {
    setState(() {
      selectedCommandIndex = (selectedCommandIndex + 1) % _commands.length;
    });
    unawaited(saveData());
  }

  void executeSelectedCommand() {
    if (isDead && selectedCommandIndex != 6) {
      _showSnack('Reset is required before more commands can run.');
      return;
    }

    switch (selectedCommandIndex) {
      case 0:
        feedPet();
        break;
      case 1:
        sleepPet();
        break;
      case 2:
        playWithPet();
        break;
      case 3:
        giveMedicine();
        break;
      case 4:
        cleanPoop();
        break;
      case 5:
        _showSnack('Discipline logic is planned next.');
        break;
      case 6:
        _showStatusDialog();
        break;
    }
  }

  void _refreshLifeState() {
    isDead = hunger == 0 || happiness == 0 || energy == 0;
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showStatusDialog() {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pet Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Age: $age'),
              Text('Hunger: $hunger/$_maxStat'),
              Text('Happiness: $happiness/$_maxStat'),
              Text('Energy: $energy/$_maxStat'),
              Text('Mess: $poopCount/$_maxPoopCount'),
              Text(isSick ? 'Health: Sick' : 'Health: Stable'),
              Text(isDead ? 'State: Game over' : 'State: Active'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hunger', hunger);
    await prefs.setInt('happiness', happiness);
    await prefs.setInt('energy', energy);
    await prefs.setBool('isDead', isDead);
    await prefs.setBool('isSick', isSick);
    await prefs.setInt('age', age);
    await prefs.setInt('poopCount', poopCount);
    await prefs.setInt('selectedCommandIndex', selectedCommandIndex);
    await prefs.setInt('lastTime', DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final lastTime = prefs.getInt('lastTime');

    if (!mounted) {
      return;
    }

    setState(() {
      hunger = prefs.getInt('hunger') ?? 2;
      happiness = prefs.getInt('happiness') ?? 2;
      energy = prefs.getInt('energy') ?? 2;
      isDead = prefs.getBool('isDead') ?? false;
      isSick = prefs.getBool('isSick') ?? false;
      age = prefs.getInt('age') ?? 0;
      poopCount = prefs.getInt('poopCount') ?? 0;
      selectedCommandIndex =
          (prefs.getInt('selectedCommandIndex') ?? 0).clamp(0, _commands.length - 1);
    });

    if (lastTime == null || isDead) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final diffSeconds = ((now - lastTime) / 1000).floor();
    final decay = diffSeconds ~/ _tickDuration.inSeconds;

    if (decay <= 0) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      hunger = (hunger - decay).clamp(0, _maxStat);
      happiness = (happiness - decay).clamp(0, _maxStat);
      energy = (energy - decay).clamp(0, _maxStat);
      poopCount = (poopCount + decay).clamp(0, _maxPoopCount);
      if (poopCount >= _maxPoopCount) {
        isSick = true;
      }
      _refreshLifeState();
    });

    await saveData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF16233A), Color(0xFF09111F)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    const Text(
                      'TAMAGOTCHI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Visible demo step: LCD shell + command bar + mess cleanup.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.74),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                      decoration: BoxDecoration(
                        color: _shellColor,
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(color: _shellBorderColor, width: 4),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 24,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            key: const Key('lcd_screen'),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _lcdColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: _lcdBorderColor, width: 4),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'AGE $age',
                                      style: const TextStyle(
                                        color: _lcdTextColor,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    Text(
                                      isDead ? 'RIP' : isSleeping ? 'SLEEP' : 'LIVE',
                                      style: TextStyle(
                                        color: isDead ? _warningColor : _lcdTextColor,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _StatusMeter(
                                        label: 'HUNGER',
                                        value: hunger,
                                        filledIcon: Icons.favorite,
                                        emptyIcon: Icons.favorite_border,
                                        activeColor: _warningColor,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _StatusMeter(
                                        label: 'HAPPY',
                                        value: happiness,
                                        filledIcon: Icons.favorite,
                                        emptyIcon: Icons.favorite_border,
                                        activeColor: _accentColor,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _StatusMeter(
                                        label: 'ENERGY',
                                        value: energy,
                                        filledIcon: Icons.bolt,
                                        activeColor: _lcdTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  height: 148,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 220),
                                        child: ColorFiltered(
                                          colorFilter: const ColorFilter.mode(
                                            _lcdColor,
                                            BlendMode.multiply,
                                          ),
                                          child: Image.asset(
                                            'assets/$currentImage',
                                            key: ValueKey(currentImage),
                                            height: 120,
                                            fit: BoxFit.contain,
                                            filterQuality: FilterQuality.none,
                                            isAntiAlias: false,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.pets,
                                                size: 72,
                                                color: _lcdTextColor,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      if (isSleeping)
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Text(
                                            'Zzz',
                                            style: TextStyle(
                                              color: _lcdTextColor.withOpacity(0.72),
                                              fontSize: 22,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.4,
                                            ),
                                          ),
                                        ),
                                      if (poopCount > 0)
                                        Positioned(
                                          left: 12,
                                          bottom: 10,
                                          child: _MessOverlay(count: poopCount),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.16),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        moodLabel,
                                        style: const TextStyle(
                                          color: _lcdTextColor,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        currentCommandLabel,
                                        style: const TextStyle(
                                          color: _lcdTextColor,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        messLabel,
                                        key: const Key('mess_status'),
                                        style: const TextStyle(
                                          color: _lcdTextColor,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _CommandBar(
                            selectedIndex: selectedCommandIndex,
                            onSelected: (index) {
                              setState(() {
                                selectedCommandIndex = index;
                              });
                              unawaited(saveData());
                            },
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _HardwareButton(
                                key: const Key('button_a'),
                                label: 'A',
                                hint: 'LEFT',
                                onPressed: selectPreviousCommand,
                              ),
                              _HardwareButton(
                                key: const Key('button_b'),
                                label: 'B',
                                hint: 'DO',
                                onPressed: executeSelectedCommand,
                              ),
                              _HardwareButton(
                                key: const Key('button_c'),
                                label: 'C',
                                hint: 'RIGHT',
                                onPressed: selectNextCommand,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: resetGame,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _buttonColor,
                              side: const BorderSide(color: _buttonColor, width: 2),
                            ),
                            child: const Text('Reset Save'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Current demo path: A/C changes command, B executes it.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.68),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMeter extends StatelessWidget {
  const _StatusMeter({
    required this.label,
    required this.value,
    required this.filledIcon,
    required this.activeColor,
    this.emptyIcon,
  });

  final String label;
  final int value;
  final IconData filledIcon;
  final IconData? emptyIcon;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label $value/4',
          style: const TextStyle(
            color: _lcdTextColor,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 2,
          runSpacing: 2,
          children: List.generate(4, (index) {
            final filled = index < value;
            return Icon(
              filled ? filledIcon : emptyIcon ?? filledIcon,
              size: 14,
              color: filled ? activeColor : activeColor.withOpacity(0.25),
            );
          }),
        ),
      ],
    );
  }
}

class _MessOverlay extends StatelessWidget {
  const _MessOverlay({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        count,
        (index) => Padding(
          padding: EdgeInsets.only(right: index == count - 1 ? 0 : 6),
          child: const _MessPile(),
        ),
      ),
    );
  }
}

class _MessPile extends StatelessWidget {
  const _MessPile();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 14,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 1,
            bottom: 0,
            child: _MessBlob(size: 8),
          ),
          Positioned(
            right: 1,
            bottom: 0,
            child: _MessBlob(size: 8),
          ),
          const Positioned(
            left: 3,
            right: 3,
            bottom: 4,
            child: _MessBlob(size: 8),
          ),
          const Positioned(
            left: 5,
            right: 5,
            top: 0,
            child: _MessBlob(size: 6),
          ),
        ],
      ),
    );
  }
}

class _MessBlob extends StatelessWidget {
  const _MessBlob({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: _lcdTextColor,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _CommandBar extends StatelessWidget {
  const _CommandBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('command_bar'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_commands.length, (index) {
          final command = _commands[index];
          final selected = index == selectedIndex;

          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? _lcdTextColor : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                command.icon,
                size: 18,
                color: selected ? _lcdColor : _lcdTextColor,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _HardwareButton extends StatelessWidget {
  const _HardwareButton({
    required this.label,
    required this.hint,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 76,
          height: 76,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: _buttonColor,
              foregroundColor: Colors.white,
              elevation: 8,
              shadowColor: _buttonShadowColor,
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          hint,
          style: const TextStyle(
            color: _buttonColor,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _CommandVisual {
  const _CommandVisual({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
