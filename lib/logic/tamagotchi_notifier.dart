import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/tamagotchi.dart';
import '../data/models/job_listing.dart';
import '../data/models/skill_direction.dart';
import '../data/repositories/tamagotchi_repository.dart';
import 'settings_notifier.dart';

final tamagotchiRepositoryProvider = Provider((ref) => TamagotchiRepository());

final tamagotchiProvider =
    StateNotifierProvider<TamagotchiNotifier, Tamagotchi?>((ref) {
      final repository = ref.watch(tamagotchiRepositoryProvider);
      return TamagotchiNotifier(repository, ref);
    });

class TamagotchiNotifier extends StateNotifier<Tamagotchi?> {
  final TamagotchiRepository _repository;
  final Ref _ref;
  Timer? _gameLoop;

  TamagotchiNotifier(this._repository, this._ref) : super(null) {
    _init();
  }

  Future<void> _init() async {
    final tamagotchi = await _repository.loadTamagotchi();
    if (tamagotchi != null) {
      state = tamagotchi;
      _fastForward();
    }
    _startGameLoop();
  }

  void _startGameLoop() {
    _gameLoop?.cancel();
    _gameLoop = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });
  }

  // Age calculation: 50% faster before age 6
  // Normal: 1440 min (1 day) = 1 year
  // Fast (pre-6): 960 min (2/3 day) = 1 year
  static const int _fastMinPerYear = 960;
  static const int _normalMinPerYear = 1440;

  static int calculateAge(Duration accumulatedTime) {
    final minutes = accumulatedTime.inMinutes;
    final fastPhaseTotal = 6 * _fastMinPerYear; // 5760 min for ages 0-5
    if (minutes < fastPhaseTotal) {
      return minutes ~/ _fastMinPerYear;
    }
    final remaining = minutes - fastPhaseTotal;
    return 6 + (remaining ~/ _normalMinPerYear);
  }

  void _tick() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    final now = DateTime.now();
    _updateStateWithTime(now);
  }

  void _updateStateWithTime(DateTime now) {
    if (state == null || state!.stage == GrowthStage.dead) return;

    final lastUpdate = state!.lastUpdate;
    final diff = now.difference(lastUpdate);
    if (diff.inSeconds < 1) return;

    final gameTimePassed = diff * state!.gameSpeed;

    var s = state!.copyWith(
      lastUpdate: now,
      accumulatedTime: state!.accumulatedTime + gameTimePassed,
    );

    // Evolution: Egg → Baby at 5 game-minutes
    if (s.stage == GrowthStage.egg) {
      if (s.accumulatedTime.inMinutes >= 5) {
        final prefType = _ref.read(settingsProvider).preferredCharacterType;
        CharacterType nextType;

        if (prefType == 'kid') {
          nextType = CharacterType.kid;
        } else if (prefType == 'rabbit') {
          nextType = CharacterType.rabbit;
        } else if (prefType == 'gecko') {
          nextType = CharacterType.gecko;
        } else if (prefType == 'sloth') {
          nextType = CharacterType.sloth;
        } else {
          final rand = math.Random().nextInt(4);
          if (rand == 0) {
            nextType = CharacterType.rabbit;
          } else if (rand == 1) {
            nextType = CharacterType.kid;
          } else if (rand == 2) {
            nextType = CharacterType.gecko;
          } else {
            nextType = CharacterType.sloth;
          }
        }

        s = s.copyWith(
          stage: GrowthStage.baby,
          type: nextType,
          weight: 5,
          hunger: 5.0,
          happiness: 5.0,
          energy: 5.0,
          health: 100.0,
        );
      }
    }

    // Decay logic
    final oldSecs = state!.accumulatedTime.inSeconds;
    final newSecs = s.accumulatedTime.inSeconds;
    final dt = (newSecs - oldSecs).toDouble();

    if (dt > 0) {
      if (s.isWorking) {
        // === WORKING STATE ===
        // Hunger decays slower (1.0 per 4h) and CANNOT cause death
        double hungerDecay = dt / (4 * 60 * 60);
        s = s.copyWith(hunger: (s.hunger - hungerDecay).clamp(0.0, 5.0));

        // Overwork: health slowly decays (5% per game-hour)
        double overworkDecay = dt / (60 * 60) * 5;
        s = s.copyWith(health: (s.health - overworkDecay).clamp(0.0, 100.0));

        // Poop still accumulates
        s = s.copyWith(
          poopCount: (s.poopCount + (dt ~/ (120 * 60))).clamp(0, 4),
        );

        // Track work elapsed time
        final additionalWorkMin = (dt / 60).floor();
        s = s.copyWith(
          workElapsedMinutes: s.workElapsedMinutes + additionalWorkMin,
        );
      } else {
        // === NORMAL STATE ===
        double hungerDecay = dt / (120 * 60); // 1.0 per 2h
        double happinessDecay = dt / (180 * 60); // 1.0 per 3h
        double energyChange;

        if (s.isLightOff) {
          energyChange = dt / (30 * 60); // recover 1.0 per 30min
        } else {
          energyChange = -(dt / (120 * 60)); // deplete 1.0 per 2h
        }

        s = s.copyWith(
          hunger: (s.hunger - hungerDecay).clamp(0.0, 5.0),
          happiness: (s.happiness - happinessDecay).clamp(0.0, 5.0),
          energy: (s.energy + energyChange).clamp(0.0, 5.0),
          poopCount: (s.poopCount + (dt ~/ (120 * 60))).clamp(0, 4),
        );

        // Sickness from poop
        if (s.poopCount >= 3 && !s.isSick) {
          s = s.copyWith(isSick: true);
        }

        // Health decay from hunger (only when NOT working)
        if (s.hunger == 0.0 && !s.isSick) {
          double healthDecay = dt / (60 * 60) * 10; // 10%/h
          s = s.copyWith(health: (s.health - healthDecay).clamp(0.0, 100.0));
          if (s.health < 50.0) {
            s = s.copyWith(isSick: true);
          }
        }

        // Sickness → rapid health decay
        if (s.isSick) {
          double healthDecay = dt / (60 * 60) * 20; // 20%/h
          s = s.copyWith(health: (s.health - healthDecay).clamp(0.0, 100.0));
        }
      }
    }

    // Job completion check
    if (s.isWorking && s.workElapsedMinutes >= s.workDurationMinutes) {
      s = _completeJob(s);
    }

    // Age calculation (accelerated pre-6)
    final oldAge = s.age;
    final newAge = calculateAge(s.accumulatedTime);
    s = s.copyWith(age: newAge);

    // Give 1000 yen headstart when reaching age 6 for the first time
    if (oldAge < 6 && newAge >= 6) {
      s = s.copyWith(money: s.money + 1000);
    }

    // Mood
    s = _calculateMood(s);

    // Death logic
    if (s.health <= 0.0) {
      if (s.healthZeroAt == null) {
        s = s.copyWith(healthZeroAt: now);
      } else {
        final timeAtZero = now.difference(s.healthZeroAt!);
        final gameTimeAtZero = timeAtZero * s.gameSpeed;
        if (s.isWorking) {
          // 過労死: instant death if health reaches 0 while working
          s = s.copyWith(
            stage: GrowthStage.dead,
            diedFromOverwork: true,
            isWorking: false,
            currentJobId: null,
          );
        } else if (gameTimeAtZero.inHours >= 12) {
          s = s.copyWith(stage: GrowthStage.dead);
        }
      }
    } else {
      s = s.copyWith(healthZeroAt: null);
    }

    state = s;
    _repository.saveTamagotchi(state!);
  }

  Tamagotchi _completeJob(Tamagotchi t) {
    final job = getJobById(t.currentJobId ?? '');
    var u = t.copyWith(
      isWorking: false,
      currentJobId: null,
      workDurationMinutes: 0,
      workElapsedMinutes: 0,
      mood: Mood.happy,
    );
    if (job != null) {
      u = u.copyWith(money: u.money + job.totalWage);
      // Food-service jobs restore hunger
      if (job.isFoodService) {
        u = u.copyWith(hunger: 5.0);
      }
      // Skill bonus: +0.3 in the job's category
      final newSkills = Map<String, double>.from(u.skills);
      final currentLvl = newSkills[job.skillCategory] ?? 0.0;
      newSkills[job.skillCategory] = (currentLvl + 0.3).clamp(0.0, 5.0);
      u = u.copyWith(skills: newSkills);
    }
    return u;
  }

  Tamagotchi _calculateMood(Tamagotchi t) {
    if (t.stage == GrowthStage.dead) return t;
    if (t.isLightOff) return t.copyWith(mood: Mood.sleeping);
    if (t.isWorking) return t.copyWith(mood: Mood.normal);
    if (t.isSick) return t.copyWith(mood: Mood.sick);
    if (t.hunger < 1.0) return t.copyWith(mood: Mood.crying);
    if (t.happiness < 1.0) return t.copyWith(mood: Mood.angry);
    return t.copyWith(mood: Mood.normal);
  }

  void _fastForward() {
    if (state == null) return;
    _updateStateWithTime(DateTime.now());
  }

  void setGameSpeed(double speed) {
    if (state == null) return;
    state = state!.copyWith(gameSpeed: speed);
    _repository.saveTamagotchi(state!);
  }

  void resetGame() {
    final now = DateTime.now();
    state = Tamagotchi(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      birthDate: now,
      lastUpdate: now,
      hunger: 5.0,
      happiness: 5.0,
      energy: 5.0,
      health: 100.0,
      weight: 5,
      accumulatedTime: Duration.zero,
    );
    _repository.saveTamagotchi(state!);
    _startGameLoop();
  }

  // ─── Original care actions (always available) ───

  static const int costFeedRice = 600;
  static const int costFeedSnack = 400;
  static const int costPlay = 200;
  static const int costClean = 400;
  static const int costHeal = 1000;
  static const int costTrain = 2000;

  bool _spendMoney(int cost) {
    if (state == null) return false;
    if (state!.age < 6) return true; // Free before age 6
    if (state!.money < cost) return false;
    state = state!.copyWith(money: state!.money - cost);
    return true;
  }

  bool feedRice() {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (!_spendMoney(costFeedRice)) return false;
    state = state!.copyWith(
      hunger: (state!.hunger + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy + 0.5).clamp(0.0, 5.0),
      weight: state!.weight + 1,
    );
    _repository.saveTamagotchi(state!);
    return true;
  }

  bool feedSnack() {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (!_spendMoney(costFeedSnack)) return false;
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy + 0.2).clamp(0.0, 5.0),
      weight: state!.weight + 2,
    );
    _repository.saveTamagotchi(state!);
    return true;
  }

  bool play() {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (state!.energy < 0.5) return false;
    if (!_spendMoney(costPlay)) return false;
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy - 0.5).clamp(0.0, 5.0),
      weight: (state!.weight - 1).clamp(5, 99),
    );
    _repository.saveTamagotchi(state!);
    return true;
  }

  bool clean() {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (!_spendMoney(costClean)) return false;
    state = state!.copyWith(poopCount: 0);
    _repository.saveTamagotchi(state!);
    return true;
  }

  bool heal() {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (!_spendMoney(costHeal)) return false;
    state = state!.copyWith(
      isSick: false,
      health: (state!.health + 30.0).clamp(0.0, 100.0),
      healthZeroAt: null,
    );
    _repository.saveTamagotchi(state!);
    return true;
  }

  void toggleLight() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    state = state!.copyWith(isLightOff: !state!.isLightOff);
    _repository.saveTamagotchi(state!);
  }

  // ─── Work system (age 6+) ───

  bool startJob(String jobId) {
    if (state == null || state!.stage == GrowthStage.dead) return false;
    if (state!.isWorking) return false;
    if (state!.stage == GrowthStage.egg) return false;
    if (state!.age < 6) return false;

    final job = getJobById(jobId);
    if (job == null) return false;
    final playerSkill = (state!.skills[job.skillCategory] ?? 0.0).floor();
    if (playerSkill < job.requiredSkillLevel) return false;
    if (state!.hunger < 1.0) return false; // too hungry to work

    state = state!.copyWith(
      isWorking: true,
      isLightOff: false,
      currentJobId: jobId,
      workDurationMinutes: job.durationMinutes,
      workElapsedMinutes: 0,
    );
    _repository.saveTamagotchi(state!);
    return true;
  }

  List<JobListing> getAvailableJobs() {
    if (state == null) return [];
    return getJobsForAge(state!.age, state!.skills);
  }

  // ─── Training system (age 6+) ───

  int train(String directionId) {
    if (state == null || state!.stage == GrowthStage.dead) return 0;
    if (state!.isWorking) return 0;
    if (state!.age < 6) return 0;
    if (state!.energy < 0.5) return 0;
    if (!_spendMoney(costTrain)) return 0;

    final direction = getDirectionById(directionId);
    if (direction == null) return 0;
    if (state!.age < direction.requiredAge) return 0;

    final newSkills = Map<String, double>.from(state!.skills);
    final current = newSkills[directionId] ?? 0.0;
    final oldLevel = current.floor();
    final newSkillValue = (current + 0.5).clamp(0.0, 5.0);
    newSkills[directionId] = newSkillValue;
    final newLevel = newSkillValue.floor();

    state = state!.copyWith(
      skills: newSkills,
      energy: (state!.energy - 0.5).clamp(0.0, 5.0),
      happiness: (state!.happiness + 0.3).clamp(0.0, 5.0),
      weight: (state!.weight - 1).clamp(5, 99),
    );
    _repository.saveTamagotchi(state!);

    return newLevel > oldLevel ? 2 : 1;
  }

  List<SkillDirection> getAvailableTraining() {
    if (state == null) return [];
    return getAvailableDirections(state!.age);
  }

  // ─── Cheat: add 1 year of age ───

  void addAge() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.stage == GrowthStage.egg) return;
    // Add enough time for 1 year at current age
    final currentAge = state!.age;
    Duration addTime;
    if (currentAge < 6) {
      addTime = const Duration(minutes: _fastMinPerYear);
    } else {
      addTime = const Duration(minutes: _normalMinPerYear);
    }
    final oldAge = state!.age;
    final newAge = calculateAge(state!.accumulatedTime + addTime);

    var newState = state!.copyWith(
      accumulatedTime: state!.accumulatedTime + addTime,
      age: newAge,
    );

    // Give 1000 yen headstart when reaching age 6 for the first time
    if (oldAge < 6 && newAge >= 6) {
      newState = newState.copyWith(money: newState.money + 1000);
    }

    state = newState;
    _repository.saveTamagotchi(state!);
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }
}
