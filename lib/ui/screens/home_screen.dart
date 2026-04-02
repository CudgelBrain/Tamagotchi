import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/tamagotchi.dart';
import '../../logic/tamagotchi_notifier.dart';
import '../common/pixel_painter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedCommandIndex = 0;
  Timer? _displayTimer;

  static const List<Map<String, dynamic>> _commands = [
    {'label': 'FOOD', 'icon': Icons.restaurant},
    {'label': 'LIGHT', 'icon': Icons.lightbulb_outline},
    {'label': 'PLAY', 'icon': Icons.sports_esports_outlined},
    {'label': 'MED', 'icon': Icons.medication_outlined},
    {'label': 'TOILET', 'icon': Icons.cleaning_services_outlined},
    {'label': 'SCOLD', 'icon': Icons.campaign_outlined},
    {'label': 'STATUS', 'icon': Icons.bar_chart_rounded},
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
    super.dispose();
  }

  void _onButtonA() {
    setState(() {
      _selectedCommandIndex = (_selectedCommandIndex + 1) % _commands.length;
    });
  }

  void _onButtonB() {
    final notifier = ref.read(tamagotchiProvider.notifier);
    switch (_selectedCommandIndex) {
      case 0:
        _showFoodMenu();
        break;
      case 1:
        notifier.toggleLight();
        break;
      case 2:
        notifier.play();
        break;
      case 3:
        notifier.heal();
        break;
      case 4:
        notifier.clean();
        break;
      case 5:
        notifier.scold();
        break;
      case 6:
        _showStatus();
        break;
    }
  }

  void _onButtonC() {
    setState(() {
      _selectedCommandIndex = 0;
    });
  }

  void _showFoodMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Rice'),
              onTap: () {
                ref.read(tamagotchiProvider.notifier).feedRice();
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Snack'),
              onTap: () {
                ref.read(tamagotchiProvider.notifier).feedSnack();
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  void _showStatus() {
    final tamagotchi = ref.read(tamagotchiProvider);
    if (tamagotchi == null) return;

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detailed Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Character: ${tamagotchi.type.name}'),
              Text('Stage: ${tamagotchi.stage.name}'),
              Text('Discipline: ${tamagotchi.discipline}%'),
              Text('Sickness: ${tamagotchi.isSick ? "SICK" : "HEALTHY"}'),
              Text('Poop: ${tamagotchi.poopCount}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDevTools() {
    final tamagotchi = ref.read(tamagotchiProvider);
    if (tamagotchi == null) return;

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Game Speed (Testing)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              title: const Text('Normal Speed (1x)'),
              trailing: tamagotchi.gameSpeed == 1.0 ? const Icon(Icons.check) : null,
              onTap: () {
                ref.read(tamagotchiProvider.notifier).setGameSpeed(1.0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Fast (10x)'),
              trailing: tamagotchi.gameSpeed == 10.0 ? const Icon(Icons.check) : null,
              onTap: () {
                ref.read(tamagotchiProvider.notifier).setGameSpeed(10.0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Super Fast (60x: 1s = 1m)'),
              trailing: tamagotchi.gameSpeed == 60.0 ? const Icon(Icons.check) : null,
              onTap: () {
                ref.read(tamagotchiProvider.notifier).setGameSpeed(60.0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Ultra Fast (3600x: 1s = 1h)'),
              trailing: tamagotchi.gameSpeed == 3600.0 ? const Icon(Icons.check) : null,
              onTap: () {
                ref.read(tamagotchiProvider.notifier).setGameSpeed(3600.0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Reset Game Data',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                ref.read(tamagotchiProvider.notifier).resetGame();
                Navigator.pop(context);
              },
            ),
          ],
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

    if (tamagotchi == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => ref.read(tamagotchiProvider.notifier).resetGame(),
            child: const Text('Start New Game'),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: _showDevTools,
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
                        child: Text(
                          '${tamagotchi.gameSpeed.toInt()}x',
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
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
                          _StatItem(label: 'AGE', value: '${tamagotchi.age}'),
                          _StatItem(label: 'WEIGHT', value: '${tamagotchi.weight}g'),
                          _StatItem(label: 'DISCIPLINE', value: '${tamagotchi.discipline}%'),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatIcons(label: 'HUNGER', value: tamagotchi.hunger, icon: Icons.restaurant),
                          _StatIcons(label: 'HAPPY', value: tamagotchi.happiness, icon: Icons.favorite),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatIcons(label: 'ENERGY', value: tamagotchi.energy, icon: Icons.bolt),
                          _StatItem(label: 'TIME', value: _formatDuration(tamagotchi.accumulatedTime)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // LCD Screen
                Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB5C78A),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF6D7757), width: 8),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          // Command Icons Top
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(4, (index) {
                                return Icon(
                                  _commands[index]['icon'],
                                  color: _selectedCommandIndex == index
                                      ? Colors.black
                                      : Colors.black26,
                                );
                              }),
                            ),
                          ),
                          const Spacer(),
                          // Character Display
                          Center(
                            child: SizedBox(
                              width: 150,
                              height: 150,
                              child: _buildCharacter(tamagotchi),
                            ),
                          ),
                          const Spacer(),
                          // Command Icons Bottom
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(3, (index) {
                                final i = index + 4;
                                return Icon(
                                  _commands[i]['icon'],
                                  color: _selectedCommandIndex == i
                                      ? Colors.black
                                      : Colors.black26,
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                      // Poops
                      if (tamagotchi.poopCount > 0)
                        ...List.generate(tamagotchi.poopCount, (index) {
                          // Space evenly on the bottom
                          final totalWidth = 260.0; // LCD width minus padding
                          final spacing = totalWidth / 4;
                          
                          return Positioned(
                            left: 20.0 + (index * spacing),
                            bottom: 20.0,
                            child: const Text(
                              '💩', // Using emoji for actual poop representation
                              style: TextStyle(fontSize: 24),
                            ),
                          );
                        }),
                      if (tamagotchi.isLightOff)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                // Physical Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HardwareButton(label: 'A', onPressed: _onButtonA),
                    _HardwareButton(label: 'B', onPressed: _onButtonB),
                    _HardwareButton(label: 'C', onPressed: _onButtonC),
                  ],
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

    return ColorFiltered(
      colorFilter: const ColorFilter.mode(
        Color(0xFFB5C78A), // LCD Background color
        BlendMode.multiply,
      ),
      child: Image.asset(
        'assets/$folder/$fileName',
        fit: BoxFit.contain,
      ),
    );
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
  final String label;
  final VoidCallback onPressed;

  const _HardwareButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Color(0xFF2A2A2A),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black45,
                  offset: Offset(0, 4),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label == 'A' ? 'SELECT' : label == 'B' ? 'DECIDE' : 'CANCEL',
          style: const TextStyle(color: Colors.white54, fontSize: 10),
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
