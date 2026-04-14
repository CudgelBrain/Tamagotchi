import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models/tamagotchi.dart';
import '../../data/models/job_listing.dart';
import '../../data/models/skill_direction.dart';
import '../../logic/tamagotchi_notifier.dart';
import '../../logic/settings_notifier.dart';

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
  bool _isJobMenuOpen = false;
  int _selectedJobIndex = 0;
  bool _isTrainMenuOpen = false;
  int _selectedTrainIndex = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<String, Map<String, String>> _translations = {
    'en': {
      'FOOD': 'FOOD',
      'LIGHT': 'LIGHT',
      'PLAY': 'PLAY',
      'MED': 'MED',
      'CLEANUP': 'CLEAN',
      'STATUS': 'STATUS',
      'WORK': 'WORK',
      'TRAIN': 'TRAIN',
      'BACK': 'BACK',
      'RICE': 'RICE',
      'SNACK': 'SNACK',
      'AGE': 'AGE',
      'WEIGHT': 'WT',
      'HEALTH': 'HP',
      'HUNGER': 'HUNGER',
      'HAPPY': 'HAPPY',
      'ENERGY': 'ENERGY',
      'MONEY': 'MONEY',
      'SETTINGS': 'SETTINGS',
      'LCD_FILTER': 'LCD Filter',
      'LANGUAGE': 'Language',
      'SOUND': 'Sound',
      'VOLUME': 'Volume',
      'CLOSE': 'Close',
      'START_GAME': 'Start New Game',
      'WORKING': 'WORKING...',
      'REMAINING': 'Remaining',
      'HOURLY': '/h',
      'HOURS': 'h',
      'YEN': '\u00a5',
      'SELECT_JOB': 'SELECT JOB',
      'SELECT_TRAIN': 'SELECT TRAINING',
      'SKILL_REQ': 'Skill',
      'NO_JOBS': 'No jobs available',
      'JOB_DONE': 'JOB COMPLETE!',
      'EARNED': 'Earned',
      'DEAD': 'R.I.P.',
      'KAROSHI': 'DEATH FROM OVERWORK',
      'AGE_REQ': 'Age',
      'SKILL_LV': 'Lv',
      'CHEAT': '+1 AGE',
    },
    'jp': {
      'FOOD': '\u98df\u4e8b',
      'LIGHT': '\u96fb\u6c17',
      'PLAY': '\u904a\u3076',
      'MED': '\u85ac',
      'CLEANUP': '\u6383\u9664',
      'STATUS': '\u72b6\u614b',
      'WORK': '\u30d0\u30a4\u30c8',
      'TRAIN': '\u8a13\u7df4',
      'BACK': '\u623b\u308b',
      'RICE': '\u3054\u306f\u3093',
      'SNACK': '\u304a\u3084\u3064',
      'AGE': '\u5e74\u9f62',
      'WEIGHT': '\u4f53\u91cd',
      'HEALTH': '\u4f53\u8abf',
      'HUNGER': '\u304a\u306a\u304b',
      'HAPPY': '\u3054\u304d\u3052\u3093',
      'ENERGY': '\u5143\u6c17',
      'MONEY': '\u304a\u91d1',
      'SETTINGS': '\u8a2d\u5b9a',
      'LCD_FILTER': '\u6db2\u6676\u98a8\u30d5\u30a3\u30eb\u30bf',
      'LANGUAGE': '\u8a00\u8a9e',
      'SOUND': '\u97f3\u97ff',
      'VOLUME': '\u97f3\u91cf',
      'CLOSE': '\u9589\u3058\u308b',
      'START_GAME': '\u65b0\u3057\u304f\u59cb\u3081\u308b',
      'WORKING': '\u52e4\u52d9\u4e2d...',
      'REMAINING': '\u6b8b\u308a',
      'HOURLY': '/\u6642',
      'HOURS': '\u6642\u9593',
      'YEN': '\u00a5',
      'SELECT_JOB': '\u6c42\u4eba\u3092\u9078\u629e',
      'SELECT_TRAIN': '\u8a13\u7df4\u65b9\u5411\u3092\u9078\u629e',
      'SKILL_REQ': '\u30b9\u30ad\u30eb',
      'NO_JOBS': '\u6c42\u4eba\u306a\u3057',
      'JOB_DONE': '\u304a\u75b2\u308c\u69d8\uff01',
      'EARNED': '\u5831\u916c',
      'DEAD': 'R.I.P.',
      'KAROSHI': '\u904e\u52b4\u6b7b',
      'AGE_REQ': '\u5e74\u9f62',
      'SKILL_LV': 'Lv',
      'CHEAT': '+1\u6b73',
    },
  };

  // Pre-age-6 commands (original v1.0.5)
  static const List<String> _cmdKeysPre6 = [
    'FOOD',
    'LIGHT',
    'PLAY',
    'MED',
    'CLEANUP',
    'STATUS',
  ];
  static const List<IconData> _cmdIconsPre6 = [
    Icons.lunch_dining,
    Icons.lightbulb_outline,
    Icons.sports_esports,
    Icons.medication_outlined,
    Icons.cleaning_services_outlined,
    Icons.bar_chart_rounded,
  ];

  // Post-age-6 commands (original + work + train)
  static const List<String> _cmdKeysPost6 = [
    'FOOD',
    'LIGHT',
    'PLAY',
    'MED',
    'CLEANUP',
    'WORK',
    'TRAIN',
    'STATUS',
  ];
  static const List<IconData> _cmdIconsPost6 = [
    Icons.restaurant,
    Icons.lightbulb_outline,
    Icons.sports_esports,
    Icons.medication_outlined,
    Icons.cleaning_services_outlined,
    Icons.work_outline,
    Icons.school_outlined,
    Icons.bar_chart_rounded,
  ];

  List<String> _cmdKeys(int age) => age >= 6 ? _cmdKeysPost6 : _cmdKeysPre6;
  List<IconData> _cmdIcons(int age) =>
      age >= 6 ? _cmdIconsPost6 : _cmdIconsPre6;

  static const List<String> _foodOptionKeys = ['BACK', 'RICE', 'SNACK'];
  static const List<IconData> _foodOptionIcons = [
    Icons.arrow_back,
    Icons.rice_bowl,
    Icons.cookie_outlined,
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
    final tamagotchi = ref.read(tamagotchiProvider);
    final age = tamagotchi?.age ?? 0;
    setState(() {
      if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        final total = 1 + jobs.length; // BACK + jobs
        _selectedJobIndex = (_selectedJobIndex - 1 + total) % total;
      } else if (_isTrainMenuOpen) {
        final dirs = ref
            .read(tamagotchiProvider.notifier)
            .getAvailableTraining();
        final total = 1 + dirs.length; // BACK + dirs
        _selectedTrainIndex = (_selectedTrainIndex - 1 + total) % total;
      } else if (_isFoodMenuOpen) {
        _selectedFoodMenuIndex =
            (_selectedFoodMenuIndex - 1 + _foodOptionKeys.length) %
            _foodOptionKeys.length;
      } else {
        final keys = _cmdKeys(age);
        _selectedCommandIndex =
            (_selectedCommandIndex - 1 + keys.length) % keys.length;
      }
    });
  }

  void _onRightButton() {
    _playActionSound('nav.wav');
    final tamagotchi = ref.read(tamagotchiProvider);
    final age = tamagotchi?.age ?? 0;
    setState(() {
      if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        final total = 1 + jobs.length;
        _selectedJobIndex = (_selectedJobIndex + 1) % total;
      } else if (_isTrainMenuOpen) {
        final dirs = ref
            .read(tamagotchiProvider.notifier)
            .getAvailableTraining();
        final total = 1 + dirs.length;
        _selectedTrainIndex = (_selectedTrainIndex + 1) % total;
      } else if (_isFoodMenuOpen) {
        _selectedFoodMenuIndex =
            (_selectedFoodMenuIndex + 1) % _foodOptionKeys.length;
      } else {
        final keys = _cmdKeys(age);
        _selectedCommandIndex = (_selectedCommandIndex + 1) % keys.length;
      }
    });
  }

  void _onSelectButton() {
    final notifier = ref.read(tamagotchiProvider.notifier);
    final tamagotchi = ref.read(tamagotchiProvider);
    if (tamagotchi == null) return;
    if (tamagotchi.isWorking) return;

    // Job menu selection
    if (_isJobMenuOpen) {
      if (_selectedJobIndex == 0) {
        _playActionSound('nav.wav');
        setState(() => _isJobMenuOpen = false);
        return;
      }
      final jobs = notifier.getAvailableJobs();
      final jobIdx = _selectedJobIndex - 1;
      if (jobIdx >= 0 && jobIdx < jobs.length) {
        _playActionSound('food_select.wav');
        notifier.startJob(jobs[jobIdx].id);
        setState(() => _isJobMenuOpen = false);
      }
      return;
    }

    // Training menu selection
    if (_isTrainMenuOpen) {
      if (_selectedTrainIndex == 0) {
        _playActionSound('nav.wav');
        setState(() => _isTrainMenuOpen = false);
        return;
      }
      final dirs = notifier.getAvailableTraining();
      final dirIdx = _selectedTrainIndex - 1;
      if (dirIdx >= 0 && dirIdx < dirs.length) {
        _playActionSound('playing.mp3');
        notifier.train(dirs[dirIdx].id);
      }
      return;
    }

    // Food menu
    if (_isFoodMenuOpen) {
      switch (_selectedFoodMenuIndex) {
        case 0:
          _playActionSound('food_select.wav');
          setState(() => _isFoodMenuOpen = false);
          break;
        case 1:
          _playActionSound('feeding.wav');
          notifier.feedRice();
          break;
        case 2:
          _playActionSound('feeding.wav');
          notifier.feedSnack();
          break;
      }
      return;
    }

    // Main command selection
    final age = tamagotchi.age;
    final keys = _cmdKeys(age);
    if (_selectedCommandIndex >= keys.length) return;
    final cmd = keys[_selectedCommandIndex];

    switch (cmd) {
      case 'FOOD':
        _playActionSound('food_select.wav');
        setState(() {
          _isFoodMenuOpen = true;
          _selectedFoodMenuIndex = 0;
        });
        break;
      case 'LIGHT':
        if (tamagotchi.isLightOff) {
          _playActionSound('lights_on.wav');
        } else {
          _playActionSound('lights_off.wav');
        }
        notifier.toggleLight();
        break;
      case 'PLAY':
        _playActionSound('playing.mp3');
        notifier.play();
        break;
      case 'MED':
        _playActionSound('nav.wav');
        notifier.heal();
        break;
      case 'CLEANUP':
        _playActionSound('cleanup.wav');
        notifier.clean();
        break;
      case 'STATUS':
        _playActionSound('nav.wav');
        _showStatus();
        break;
      case 'WORK':
        _playActionSound('food_select.wav');
        setState(() {
          _isJobMenuOpen = true;
          _selectedJobIndex = 0;
        });
        break;
      case 'TRAIN':
        _playActionSound('food_select.wav');
        setState(() {
          _isTrainMenuOpen = true;
          _selectedTrainIndex = 0;
        });
        break;
    }
  }

  void _showStatus() {
    final tamagotchi = ref.read(tamagotchiProvider);
    if (tamagotchi == null) return;
    final lang = ref.read(settingsProvider).language;

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('STATUS')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Character: ${tamagotchi.type.name}'),
                Text('Stage: ${tamagotchi.stage.name}'),
                Text('${_t('HEALTH')}: ${tamagotchi.health.toInt()}%'),
                Text('Condition: ${tamagotchi.isSick ? "SICK" : "HEALTHY"}'),
                Text(
                  '${_t('HUNGER')}: ${tamagotchi.hunger.toStringAsFixed(1)}',
                ),
                Text(
                  '${_t('HAPPY')}: ${tamagotchi.happiness.toStringAsFixed(1)}',
                ),
                Text(
                  '${_t('ENERGY')}: ${tamagotchi.energy.toStringAsFixed(1)}',
                ),
                Text('Poop: ${tamagotchi.poopCount}'),
                if (tamagotchi.age >= 6) ...[
                  const Divider(),
                  Text(
                    '${_t('MONEY')}: \u00a5${tamagotchi.money}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Skills:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...skillDirections
                      .where((d) => tamagotchi.age >= d.requiredAge)
                      .map((d) {
                        final lvl = (tamagotchi.skills[d.id] ?? 0.0)
                            .toStringAsFixed(1);
                        return Text('  ${d.name(lang)}: $lvl');
                      }),
                ],
                if (tamagotchi.isWorking)
                  Text(
                    'Working: ${getJobById(tamagotchi.currentJobId ?? '')?.nameJp ?? "?"}',
                  ),
              ],
            ),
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
      backgroundColor: const Color(0xFFFDFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final currentSettings = ref.watch(settingsProvider);
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _t('SETTINGS'),
                    style: const TextStyle(
                      color: Color(0xFF4A4A4A),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(
                      _t('LCD_FILTER'),
                      style: const TextStyle(color: Color(0xFF4A4A4A)),
                    ),
                    value: currentSettings.useLcdFilter,
                    activeColor: const Color(0xFFFFB74D),
                    onChanged: (val) => settingsNotifier.setLcdFilter(val),
                  ),
                  ListTile(
                    title: Text(
                      _t('LANGUAGE'),
                      style: const TextStyle(color: Color(0xFF4A4A4A)),
                    ),
                    trailing: DropdownButton<String>(
                      dropdownColor: const Color(0xFFFDFBF7),
                      value: currentSettings.language,
                      items: const [
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(
                            'English',
                            style: TextStyle(color: Color(0xFF4A4A4A)),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'jp',
                          child: Text(
                            '\u65e5\u672c\u8a9e',
                            style: TextStyle(color: Color(0xFF4A4A4A)),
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
                      style: const TextStyle(color: Color(0xFF4A4A4A)),
                    ),
                    value: currentSettings.soundEnabled,
                    activeColor: const Color(0xFFFFB74D),
                    onChanged: (val) => settingsNotifier.setSoundEnabled(val),
                  ),
                  if (currentSettings.soundEnabled)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.volume_down,
                            color: Color(0xFF4A4A4A),
                          ),
                          Expanded(
                            child: Slider(
                              value: currentSettings.volume,
                              activeColor: const Color(0xFFFFB74D),
                              inactiveColor: const Color(
                                0xFFFFB74D,
                              ).withAlpha(100),
                              onChanged: (val) =>
                                  settingsNotifier.setVolume(val),
                            ),
                          ),
                          const Icon(Icons.volume_up, color: Color(0xFF4A4A4A)),
                        ],
                      ),
                    ),
                  const Divider(color: Colors.black12),
                  ListTile(
                    title: const Text(
                      'Reset Game',
                      style: TextStyle(
                        color: Color(0xFFFF8B8B),
                        fontWeight: FontWeight.bold,
                      ),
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

  String? _selectedActionCostLabel() {
    final tamagotchi = ref.read(tamagotchiProvider);
    final age = tamagotchi?.age ?? 0;
    if (age < 6) return null;

    if (_isFoodMenuOpen) {
      switch (_foodOptionKeys[_selectedFoodMenuIndex]) {
        case 'RICE':
          return '\u00a5${TamagotchiNotifier.costFeedRice}';
        case 'SNACK':
          return '\u00a5${TamagotchiNotifier.costFeedSnack}';
        default:
          return null;
      }
    }

    final keys = _cmdKeys(age);
    if (_selectedCommandIndex >= keys.length) return null;

    switch (keys[_selectedCommandIndex]) {
      case 'MED':
        return '\u00a5${TamagotchiNotifier.costHeal}';
      case 'CLEANUP':
        return '\u00a5${TamagotchiNotifier.costClean}';
      case 'PLAY':
        return '\u00a5${TamagotchiNotifier.costPlay}';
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
        : const Color(0xFFF5F9F7);
    const lcdTextColor = Color(0xFF28311F);
    final lcdBorderColor = settings.useLcdFilter
        ? const Color(0xFF6D7757)
        : const Color(0xFFFFB74D); // Orange

    if (tamagotchi == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFDFBF7),
        body: Center(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB74D),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => ref.read(tamagotchiProvider.notifier).resetGame(),
            child: Text(
              _t('START_GAME'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }

    final age = tamagotchi.age;
    final cmdKeys = _cmdKeys(age);
    final cmdIcons = _cmdIcons(age);
    if (_selectedCommandIndex >= cmdKeys.length) {
      _selectedCommandIndex = 0;
    }

    final activeTitle = _isJobMenuOpen
        ? _t('SELECT_JOB')
        : _isTrainMenuOpen
        ? _t('SELECT_TRAIN')
        : _isFoodMenuOpen
        ? _t(_foodOptionKeys[_selectedFoodMenuIndex])
        : _t(cmdKeys[_selectedCommandIndex]);
    final selectedActionCost = _selectedActionCostLabel();

    Widget lcdContent;

    if (tamagotchi.stage == GrowthStage.dead) {
      final isKaroshi = tamagotchi.diedFromOverwork;
      lcdContent = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: Image.asset('assets/gravestone.png', fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            Text(
              isKaroshi ? _t('KAROSHI') : _t('DEAD'),
              style: TextStyle(
                color: isKaroshi ? Colors.red.shade900 : lcdTextColor,
                fontSize: isKaroshi ? 20 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else if (tamagotchi.isWorking) {
      final lang = ref.watch(settingsProvider).language;
      final job = getJobById(tamagotchi.currentJobId ?? '');
      final remainingMin =
          tamagotchi.workDurationMinutes - tamagotchi.workElapsedMinutes;
      final remainingH = (remainingMin / 60).ceil();

      lcdContent = Column(
        children: [
          Container(
            height: 56,
            alignment: Alignment.center,
            child: Text(
              _t('WORKING'),
              style: const TextStyle(
                color: lcdTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              job?.name(lang) ?? '???',
              style: const TextStyle(
                color: lcdTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_t('REMAINING')}: $remainingH${_t('HOURS')}',
            style: TextStyle(color: lcdTextColor.withAlpha(180), fontSize: 12),
          ),
          const Spacer(),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: _buildCharacter(tamagotchi),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '\u00a5${job?.totalWage ?? 0}',
              style: const TextStyle(
                color: lcdTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _buildWorkProgressBar(tamagotchi),
          const SizedBox(height: 16),
        ],
      );
    } else if (_isJobMenuOpen) {
      lcdContent = _buildJobSelectionLcd(tamagotchi, lcdTextColor);
    } else if (_isTrainMenuOpen) {
      lcdContent = _buildTrainSelectionLcd(tamagotchi, lcdTextColor);
    } else {
      lcdContent = Stack(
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
                          : Text(
                              selectedActionCost,
                              style: const TextStyle(
                                color: Color(0xFFFBC02D), // Yellow
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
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
                  width: 180,
                  height: 180,
                  child: _buildCharacter(tamagotchi),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0, left: 4, right: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(cmdKeys.length, (index) {
                    return Icon(
                      cmdIcons[index],
                      size: cmdKeys.length > 6 ? 14 : 18,
                      color:
                          !_isFoodMenuOpen &&
                              !_isJobMenuOpen &&
                              !_isTrainMenuOpen &&
                              _selectedCommandIndex == index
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
              const totalWidth = 292.0;
              final spacing = totalWidth / 4;
              return Positioned(
                left: 10.0 + (index * spacing),
                bottom: 80.0,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.black,
                      BlendMode.srcIn,
                    ),
                    child: Text('\ud83d\udca9', style: TextStyle(fontSize: 24)),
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
    }

    if (settings.useLcdFilter) {
      lcdContent = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFFB5C78A),
          BlendMode.multiply,
        ),
        child: lcdContent,
      );
    }

    const double unifiedWidth = 320.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header bar - wider than unifiedWidth to prevent clipping
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12.0,
                        ),
                        child: SizedBox(
                          width: 400, // Wider than 320 to allow buttons to sit "outside"
                          height: 50,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 0,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.settings_rounded,
                                    color: Color(0xFFFFB74D),
                                  ),
                                  onPressed: _showSettings,
                                ),
                              ),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'WELPCHI',
                                  style: TextStyle(
                                    color: Color(0xFFFFB74D),
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4.0),
                                      child: TextButton(
                                        onPressed: () {
                                          ref
                                              .read(tamagotchiProvider.notifier)
                                              .addAge();
                                        },
                                        style: TextButton.styleFrom(
                                          backgroundColor: const Color(0xFFFFF3E0),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: Text(
                                          _t('CHEAT'),
                                          style: const TextStyle(
                                            color: Color(0xFFFFB74D),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TextButton(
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
                                        backgroundColor: const Color(0xFFFFF3E0),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        '${tamagotchi.gameSpeed.toInt()}x',
                                        style: const TextStyle(
                                          color: Color(0xFFFFB74D),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Stats HUD
                      SizedBox(
                        width: unifiedWidth,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (age < 6) ...[
                                  Expanded(
                                    child: _StatItem(
                                      label: _t('AGE'),
                                      value: '${tamagotchi.age}',
                                      width: double.infinity,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatIcons(
                                      label: _t('HEALTH'),
                                      value: (tamagotchi.health / 20).floor(),
                                      icon: Icons.favorite_rounded,
                                      activeColor: const Color(0xFFFF8B8B),
                                      width: double.infinity,
                                    ),
                                  ),
                                ] else ...[
                                  _StatItem(
                                    label: _t('AGE'),
                                    value: '${tamagotchi.age}',
                                  ),
                                  _StatIcons(
                                    label: _t('HEALTH'),
                                    value: (tamagotchi.health / 20).floor(),
                                    icon: Icons.favorite_rounded,
                                    activeColor: const Color(0xFFFF8B8B),
                                  ),
                                  _StatItem(
                                    label: _t('MONEY'),
                                    value: '\u00a5${tamagotchi.money}',
                                    valueColor: const Color(0xFFF6D365),
                                    valueKey: const Key('money_value'),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatIcons(
                                  label: _t('HUNGER'),
                                  value: tamagotchi.hunger.floor(),
                                  icon: Icons.lunch_dining_rounded,
                                  activeColor: const Color(0xFFFFD3B6),
                                ),
                                _StatIcons(
                                  label: _t('HAPPY'),
                                  value: tamagotchi.happiness.floor(),
                                  icon: Icons.music_note_rounded,
                                  activeColor: const Color(0xFFA8E6CF),
                                ),
                                _StatIcons(
                                  label: _t('ENERGY'),
                                  value: tamagotchi.energy.floor(),
                                  icon: Icons.bolt_rounded,
                                  activeColor: const Color(0xFFA8D8EA),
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
                        width: unifiedWidth,
                        height: 440,
                        decoration: BoxDecoration(
                          color: lcdBgColor,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: lcdBorderColor, width: 14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(5),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: lcdContent,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Physical Buttons
                      SizedBox(
                        width: unifiedWidth,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _HardwareButton(
                              buttonKey: const Key('button_left'),
                              icon: Icons.chevron_left_rounded,
                              label: 'LEFT',
                              onPressed: _onLeftButton,
                              iconSize: 55,
                            ),
                            _HardwareButton(
                              buttonKey: const Key('button_select'),
                              icon: Icons.circle,
                              label: 'SELECT',
                              onPressed: _onSelectButton,
                              iconSize: 24,
                            ),
                            _HardwareButton(
                              buttonKey: const Key('button_right'),
                              icon: Icons.chevron_right_rounded,
                              label: 'RIGHT',
                              onPressed: _onRightButton,
                              iconSize: 55,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                'TIME: ${_formatDuration(tamagotchi.accumulatedTime)}',
                style: const TextStyle(
                  color: Color(0xFFC4C4C4),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobSelectionLcd(Tamagotchi tamagotchi, Color lcdTextColor) {
    final lang = ref.watch(settingsProvider).language;
    final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
    final totalItems = 1 + jobs.length;

    if (_selectedJobIndex >= totalItems) {
      _selectedJobIndex = 0;
    }

    if (_selectedJobIndex == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _t('SELECT_JOB'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Icon(Icons.arrow_back, size: 48, color: lcdTextColor),
            const SizedBox(height: 8),
            Text(
              _t('BACK'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '${jobs.length} jobs',
              style: TextStyle(
                color: lcdTextColor.withAlpha(120),
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    final job = jobs[_selectedJobIndex - 1];
    final playerSkill = (tamagotchi.skills[job.skillCategory] ?? 0.0);

    return Column(
      children: [
        Container(
          height: 40,
          alignment: Alignment.center,
          child: Text(
            _t('SELECT_JOB'),
            style: TextStyle(
              color: lcdTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const Divider(height: 1, color: Colors.black26),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  job.name(lang),
                  style: TextStyle(
                    color: lcdTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  job.description(lang),
                  style: TextStyle(
                    color: lcdTextColor.withAlpha(180),
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _JobInfoChip(
                      icon: Icons.schedule,
                      label: '${job.durationHours}${_t('HOURS')}',
                    ),
                    const SizedBox(width: 8),
                    _JobInfoChip(
                      icon: Icons.payments,
                      label: '\u00a5${job.hourlyWage}${_t('HOURLY')}',
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (job.isFoodService)
                      const _JobInfoChip(
                        icon: Icons.restaurant,
                        label: '\u307e\u304b\u306a\u3044\u6709',
                      ),
                    if (job.isFoodService) const SizedBox(width: 8),
                    _JobInfoChip(
                      icon: Icons.star,
                      label:
                          '${_t('SKILL_LV')}${playerSkill.toStringAsFixed(1)}/${job.requiredSkillLevel}',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_t('EARNED')}: \u00a5${job.totalWage}',
                  style: TextStyle(
                    color: lcdTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  getDirectionById(job.skillCategory)?.name(lang) ?? '',
                  style: TextStyle(
                    color: lcdTextColor.withAlpha(150),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '$_selectedJobIndex/${jobs.length}',
            style: TextStyle(color: lcdTextColor.withAlpha(120), fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildTrainSelectionLcd(Tamagotchi tamagotchi, Color lcdTextColor) {
    final lang = ref.watch(settingsProvider).language;
    final dirs = ref.read(tamagotchiProvider.notifier).getAvailableTraining();
    final totalItems = 1 + dirs.length;

    if (_selectedTrainIndex >= totalItems) {
      _selectedTrainIndex = 0;
    }

    if (_selectedTrainIndex == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _t('SELECT_TRAIN'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Icon(Icons.arrow_back, size: 48, color: lcdTextColor),
            const SizedBox(height: 8),
            Text(
              _t('BACK'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '${dirs.length} directions',
              style: TextStyle(
                color: lcdTextColor.withAlpha(120),
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    final dir = dirs[_selectedTrainIndex - 1];
    final currentSkill = (tamagotchi.skills[dir.id] ?? 0.0);

    const dirIcons = <String, IconData>{
      'cleaning': Icons.cleaning_services,
      'service': Icons.people,
      'cooking': Icons.restaurant_menu,
      'delivery': Icons.delivery_dining,
      'sales': Icons.storefront,
      'construction': Icons.construction,
      'office': Icons.business_center,
      'care': Icons.health_and_safety,
      'it': Icons.computer,
      'design': Icons.palette,
      'language': Icons.translate,
      'management': Icons.groups,
    };

    return Column(
      children: [
        Container(
          height: 40,
          alignment: Alignment.center,
          child: Text(
            _t('SELECT_TRAIN'),
            style: TextStyle(
              color: lcdTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const Divider(height: 1, color: Colors.black26),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                dirIcons[dir.id] ?? Icons.school,
                size: 48,
                color: lcdTextColor,
              ),
              const SizedBox(height: 12),
              Text(
                dir.name(lang),
                style: TextStyle(
                  color: lcdTextColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return Icon(
                    i < currentSkill.floor() ? Icons.star : Icons.star_border,
                    size: 20,
                    color: lcdTextColor,
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                '${_t('SKILL_LV')} ${currentSkill.toStringAsFixed(1)} / 5.0',
                style: TextStyle(
                  color: lcdTextColor.withAlpha(180),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Cost: \u00a5${TamagotchiNotifier.costTrain} / 0.5 ${_t('ENERGY')}',
                style: TextStyle(
                  color: lcdTextColor.withAlpha(150),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '$_selectedTrainIndex/${dirs.length}',
            style: TextStyle(color: lcdTextColor.withAlpha(120), fontSize: 10),
          ),
        ),
      ],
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
        fileName =
            (tamagotchi.type == CharacterType.gecko ||
                tamagotchi.type == CharacterType.sloth)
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

  Widget _buildWorkProgressBar(Tamagotchi tamagotchi) {
    if (tamagotchi.workDurationMinutes <= 0) return const SizedBox.shrink();
    final progress =
        tamagotchi.workElapsedMinutes / tamagotchi.workDurationMinutes;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.black12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF28311F),
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(progress * 100).toInt()}%',
            style: const TextStyle(
              color: Color(0xFF28311F),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final Key? valueKey;
  final double? width;

  const _StatItem({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueKey,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 105,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF888888),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              color: valueColor ?? const Color(0xFF4A4A4A),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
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
    return GestureDetector(
      key: buttonKey,
      onTap: onPressed,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: const Color(0xFFFDFBF7),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              offset: const Offset(4, 6),
              blurRadius: 12,
            ),
            BoxShadow(
              color: Colors.white,
              offset: const Offset(-4, -6),
              blurRadius: 12,
            ),
          ],
        ),
        child: Center(
          child: Icon(icon, color: const Color(0xFFFFB74D), size: iconSize),
        ),
      ),
    );
  }
}

class _StatIcons extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color activeColor;
  final double? width;

  const _StatIcons({
    required this.label,
    required this.value,
    required this.icon,
    this.activeColor = Colors.redAccent,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 105,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF888888),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Icon(
                icon,
                size: 14,
                color: index < value ? activeColor : const Color(0xFFE0E0E0),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _JobInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _JobInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF4A4A4A)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF4A4A4A),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
