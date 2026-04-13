import 'package:freezed_annotation/freezed_annotation.dart';

part 'tamagotchi.freezed.dart';
part 'tamagotchi.g.dart';

enum GrowthStage { egg, baby, child, teen, adult, secret, dead }

enum CharacterType {
  egg,
  babytchi,
  marutchi,
  mametchi,
  kuchipatchi,
  ginjirotchi,
  maskutchi,
  tarakotchi,
  nyorotchi,
  oyajitchi,
  rabbit,
  kid,
  gecko,
  sloth,
}

enum Mood { normal, angry, crying, shocked, sleeping, happy, sick }

@freezed
class Tamagotchi with _$Tamagotchi {
  const factory Tamagotchi({
    required String id,
    @Default(CharacterType.egg) CharacterType type,
    @Default(GrowthStage.egg) GrowthStage stage,
    @Default(Mood.normal) Mood mood,
    @Default(0) int age,
    @Default(5) int weight,
    // Original care stats (always active)
    @Default(0.0) double hunger, // 0.0 - 5.0
    @Default(0.0) double happiness, // 0.0 - 5.0
    @Default(0.0) double energy, // 0.0 - 5.0
    @Default(100.0) double health, // 0.0 - 100.0
    @Default(0) int discipline,
    required DateTime birthDate,
    required DateTime lastUpdate,
    @Default(1.0) double gameSpeed,
    @Default(Duration.zero) Duration accumulatedTime,
    @Default(false) bool isSleeping,
    @Default(false) bool isSick,
    @Default(0) int poopCount,
    @Default(false) bool needsDiscipline,
    @Default(false) bool isLightOff,
    DateTime? healthZeroAt,
    @Default(0) int points,
    @Default(Duration.zero) Duration pointProgress,
    // Work system fields (active after age 6)
    @Default(0) int money,
    @Default({}) Map<String, double> skills,
    @Default(false) bool isWorking,
    String? currentJobId,
    @Default(0) int workDurationMinutes,
    @Default(0) int workElapsedMinutes,
    @Default(false) bool diedFromOverwork,
  }) = _Tamagotchi;

  factory Tamagotchi.fromJson(Map<String, dynamic> json) =>
      _$TamagotchiFromJson(json);
}
