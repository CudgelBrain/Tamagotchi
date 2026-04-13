import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/tamagotchi.dart';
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

    final totalPointProgress = state!.pointProgress + gameTimePassed;
    final pointsEarned = totalPointProgress.inMinutes;
    newState = newState.copyWith(
      points: newState.points + pointsEarned,
      pointProgress: totalPointProgress - Duration(minutes: pointsEarned),
    );

    // Evolution logic: Egg to Baby (5 minutes)
    if (newState.stage == GrowthStage.egg) {
      if (newState.accumulatedTime.inMinutes >= 5) {
        final rand = DateTime.now().millisecond % 4;
        CharacterType nextType;
        if (rand == 0) {
          nextType = CharacterType.rabbit;
        } else if (rand == 1) {
          nextType = CharacterType.kid;
        } else if (rand == 2) {
          nextType = CharacterType.gecko;
        } else {
          nextType = CharacterType.sloth;
        }
        newState = newState.copyWith(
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
    final newSecs = newState.accumulatedTime.inSeconds;
    final secsDiff = (newSecs - oldSecs).toDouble();

    if (secsDiff > 0) {
      double hungerDecay = secsDiff / (120 * 60); // 1.0 per 2 hours
      double happinessDecay = secsDiff / (180 * 60); // 1.0 per 3 hours
      double energyChange = 0;

      if (newState.isLightOff) {
        energyChange = secsDiff / (30 * 60); // 1.0 per 30 mins regen
      } else {
        energyChange = -(secsDiff / (120 * 60)); // 1.0 per 2 hours depletion
      }

      newState = newState.copyWith(
        hunger: (newState.hunger - hungerDecay).clamp(0.0, 5.0),
        happiness: (newState.happiness - happinessDecay).clamp(0.0, 5.0),
        energy: (newState.energy + energyChange).clamp(0.0, 5.0),
        poopCount: (newState.poopCount + (secsDiff ~/ (120 * 60))).clamp(0, 4),
      );

      // Sickness Logic
      if (newState.poopCount >= 3 && !newState.isSick) {
        newState = newState.copyWith(isSick: true);
      }
      if (newState.hunger == 0.0 && !newState.isSick) {
        double healthDecay =
            secsDiff / (60 * 60) * 10; // 10% per hour if hungry
        newState = newState.copyWith(
          health: (newState.health - healthDecay).clamp(0.0, 100.0),
        );
        if (newState.health < 50.0) {
          newState = newState.copyWith(isSick: true);
        }
      }

      // If sick, health decays rapidly
      if (newState.isSick) {
        double healthDecay = secsDiff / (60 * 60) * 20; // 20% per hour if sick
        newState = newState.copyWith(
          health: (newState.health - healthDecay).clamp(0.0, 100.0),
        );
      }
    }

    // Age calculation
    newState = newState.copyWith(age: newState.accumulatedTime.inDays);

    // Update Mood
    newState = _calculateMood(newState);

    // Delayed Death Logic
    if (newState.health <= 0.0) {
      if (newState.healthZeroAt == null) {
        // Just reached 0% health, start the 12-hour timer
        newState = newState.copyWith(healthZeroAt: now);
      } else {
        // Already at 0%, check if 12 game hours have passed
        final timeAtZero = now.difference(newState.healthZeroAt!);
        final gameTimeAtZero = timeAtZero * newState.gameSpeed;
        if (gameTimeAtZero.inHours >= 12) {
          newState = newState.copyWith(stage: GrowthStage.dead);
        }
      }
    } else {
      // Health is above 0, reset the timer
      newState = newState.copyWith(healthZeroAt: null);
    }

    state = newState;
    _repository.saveTamagotchi(state!);
  }

  Tamagotchi _calculateMood(Tamagotchi t) {
    if (t.stage == GrowthStage.dead) return t;
    if (t.isLightOff) return t.copyWith(mood: Mood.sleeping);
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

  static const int costFeedRice = 3;
  static const int costFeedSnack = 2;
  static const int costPlay = 1;
  static const int costClean = 2;
  static const int costHeal = 5;

  bool _spendPoints(int cost) {
    if (state == null || state!.points < cost) return false;
    state = state!.copyWith(points: state!.points - cost);
    return true;
  }

  void feedRice() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (!_spendPoints(costFeedRice)) return;
    state = state!.copyWith(
      hunger: (state!.hunger + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy + 0.5).clamp(0.0, 5.0),
      weight: state!.weight + 1,
    );
    _repository.saveTamagotchi(state!);
  }

  void feedSnack() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (!_spendPoints(costFeedSnack)) return;
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy + 0.2).clamp(0.0, 5.0),
      weight: state!.weight + 2,
    );
    _repository.saveTamagotchi(state!);
  }

  void play() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.energy < 0.5) return;
    if (!_spendPoints(costPlay)) return;
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 5.0),
      energy: (state!.energy - 0.5).clamp(0.0, 5.0),
      weight: (state!.weight - 1).clamp(5, 99),
    );
    _repository.saveTamagotchi(state!);
  }

  void clean() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (!_spendPoints(costClean)) return;
    state = state!.copyWith(poopCount: 0);
    _repository.saveTamagotchi(state!);
  }

  void heal() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (!_spendPoints(costHeal)) return;
    state = state!.copyWith(
      isSick: false,
      health: (state!.health + 30.0).clamp(0.0, 100.0),
      healthZeroAt: null,
    );
    _repository.saveTamagotchi(state!);
  }

  void scold() {}

  void toggleLight() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    state = state!.copyWith(isLightOff: !state!.isLightOff);
    _repository.saveTamagotchi(state!);
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }
}
