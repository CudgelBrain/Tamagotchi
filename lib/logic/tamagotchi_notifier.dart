import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/tamagotchi.dart';
import '../data/models/job_listing.dart';
import '../data/repositories/tamagotchi_repository.dart';

final tamagotchiRepositoryProvider = Provider((ref) => TamagotchiRepository());

final tamagotchiProvider =
    StateNotifierProvider<TamagotchiNotifier, Tamagotchi?>((ref) {
      final repository = ref.watch(tamagotchiRepositoryProvider);
      return TamagotchiNotifier(repository);
    });

class TamagotchiNotifier extends StateNotifier<Tamagotchi?> {
  final TamagotchiRepository _repository;
  Timer? _gameLoop;

  TamagotchiNotifier(this._repository) : super(null) {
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

    var newState = state!.copyWith(
      lastUpdate: now,
      accumulatedTime: state!.accumulatedTime + gameTimePassed,
    );

    // Passive income: ¥100 per game-hour (Welp referral bonus)
    final totalMoneyProgress = state!.moneyProgress + gameTimePassed;
    final moneyEarned = totalMoneyProgress.inMinutes ~/ 60; // per hour
    if (moneyEarned > 0) {
      newState = newState.copyWith(
        money: newState.money + (moneyEarned * 100),
        moneyProgress: totalMoneyProgress - Duration(hours: moneyEarned),
      );
    } else {
      newState = newState.copyWith(moneyProgress: totalMoneyProgress);
    }

    // Evolution logic: Egg to Baby (5 minutes)
    if (newState.stage == GrowthStage.egg) {
      if (newState.accumulatedTime.inMinutes >= 5) {
        final isRabbit = DateTime.now().millisecond % 2 == 0;
        newState = newState.copyWith(
          stage: GrowthStage.baby,
          type: isRabbit ? CharacterType.rabbit : CharacterType.kid,
          weight: 5,
          stamina: 5.0,
          skill: 1.0,
          health: 100.0,
          money: 500,
        );
      }
    }

    // Decay logic
    final oldSecs = state!.accumulatedTime.inSeconds;
    final newSecs = newState.accumulatedTime.inSeconds;
    final secsDiff = (newSecs - oldSecs).toDouble();

    if (secsDiff > 0) {
      double staminaChange = 0;
      double skillDecay = secsDiff / (4 * 60 * 60) * 0.1; // 0.1 per 4 hours

      if (newState.isWorking) {
        // Working: stamina decays 1.0 per 4 game-hours
        staminaChange = -(secsDiff / (4 * 60 * 60));
        // Track work elapsed time
        final additionalWorkMinutes = (secsDiff / 60).floor();
        newState = newState.copyWith(
          workElapsedMinutes:
              newState.workElapsedMinutes + additionalWorkMinutes,
        );
      } else if (newState.isResting) {
        // Resting: stamina recovers 1.0 per 30 minutes
        staminaChange = secsDiff / (30 * 60);
      } else {
        // Normal: stamina decays 1.0 per 2 hours
        staminaChange = -(secsDiff / (120 * 60));
      }

      newState = newState.copyWith(
        stamina: (newState.stamina + staminaChange).clamp(0.0, 5.0),
        skill: (newState.skill - skillDecay).clamp(0.0, 5.0),
        poopCount: (newState.poopCount + (secsDiff ~/ (120 * 60))).clamp(0, 4),
      );

      // Sickness Logic
      if (newState.poopCount >= 3 && !newState.isSick) {
        newState = newState.copyWith(isSick: true);
      }
      if (newState.stamina == 0.0 && !newState.isSick) {
        double healthDecay =
            secsDiff / (60 * 60) * 10; // 10% per hour if exhausted
        newState = newState.copyWith(
          health: (newState.health - healthDecay).clamp(0.0, 100.0),
        );
        if (newState.health < 50.0) {
          newState = newState.copyWith(isSick: true);
        }
      }

      if (newState.isSick) {
        double healthDecay = secsDiff / (60 * 60) * 20;
        newState = newState.copyWith(
          health: (newState.health - healthDecay).clamp(0.0, 100.0),
        );
      }
    }

    // Job completion check
    if (newState.isWorking &&
        newState.workElapsedMinutes >= newState.workDurationMinutes) {
      newState = _completeJob(newState);
    }

    // Age calculation
    newState = newState.copyWith(age: newState.accumulatedTime.inDays);

    // Update Mood
    newState = _calculateMood(newState);

    // Delayed Death Logic
    if (newState.health <= 0.0) {
      if (newState.healthZeroAt == null) {
        newState = newState.copyWith(healthZeroAt: now);
      } else {
        final timeAtZero = now.difference(newState.healthZeroAt!);
        final gameTimeAtZero = timeAtZero * newState.gameSpeed;
        if (gameTimeAtZero.inHours >= 12) {
          newState = newState.copyWith(stage: GrowthStage.dead);
        }
      }
    } else {
      newState = newState.copyWith(healthZeroAt: null);
    }

    state = newState;
    _repository.saveTamagotchi(state!);
  }

  Tamagotchi _completeJob(Tamagotchi t) {
    final job = getJobById(t.currentJobId ?? '');
    var updated = t.copyWith(
      isWorking: false,
      currentJobId: null,
      workDurationMinutes: 0,
      workElapsedMinutes: 0,
      mood: Mood.happy,
    );
    if (job != null) {
      updated = updated.copyWith(money: updated.money + job.totalWage);
      if (job.isFoodService) {
        updated = updated.copyWith(stamina: 5.0);
      }
      // IT/office jobs give skill bonus
      if (job.id == 'it_engineer' || job.id == 'welp_hq') {
        updated = updated.copyWith(
          skill: (updated.skill + 0.5).clamp(0.0, 5.0),
        );
      }
    }
    return updated;
  }

  Tamagotchi _calculateMood(Tamagotchi t) {
    if (t.stage == GrowthStage.dead) return t;
    if (t.isResting) return t.copyWith(mood: Mood.sleeping);
    if (t.isSick) return t.copyWith(mood: Mood.shocked);
    if (t.stamina < 1.0) return t.copyWith(mood: Mood.crying);
    if (t.skill < 0.5) return t.copyWith(mood: Mood.angry);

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
      stamina: 5.0,
      skill: 1.0,
      health: 100.0,
      weight: 5,
      money: 500,
      accumulatedTime: Duration.zero,
    );
    _repository.saveTamagotchi(state!);
    _startGameLoop();
  }

  // Cost constants
  static const int costOnigiri = 500;
  static const int costBento = 800;
  static const int costHeal = 1000;

  bool _spendMoney(int cost) {
    if (state == null || state!.money < cost) return false;
    state = state!.copyWith(money: state!.money - cost);
    return true;
  }

  void buyOnigiri() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    if (!_spendMoney(costOnigiri)) return;
    state = state!.copyWith(
      stamina: (state!.stamina + 2.0).clamp(0.0, 5.0),
      weight: state!.weight + 1,
    );
    _repository.saveTamagotchi(state!);
  }

  void buyBento() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    if (!_spendMoney(costBento)) return;
    state = state!.copyWith(
      stamina: (state!.stamina + 3.5).clamp(0.0, 5.0),
      weight: state!.weight + 2,
    );
    _repository.saveTamagotchi(state!);
  }

  void train() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    if (state!.stamina < 0.5) return;
    state = state!.copyWith(
      skill: (state!.skill + 1.0).clamp(0.0, 5.0),
      stamina: (state!.stamina - 0.5).clamp(0.0, 5.0),
      weight: (state!.weight - 1).clamp(5, 99),
    );
    _repository.saveTamagotchi(state!);
  }

  void heal() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    if (!_spendMoney(costHeal)) return;
    state = state!.copyWith(
      isSick: false,
      health: (state!.health + 30.0).clamp(0.0, 100.0),
      healthZeroAt: null,
    );
    _repository.saveTamagotchi(state!);
  }

  void clean() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    state = state!.copyWith(poopCount: 0);
    _repository.saveTamagotchi(state!);
  }

  void toggleRest() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    state = state!.copyWith(isResting: !state!.isResting);
    _repository.saveTamagotchi(state!);
  }

  void startJob(String jobId) {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.isWorking) return;
    if (state!.stage == GrowthStage.egg) return;

    final job = getJobById(jobId);
    if (job == null) return;
    if (state!.skill.floor() < job.requiredSkill) return;
    if (state!.stamina < 1.0) return;

    state = state!.copyWith(
      isWorking: true,
      isResting: false,
      currentJobId: jobId,
      workDurationMinutes: job.durationMinutes,
      workElapsedMinutes: 0,
    );
    _repository.saveTamagotchi(state!);
  }

  List<JobListing> getAvailableJobs() {
    if (state == null) return [];
    return welpJobListings
        .where((j) => state!.skill.floor() >= j.requiredSkill)
        .toList();
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }
}
