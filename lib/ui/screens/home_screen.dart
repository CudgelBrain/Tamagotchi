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
  final AudioPlayer _secondaryAudioPlayer = AudioPlayer();

  bool _isHappyTemporary = false;
  bool _isHappyTransitional = false;
  Timer? _happyTimer;
  bool _isStatusMenuOpen = false;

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
      'WORK_LOCKED': 'working unlocks\nat age 6',
      'TRAIN_LOCKED': 'learning unlocks\nat age 6',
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
      'CHARACTER': 'Character',
      'STAGE': 'Stage',
      'CONDITION': 'Condition',
      'HEALTHY': 'HEALTHY',
      'SICK': 'SICK',
      'POOP': 'Poop',
      'SKILLS': 'Skills',
      'STARTING_PET': 'Starting Pet',
      'RANDOM': 'Random',
      'KID': 'Kid',
      'RABBIT': 'Rabbit',
      'GECKO': 'Gecko',
      'SLOTH': 'Sloth',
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
      'WORK_LOCKED': '\u30d0\u30a4\u30c8\u306f6\u6b73\u304b\u3089\n\u89e3\u653e\u3055\u308c\u307e\u3059',
      'TRAIN_LOCKED': '\u8a13\u7df4\u306f6\u6b73\u304b\u3089\n\u89e3\u653e\u3055\u308c\u307e\u3059',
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
      'CHARACTER': '\u30ad\u30e3\u30e9\u30af\u30bf\u30fc',
      'STAGE': '\u6210\u9577\u6bb5\u964e',
      'CONDITION': '\u72b6\u614b',
      'HEALTHY': '\u5065\u5eb7',
      'SICK': '\u75c5\u6c17',
      'POOP': '\u3046\u3093\u3061',
      'SKILLS': '\u30b9\u30ad\u30eb',
      'STARTING_PET': '\u521d\u671f\u30da\u30c3\u30c8',
      'RANDOM': '\u30e9\u30f3\u30c0\u30e0',
      'KID': '\u30ad\u30c3\u30c9',
      'RABBIT': '\u30a6\u30b5\u30ae',
      'GECKO': '\u30e4\u30e2\u30ea',
      'SLOTH': '\u30ca\u30de\u30b1\u30e2\u30ce',
    },
  };

  // Command icons - universally unified knife and fork icon for all ages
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

  List<String> _cmdKeys(int age) => _cmdKeysPost6;
  List<IconData> _cmdIcons(int age) => _cmdIconsPost6;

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
    _secondaryAudioPlayer.dispose();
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

  void _playDoubleSound(String firstFileName, String secondFileName) async {
    final settings = ref.read(settingsProvider);
    if (!settings.soundEnabled) return;
    try {
      await _audioPlayer.setVolume(settings.volume);
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/$firstFileName'));

      await _secondaryAudioPlayer.setVolume(settings.volume);
      await _secondaryAudioPlayer.stop();
      _audioPlayer.onPlayerComplete.first.then((_) {
        _secondaryAudioPlayer.play(AssetSource('sounds/$secondFileName'));
      });
    } catch (e) {
      // Silently fail
    }
  }

  String _t(String key) {
    final lang = ref.watch(settingsProvider).language;
    return _translations[lang]?[key] ?? key;
  }

  void _onLeftButton() {
    _playActionSound('general/nav.wav');
    final tamagotchi = ref.read(tamagotchiProvider);
    final age = tamagotchi?.age ?? 0;
    setState(() {
      if (_isStatusMenuOpen) {
        // No left nav in status list
      } else if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        final total = 1 + jobs.length;
        _selectedJobIndex = (_selectedJobIndex - 1 + total) % total;
      } else if (_isTrainMenuOpen) {
        final dirs = ref.read(tamagotchiProvider.notifier).getAvailableTraining();
        final total = 1 + dirs.length;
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
    _playActionSound('general/nav.wav');
    final tamagotchi = ref.read(tamagotchiProvider);
    final age = tamagotchi?.age ?? 0;
    setState(() {
      if (_isStatusMenuOpen) {
        // No right nav in status list
      } else if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        final total = 1 + jobs.length;
        _selectedJobIndex = (_selectedJobIndex + 1) % total;
      } else if (_isTrainMenuOpen) {
        final dirs = ref.read(tamagotchiProvider.notifier).getAvailableTraining();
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

    // Status menu
    if (_isStatusMenuOpen) {
      _playActionSound('general/nav.wav');
      setState(() => _isStatusMenuOpen = false);
      return;
    }

    // Job menu selection
    if (_isJobMenuOpen) {
      if (tamagotchi.age < 6) {
        _playActionSound('general/error.wav');
        setState(() => _isJobMenuOpen = false);
        return;
      }
      if (_selectedJobIndex == 0) {
        _playActionSound('general/nav.wav');
        setState(() => _isJobMenuOpen = false);
        return;
      }
      final jobs = notifier.getAvailableJobs();
      final jobIdx = _selectedJobIndex - 1;
      if (jobIdx >= 0 && jobIdx < jobs.length) {
        if (notifier.startJob(jobs[jobIdx].id)) {
          _playActionSound('general/work-begin.wav');
          setState(() => _isJobMenuOpen = false);
        } else {
          _playActionSound('general/error.wav');
        }
      }
      return;
    }

    // Training menu selection
    if (_isTrainMenuOpen) {
      if (tamagotchi.age < 6) {
        _playActionSound('general/error.wav');
        setState(() => _isTrainMenuOpen = false);
        return;
      }
      if (_selectedTrainIndex == 0) {
        _playActionSound('general/nav.wav');
        setState(() => _isTrainMenuOpen = false);
        return;
      }
      final dirs = notifier.getAvailableTraining();
      final dirIdx = _selectedTrainIndex - 1;
      if (dirIdx >= 0 && dirIdx < dirs.length) {
        final result = notifier.train(dirs[dirIdx].id);
        if (result == 2) {
          _playActionSound('general/training-levelup.wav');
        } else if (result == 1) {
          _playActionSound('general/training-learn.wav');
        } else {
          _playActionSound('general/error.wav');
        }
      }
      return;
    }

    // Food menu
    if (_isFoodMenuOpen) {
      final foodPrefix = tamagotchi.type == CharacterType.gecko ? 'feed' : 'food';
      switch (_selectedFoodMenuIndex) {
        case 0:
          _playActionSound('general/food_select.wav');
          setState(() => _isFoodMenuOpen = false);
          break;
        case 1:
          if (notifier.feedRice()) {
            _playActionSound('${tamagotchi.type.name}/$foodPrefix-1.wav');
          } else {
            _playActionSound('general/error.wav');
          }
          break;
        case 2:
          if (notifier.feedSnack()) {
            _playActionSound('${tamagotchi.type.name}/$foodPrefix-2.wav');
          } else {
            _playActionSound('general/error.wav');
          }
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
        _playActionSound('general/food_select.wav');
        setState(() {
          _isFoodMenuOpen = true;
          _selectedFoodMenuIndex = 0;
        });
        break;
      case 'LIGHT':
        if (tamagotchi.isLightOff) {
          _playActionSound('general/lights_on.wav');
        } else {
          _playActionSound('general/lights_off.wav');
        }
        notifier.toggleLight();
        break;
      case 'PLAY':
        if (notifier.play()) {
          _happyTimer?.cancel();

          final isSloth = tamagotchi.type == CharacterType.sloth;

          if (isSloth) {
            // Transition In
            setState(() {
              _isHappyTransitional = true;
              _isHappyTemporary = false;
            });

            Timer(const Duration(milliseconds: 100), () {
              if (!mounted) return;
              // Happy State
              setState(() {
                _isHappyTransitional = false;
                _isHappyTemporary = true;
              });

              _happyTimer = Timer(const Duration(milliseconds: 800), () {
                if (!mounted) return;
                // Transition Out
                setState(() {
                  _isHappyTransitional = true;
                  _isHappyTemporary = false;
                });

                Timer(const Duration(milliseconds: 100), () {
                  if (!mounted) return;
                  // Back to Normal
                  setState(() {
                    _isHappyTransitional = false;
                    _isHappyTemporary = false;
                  });
                });
              });
            });
          } else {
            // Standard happy animation for non-sloth
            setState(() => _isHappyTemporary = true);
            _happyTimer = Timer(const Duration(seconds: 1), () {
              if (mounted) setState(() => _isHappyTemporary = false);
            });
          }

          final rand = DateTime.now().millisecond % 2 + 1;
          _playActionSound('${tamagotchi.type.name}/play-$rand.wav');
        } else {
          _playActionSound('general/error.wav');
        }
        break;
      case 'MED':
        if (notifier.heal()) {
          _playActionSound('general/med.wav');
        } else {
          _playActionSound('general/error.wav');
        }
        break;
      case 'CLEANUP':
        if (notifier.clean()) {
          _playActionSound('general/cleanup.wav');
        } else {
          _playActionSound('general/error.wav');
        }
        break;
      case 'STATUS':
        _playActionSound('general/nav.wav');
        setState(() => _isStatusMenuOpen = true);
        break;
      case 'WORK':
        if (age < 6) {
          _playActionSound('general/error.wav');
        } else {
          _playActionSound('general/food_select.wav');
        }
        setState(() {
          _isJobMenuOpen = true;
          _selectedJobIndex = 0;
        });
        break;
      case 'TRAIN':
        if (age < 6) {
          _playActionSound('general/error.wav');
        } else {
          _playActionSound('general/food_select.wav');
        }
        setState(() {
          _isTrainMenuOpen = true;
          _selectedTrainIndex = 0;
        });
        break;
    }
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
                  ListTile(
                    title: Text(
                      _t('STARTING_PET'),
                      style: const TextStyle(color: Color(0xFF4A4A4A)),
                    ),
                    trailing: DropdownButton<String>(
                      dropdownColor: const Color(0xFFFDFBF7),
                      value: currentSettings.preferredCharacterType,
                      items: const [
                        DropdownMenuItem(
                          value: 'random',
                          child: Text('Random',
                              style: TextStyle(color: Color(0xFF4A4A4A))),
                        ),
                        DropdownMenuItem(
                          value: 'kid',
                          child: Text('Kid',
                              style: TextStyle(color: Color(0xFF4A4A4A))),
                        ),
                        DropdownMenuItem(
                          value: 'rabbit',
                          child: Text('Rabbit',
                              style: TextStyle(color: Color(0xFF4A4A4A))),
                        ),
                        DropdownMenuItem(
                          value: 'gecko',
                          child: Text('Gecko',
                              style: TextStyle(color: Color(0xFF4A4A4A))),
                        ),
                        DropdownMenuItem(
                          value: 'sloth',
                          child: Text('Sloth',
                              style: TextStyle(color: Color(0xFF4A4A4A))),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          settingsNotifier.setPreferredCharacterType(val);
                        }
                      },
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
    ref.listen<Tamagotchi?>(tamagotchiProvider, (previous, next) {
      if (previous?.isWorking == true && next?.isWorking == false) {
        _playActionSound('general/work-finish.wav');
      }
    });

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
              child: Image.asset(
                'assets/images/general/gravestone.png',
                fit: BoxFit.contain,
              ),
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
    } else if (_isStatusMenuOpen) {
      lcdContent = _buildStatusLcd(tamagotchi, lcdTextColor);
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
                              !_isStatusMenuOpen &&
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
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: SizedBox(
                          width:
                              400, // Wider than 320 to allow buttons to sit "outside"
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
                                      padding: const EdgeInsets.only(
                                        right: 4.0,
                                      ),
                                      child: TextButton(
                                        onPressed: () {
                                          ref
                                              .read(tamagotchiProvider.notifier)
                                              .addAge();
                                        },
                                        style: TextButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFFFF3E0,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                        final currentSpeed =
                                            tamagotchi.gameSpeed;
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
                                        backgroundColor: const Color(
                                          0xFFFFF3E0,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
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
                                  isLocked: age < 6,
                                ),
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
                                  icon: Icons.audiotrack,
                                  activeColor: const Color(0xFFA8E6CF),
                                ),
                                _StatIcons(
                                  label: _t('ENERGY'),
                                  value: tamagotchi.energy.floor(),
                                  icon: Icons.electric_bolt,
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

  IconData _getSkillIcon(String skillId) {
    switch (skillId) {
      case 'cleaning':
        return Icons.cleaning_services;
      case 'service':
        return Icons.people;
      case 'cooking':
        return Icons.restaurant_menu;
      case 'delivery':
        return Icons.delivery_dining;
      case 'sales':
        return Icons.storefront;
      case 'construction':
        return Icons.construction;
      case 'office':
        return Icons.business_center;
      case 'care':
        return Icons.health_and_safety;
      case 'it':
        return Icons.computer;
      case 'design':
        return Icons.palette;
      case 'language':
        return Icons.translate;
      case 'management':
        return Icons.groups;
      default:
        return Icons.star;
    }
  }

  Widget _buildJobSelectionLcd(Tamagotchi tamagotchi, Color lcdTextColor) {
    if (tamagotchi.age < 6) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 48, color: lcdTextColor),
            const SizedBox(height: 16),
            Text(
              _t('WORK_LOCKED'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final lang = ref.watch(settingsProvider).language;
    final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
    final items = [null, ...jobs]; // null represents BACK

    if (_selectedJobIndex >= items.length) _selectedJobIndex = 0;

    return Column(
      children: [
        Container(
          height: 36,
          alignment: Alignment.center,
          child: Text(
            _t('SELECT_JOB'),
            style: TextStyle(
              color: lcdTextColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(height: 1, color: Colors.black26),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final isSelected = index == _selectedJobIndex;
              final item = items[index];

              if (item == null) {
                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.black12 : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.arrow_back, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _t('BACK'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black12 : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.black26 : Colors.transparent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.name(lang),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '\u00a5${item.totalWage}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 10, color: lcdTextColor),
                        const SizedBox(width: 2),
                        Text(
                          '${item.durationHours}h',
                          style: const TextStyle(fontSize: 10),
                        ),
                        const SizedBox(width: 8),
                        Icon(_getSkillIcon(item.skillCategory),
                            size: 10, color: lcdTextColor),
                        const SizedBox(width: 2),
                        Text(
                          'Lv${item.requiredSkillLevel}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrainSelectionLcd(Tamagotchi tamagotchi, Color lcdTextColor) {
    if (tamagotchi.age < 6) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 48, color: lcdTextColor),
            const SizedBox(height: 16),
            Text(
              _t('TRAIN_LOCKED'),
              style: TextStyle(
                color: lcdTextColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final lang = ref.watch(settingsProvider).language;
    final dirs = ref.read(tamagotchiProvider.notifier).getAvailableTraining();
    final items = [null, ...dirs];

    if (_selectedTrainIndex >= items.length) _selectedTrainIndex = 0;

    return Column(
      children: [
        Container(
          height: 36,
          alignment: Alignment.center,
          child: Text(
            _t('SELECT_TRAIN'),
            style: TextStyle(
              color: lcdTextColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(height: 1, color: Colors.black26),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final isSelected = index == _selectedTrainIndex;
              final item = items[index];

              if (item == null) {
                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.black12 : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.arrow_back, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _t('BACK'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }

              final currentSkill = (tamagotchi.skills[item.id] ?? 0.0);

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black12 : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.black26 : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(_getSkillIcon(item.id),
                                  size: 14, color: lcdTextColor),
                              const SizedBox(width: 4),
                              Text(
                                item.name(lang),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: List.generate(5, (i) {
                              return Icon(
                                i < currentSkill.floor()
                                    ? Icons.star
                                    : Icons.star_border,
                                size: 12,
                                color: lcdTextColor,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\u00a5${TamagotchiNotifier.costTrain}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Lv ${currentSkill.toStringAsFixed(1)}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusLcd(Tamagotchi tamagotchi, Color lcdTextColor) {
    final lang = ref.watch(settingsProvider).language;

    return Column(
      children: [
        Container(
          height: 36,
          alignment: Alignment.center,
          child: Text(
            _t('STATUS'),
            style: TextStyle(
              color: lcdTextColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(height: 1, color: Colors.black26),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              _buildStatusRow(_t('CHARACTER'), _t(tamagotchi.type.name.toUpperCase())),
              _buildStatusRow(_t('STAGE'), tamagotchi.stage.name.toUpperCase()),
              _buildStatusRow(_t('HEALTH'), '${tamagotchi.health.toInt()}%'),
              _buildStatusRow(
                _t('CONDITION'),
                tamagotchi.isSick ? _t('SICK') : _t('HEALTHY'),
              ),
              _buildStatusRow(_t('HUNGER'), tamagotchi.hunger.toStringAsFixed(1)),
              _buildStatusRow(_t('HAPPY'), tamagotchi.happiness.toStringAsFixed(1)),
              _buildStatusRow(_t('ENERGY'), tamagotchi.energy.toStringAsFixed(1)),
              _buildStatusRow(_t('POOP'), '${tamagotchi.poopCount}'),
              if (tamagotchi.age >= 6) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Divider(height: 1, color: Colors.black12),
                ),
                Text(
                  '${_t('SKILLS')}:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                ...skillDirections
                    .where((d) => tamagotchi.age >= d.requiredAge)
                    .map((d) {
                  final lvl =
                      (tamagotchi.skills[d.id] ?? 0.0).toStringAsFixed(1);
                  return Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(_getSkillIcon(d.id),
                                size: 12, color: lcdTextColor),
                            const SizedBox(width: 4),
                            Text(d.name(lang),
                                style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                        Text('Lv $lvl', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => setState(() => _isStatusMenuOpen = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.arrow_back, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _t('BACK'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          Text(value, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildCharacter(Tamagotchi tamagotchi) {
    if (tamagotchi.stage == GrowthStage.dead) {
      return Image.asset('assets/images/general/gravestone.png');
    }

    if (tamagotchi.stage == GrowthStage.egg) {
      return Image.asset('assets/images/general/egg.png', fit: BoxFit.contain);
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
        fileName = 'sick.png';
        break;
      case Mood.sleeping:
        fileName = 'sleeping.png';
        break;
      default:
        if (_isHappyTransitional && tamagotchi.type == CharacterType.sloth) {
          fileName = 'happy-t.png';
        } else if (_isHappyTemporary) {
          fileName = 'happy.png';
        } else {
          fileName = 'normal.png';
        }
        break;
    }

    return Image.asset(
      'assets/images/$folder/$subfolder/$fileName',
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
  final bool isLocked;

  const _StatItem({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueKey,
    this.width,
    this.isLocked = false,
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
      child: isLocked
          ? Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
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
                const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFFB0B0B0),
                  size: 20,
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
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
        mainAxisAlignment: MainAxisAlignment.center,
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
