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

    // Game duration since last update (considering speed)
    final gameTimePassed = diff * state!.gameSpeed;

    var newState = state!.copyWith(
      lastUpdate: now,
      accumulatedTime: state!.accumulatedTime + gameTimePassed,
    );

    // Evolution logic: Egg to Baby (5 minutes)
    if (newState.stage == GrowthStage.egg) {
      if (newState.accumulatedTime.inMinutes >= 5) {
        // Randomly branch into rabbit or kid
        final isRabbit = DateTime.now().millisecond % 2 == 0;
        newState = newState.copyWith(
          stage: GrowthStage.baby,
          type: isRabbit ? CharacterType.rabbit : CharacterType.kid,
          weight: 5,
          hunger: 4.0,
          happiness: 4.0,
          energy: 4.0,
        );
      }
    }

    // Decay logic
    final oldSecs = state!.accumulatedTime.inSeconds;
    final newSecs = newState.accumulatedTime.inSeconds;
    final secsDiff = (newSecs - oldSecs).toDouble();

    if (secsDiff > 0) {
      // 1.0 unit per n game hours
      // n = 1 unit = 3600 seconds (1 hour)
      double hungerDecay = secsDiff / (30 * 60); // 1.0 per 30 mins
      double happinessDecay = secsDiff / (60 * 60); // 1.0 per hour
      double energyChange = 0;

      if (newState.isLightOff) {
        energyChange = secsDiff / (30 * 60); // 1.0 per 30 mins regen
      } else {
        energyChange = -(secsDiff / (120 * 60)); // 1.0 per 2 hours depletion
      }

      if (hungerDecay > 0 || happinessDecay > 0 || energyChange != 0) {
        newState = newState.copyWith(
          hunger: (newState.hunger - hungerDecay).clamp(0.0, 4.0),
          happiness: (newState.happiness - happinessDecay).clamp(0.0, 4.0),
          energy: (newState.energy + energyChange).clamp(0.0, 4.0),
          poopCount: (newState.poopCount + (secsDiff ~/ (120 * 60))).clamp(0, 4),
        );
      }
    }

    // Age calculation: 24 game hours = 1 year
    newState = newState.copyWith(age: newState.accumulatedTime.inDays);

    // Update Mood based on stats
    newState = _calculateMood(newState);

    // Death logic: if left at 0 for 12 game hours
    if (newState.hunger == 0.0 && newState.happiness == 0.0) {
      final oldHours = state!.accumulatedTime.inHours;
      final newHours = newState.accumulatedTime.inHours;
      if (newHours - oldHours >= 12) {
         newState = newState.copyWith(stage: GrowthStage.dead);
      }
    }

    state = newState;
    _repository.saveTamagotchi(state!);
  }

  Tamagotchi _calculateMood(Tamagotchi t) {
    if (t.stage == GrowthStage.dead) return t;
    if (t.isLightOff) return t.copyWith(mood: Mood.sleeping);
    if (t.isSick) return t.copyWith(mood: Mood.shocked);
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
      hunger: 4.0,
      happiness: 4.0,
      energy: 4.0,
      weight: 5,
      accumulatedTime: Duration.zero,
    );
    _repository.saveTamagotchi(state!);
    _startGameLoop();
  }

  void feedRice() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    state = state!.copyWith(
      hunger: (state!.hunger + 1.0).clamp(0.0, 4.0),
      energy: (state!.energy + 0.5).clamp(0.0, 4.0), // Fraction energy increase
      weight: state!.weight + 1,
    );
    _repository.saveTamagotchi(state!);
  }

  void feedSnack() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 4.0),
      energy: (state!.energy + 0.2).clamp(0.0, 4.0), // Small energy increase
      weight: state!.weight + 2,
    );
    _repository.saveTamagotchi(state!);
  }

  void play() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.energy < 0.5) return; // Too tired to play
    
    state = state!.copyWith(
      happiness: (state!.happiness + 1.0).clamp(0.0, 4.0),
      energy: (state!.energy - 0.5).clamp(0.0, 4.0), // Fraction energy depletion
      weight: (state!.weight - 1).clamp(5, 99),
    );
    _repository.saveTamagotchi(state!);
  }

  void clean() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    state = state!.copyWith(poopCount: 0);
    _repository.saveTamagotchi(state!);
  }

  void heal() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    state = state!.copyWith(isSick: false);
    _repository.saveTamagotchi(state!);
  }

  void scold() {
    if (state == null || state!.stage == GrowthStage.dead) return;
    if (state!.needsDiscipline) {
      state = state!.copyWith(
        discipline: (state!.discipline + 25).clamp(0, 100),
        needsDiscipline: false,
      );
    }
    _repository.saveTamagotchi(state!);
  }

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
