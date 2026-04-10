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
}

enum Mood { normal, angry, crying, shocked, sleeping, happy }

@freezed
class Tamagotchi with _$Tamagotchi {
  const factory Tamagotchi({
    required String id,
    @Default(CharacterType.egg) CharacterType type,
    @Default(GrowthStage.egg) GrowthStage stage,
    @Default(Mood.normal) Mood mood,
    @Default(0) int age,
    @Default(5) int weight,
    @Default(0.0) double stamina, // 体力 0.0 - 5.0
    @Default(0.0) double skill, // スキル 0.0 - 5.0
    @Default(100.0) double health, // 0.0 - 100.0
    @Default(0) int discipline,
    required DateTime birthDate,
    required DateTime lastUpdate,
    @Default(1.0) double gameSpeed,
    @Default(Duration.zero) Duration accumulatedTime,
    @Default(false) bool isResting,
    @Default(false) bool isSick,
    @Default(0) int poopCount,
    @Default(false) bool needsDiscipline,
    DateTime? healthZeroAt,
    @Default(0) int money, // お金 (yen)
    @Default(Duration.zero) Duration moneyProgress,
    // Job system fields
    @Default(false) bool isWorking,
    String? currentJobId,
    @Default(0) int workDurationMinutes,
    @Default(0) int workElapsedMinutes,
  }) = _Tamagotchi;

  factory Tamagotchi.fromJson(Map<String, dynamic> json) =>
      _$TamagotchiFromJson(json);
}
