import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models/tamagotchi.dart';
import '../../data/models/job_listing.dart';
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
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<String, Map<String, String>> _translations = {
    'en': {
      'WORK': 'WORK',
      'REST': 'REST',
      'TRAIN': 'TRAIN',
      'HEAL': 'HEAL',
      'FOOD': 'FOOD',
      'CLEANUP': 'CLEAN',
      'STATUS': 'STATUS',
      'BACK': 'BACK',
      'ONIGIRI': 'ONIGIRI',
      'BENTO': 'BENTO',
      'AGE': 'AGE',
      'WEIGHT': 'WT',
      'HEALTH': 'HP',
      'SKILL': 'SKILL',
      'STAMINA': 'STAMINA',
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
      'YEN': '¥',
      'SELECT_JOB': 'SELECT JOB',
      'SKILL_REQ': 'Skill',
      'NO_JOBS': 'No jobs available',
      'LOCKED': 'LOCKED',
      'JOB_DONE': 'JOB COMPLETE!',
      'EARNED': 'Earned',
    },
    'jp': {
      'WORK': 'バイト',
      'REST': '休憩',
      'TRAIN': '訓練',
      'HEAL': '回復',
      'FOOD': '食事',
      'CLEANUP': '掃除',
      'STATUS': '状態',
      'BACK': '戻る',
      'ONIGIRI': 'おにぎり',
      'BENTO': '弁当',
      'AGE': '年齢',
      'WEIGHT': '体重',
      'HEALTH': '体調',
      'SKILL': 'スキル',
      'STAMINA': '体力',
      'MONEY': 'お金',
      'SETTINGS': '設定',
      'LCD_FILTER': '液晶風フィルタ',
      'LANGUAGE': '言語',
      'SOUND': '音響',
      'VOLUME': '音量',
      'CLOSE': '閉じる',
      'START_GAME': '新しく始める',
      'WORKING': '勤務中...',
      'REMAINING': '残り',
      'HOURLY': '/時',
      'HOURS': '時間',
      'YEN': '¥',
      'SELECT_JOB': '求人を選択',
      'SKILL_REQ': 'スキル',
      'NO_JOBS': '求人なし',
      'LOCKED': '未解放',
      'JOB_DONE': 'お疲れ様！',
      'EARNED': '報酬',
    },
  };

  static const List<String> _commandKeys = [
    'WORK',
    'REST',
    'TRAIN',
    'FOOD',
    'HEAL',
    'CLEANUP',
    'STATUS',
  ];

  static const List<IconData> _commandIcons = [
    Icons.work_outline,
    Icons.hotel_outlined,
    Icons.school_outlined,
    Icons.restaurant,
    Icons.medication_outlined,
    Icons.cleaning_services_outlined,
    Icons.bar_chart_rounded,
  ];

  static const List<String> _foodOptionKeys = ['BACK', 'ONIGIRI', 'BENTO'];

  static const List<IconData> _foodOptionIcons = [
    Icons.arrow_back,
    Icons.rice_bowl,
    Icons.lunch_dining,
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
      if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        if (jobs.isNotEmpty) {
          _selectedJobIndex =
              (_selectedJobIndex - 1 + jobs.length) % jobs.length;
        }
      } else if (_isFoodMenuOpen) {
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
      if (_isJobMenuOpen) {
        final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();
        if (jobs.isNotEmpty) {
          _selectedJobIndex = (_selectedJobIndex + 1) % jobs.length;
        }
      } else if (_isFoodMenuOpen) {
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
    if (tamagotchi == null) return;

    // Block all commands while working
    if (tamagotchi.isWorking) return;

    if (_isJobMenuOpen) {
      final jobs = notifier.getAvailableJobs();
      if (jobs.isNotEmpty) {
        _playActionSound('food_select.wav');
        notifier.startJob(jobs[_selectedJobIndex].id);
        setState(() {
          _isJobMenuOpen = false;
        });
      }
      return;
    }

    if (_isFoodMenuOpen) {
      switch (_selectedFoodMenuIndex) {
        case 0: // BACK
          _playActionSound('food_select.wav');
          setState(() {
            _isFoodMenuOpen = false;
          });
          break;
        case 1: // ONIGIRI
          _playActionSound('feeding.wav');
          notifier.buyOnigiri();
          break;
        case 2: // BENTO
          _playActionSound('feeding.wav');
          notifier.buyBento();
          break;
      }
      return;
    }

    switch (_selectedCommandIndex) {
      case 0: // WORK
        _playActionSound('food_select.wav');
        final jobs = notifier.getAvailableJobs();
        setState(() {
          _isJobMenuOpen = true;
          _selectedJobIndex = 0;
        });
        if (jobs.isEmpty) {
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) setState(() => _isJobMenuOpen = false);
          });
        }
        break;
      case 1: // REST
        if (tamagotchi.isResting) {
          _playActionSound('lights_on.wav');
        } else {
          _playActionSound('lights_off.wav');
        }
        notifier.toggleRest();
        break;
      case 2: // TRAIN
        _playActionSound('playing.mp3');
        notifier.train();
        break;
      case 3: // FOOD
        _playActionSound('food_select.wav');
        setState(() {
          _isFoodMenuOpen = true;
          _selectedFoodMenuIndex = 0;
        });
        break;
      case 4: // HEAL
        _playActionSound('nav.wav');
        notifier.heal();
        break;
      case 5: // CLEAN
        _playActionSound('cleanup.wav');
        notifier.clean();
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
              Text('${_t('HEALTH')}: ${tamagotchi.health.toInt()}%'),
              Text('Condition: ${tamagotchi.isSick ? "SICK" : "HEALTHY"}'),
              Text('${_t('SKILL')}: ${tamagotchi.skill.toStringAsFixed(1)}'),
              Text('${_t('MONEY')}: ¥${tamagotchi.money}'),
              Text('Poop: ${tamagotchi.poopCount}'),
              if (tamagotchi.isWorking)
                Text(
                  'Working: ${getJobById(tamagotchi.currentJobId ?? '')?.nameJp ?? "?"}',
                ),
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

  String? _selectedActionCostLabel() {
    if (_isFoodMenuOpen) {
      switch (_foodOptionKeys[_selectedFoodMenuIndex]) {
        case 'ONIGIRI':
          return '¥${TamagotchiNotifier.costOnigiri}';
        case 'BENTO':
          return '¥${TamagotchiNotifier.costBento}';
        default:
          return null;
      }
    }

    switch (_commandKeys[_selectedCommandIndex]) {
      case 'HEAL':
        return '¥${TamagotchiNotifier.costHeal}';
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

    final activeTitle = _isJobMenuOpen
        ? _t('SELECT_JOB')
        : _isFoodMenuOpen
        ? _t(_foodOptionKeys[_selectedFoodMenuIndex])
        : _t(_commandKeys[_selectedCommandIndex]);
    final selectedActionCost = _selectedActionCostLabel();

    Widget lcdContent;

    if (tamagotchi.isWorking) {
      // Working state LCD
      final lang = ref.watch(settingsProvider).language;
      final job = getJobById(tamagotchi.currentJobId ?? '');
      final remainingMin =
          tamagotchi.workDurationMinutes - tamagotchi.workElapsedMinutes;
      final remainingH = (remainingMin / 60).ceil();

      lcdContent = Stack(
        children: [
          Column(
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
                style: TextStyle(
                  color: lcdTextColor.withAlpha(180),
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: _buildCharacter(tamagotchi),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  '¥${job?.totalWage ?? 0}',
                  style: const TextStyle(
                    color: lcdTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildWorkProgressBar(tamagotchi),
              const SizedBox(height: 16),
            ],
          ),
        ],
      );
    } else if (_isJobMenuOpen) {
      // Job selection LCD
      final lang = ref.watch(settingsProvider).language;
      final jobs = ref.read(tamagotchiProvider.notifier).getAvailableJobs();

      if (jobs.isEmpty) {
        lcdContent = Center(
          child: Text(
            _t('NO_JOBS'),
            style: const TextStyle(
              color: lcdTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      } else {
        final job = jobs[_selectedJobIndex];
        lcdContent = Column(
          children: [
            Container(
              height: 40,
              alignment: Alignment.center,
              child: Text(
                _t('SELECT_JOB'),
                style: const TextStyle(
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
                      style: const TextStyle(
                        color: lcdTextColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      job.description(lang),
                      style: TextStyle(
                        color: lcdTextColor.withAlpha(180),
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _JobInfoChip(
                          icon: Icons.schedule,
                          label: '${job.durationHours}${_t('HOURS')}',
                        ),
                        const SizedBox(width: 12),
                        _JobInfoChip(
                          icon: Icons.payments,
                          label: '¥${job.hourlyWage}${_t('HOURLY')}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (job.isFoodService)
                          const _JobInfoChip(
                            icon: Icons.restaurant,
                            label: 'まかない有',
                          ),
                        if (job.requiredSkill > 0) ...[
                          if (job.isFoodService) const SizedBox(width: 12),
                          _JobInfoChip(
                            icon: Icons.star,
                            label: '${_t('SKILL_REQ')} ${job.requiredSkill}+',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${_t('EARNED')}: ¥${job.totalWage}',
                      style: const TextStyle(
                        color: lcdTextColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(jobs.length, (i) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _selectedJobIndex
                          ? lcdTextColor
                          : lcdTextColor.withAlpha(60),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      }
    } else {
      // Normal LCD content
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
                              style: TextStyle(
                                color: lcdTextColor.withAlpha(204),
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
                      size: 18,
                      color:
                          !_isFoodMenuOpen &&
                              !_isJobMenuOpen &&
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
              const totalWidth = 256.0;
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
                    child: Text('💩', style: TextStyle(fontSize: 24)),
                  ),
                ),
              );
            }),
          if (tamagotchi.isResting)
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
                            label: _t('MONEY'),
                            value: '¥${tamagotchi.money}',
                            valueColor: Colors.amber,
                            valueKey: const Key('money_value'),
                          ),
                        ],
                      ),
                      const Divider(height: 16, color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatIcons(
                            label: _t('SKILL'),
                            value: tamagotchi.skill.floor(),
                            icon: Icons.star,
                            activeColor: Colors.blueAccent,
                          ),
                          _StatIcons(
                            label: _t('STAMINA'),
                            value: tamagotchi.stamina.floor(),
                            icon: Icons.favorite,
                            activeColor: Colors.redAccent,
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
  final Color activeColor;

  const _StatIcons({
    required this.label,
    required this.value,
    required this.icon,
    this.activeColor = Colors.redAccent,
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
          children: List.generate(5, (index) {
            return Icon(
              index < value ? icon : Icons.radio_button_unchecked,
              size: 14,
              color: index < value ? activeColor : Colors.white24,
            );
          }),
        ),
      ],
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
        color: Colors.black.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF28311F)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF28311F),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
