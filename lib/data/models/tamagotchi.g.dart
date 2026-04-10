// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tamagotchi.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TamagotchiImpl _$$TamagotchiImplFromJson(Map<String, dynamic> json) =>
    _$TamagotchiImpl(
      id: json['id'] as String,
      type:
          $enumDecodeNullable(_$CharacterTypeEnumMap, json['type']) ??
          CharacterType.egg,
      stage:
          $enumDecodeNullable(_$GrowthStageEnumMap, json['stage']) ??
          GrowthStage.egg,
      mood: $enumDecodeNullable(_$MoodEnumMap, json['mood']) ?? Mood.normal,
      age: (json['age'] as num?)?.toInt() ?? 0,
      weight: (json['weight'] as num?)?.toInt() ?? 5,
      stamina: (json['stamina'] as num?)?.toDouble() ?? 0.0,
      skill: (json['skill'] as num?)?.toDouble() ?? 0.0,
      health: (json['health'] as num?)?.toDouble() ?? 100.0,
      discipline: (json['discipline'] as num?)?.toInt() ?? 0,
      birthDate: DateTime.parse(json['birthDate'] as String),
      lastUpdate: DateTime.parse(json['lastUpdate'] as String),
      gameSpeed: (json['gameSpeed'] as num?)?.toDouble() ?? 1.0,
      accumulatedTime: json['accumulatedTime'] == null
          ? Duration.zero
          : Duration(microseconds: (json['accumulatedTime'] as num).toInt()),
      isResting: json['isResting'] as bool? ?? false,
      isSick: json['isSick'] as bool? ?? false,
      poopCount: (json['poopCount'] as num?)?.toInt() ?? 0,
      needsDiscipline: json['needsDiscipline'] as bool? ?? false,
      healthZeroAt: json['healthZeroAt'] == null
          ? null
          : DateTime.parse(json['healthZeroAt'] as String),
      money: (json['money'] as num?)?.toInt() ?? 0,
      moneyProgress: json['moneyProgress'] == null
          ? Duration.zero
          : Duration(microseconds: (json['moneyProgress'] as num).toInt()),
      isWorking: json['isWorking'] as bool? ?? false,
      currentJobId: json['currentJobId'] as String?,
      workDurationMinutes: (json['workDurationMinutes'] as num?)?.toInt() ?? 0,
      workElapsedMinutes: (json['workElapsedMinutes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$TamagotchiImplToJson(_$TamagotchiImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$CharacterTypeEnumMap[instance.type]!,
      'stage': _$GrowthStageEnumMap[instance.stage]!,
      'mood': _$MoodEnumMap[instance.mood]!,
      'age': instance.age,
      'weight': instance.weight,
      'stamina': instance.stamina,
      'skill': instance.skill,
      'health': instance.health,
      'discipline': instance.discipline,
      'birthDate': instance.birthDate.toIso8601String(),
      'lastUpdate': instance.lastUpdate.toIso8601String(),
      'gameSpeed': instance.gameSpeed,
      'accumulatedTime': instance.accumulatedTime.inMicroseconds,
      'isResting': instance.isResting,
      'isSick': instance.isSick,
      'poopCount': instance.poopCount,
      'needsDiscipline': instance.needsDiscipline,
      'healthZeroAt': instance.healthZeroAt?.toIso8601String(),
      'money': instance.money,
      'moneyProgress': instance.moneyProgress.inMicroseconds,
      'isWorking': instance.isWorking,
      'currentJobId': instance.currentJobId,
      'workDurationMinutes': instance.workDurationMinutes,
      'workElapsedMinutes': instance.workElapsedMinutes,
    };

const _$CharacterTypeEnumMap = {
  CharacterType.egg: 'egg',
  CharacterType.babytchi: 'babytchi',
  CharacterType.marutchi: 'marutchi',
  CharacterType.mametchi: 'mametchi',
  CharacterType.kuchipatchi: 'kuchipatchi',
  CharacterType.ginjirotchi: 'ginjirotchi',
  CharacterType.maskutchi: 'maskutchi',
  CharacterType.tarakotchi: 'tarakotchi',
  CharacterType.nyorotchi: 'nyorotchi',
  CharacterType.oyajitchi: 'oyajitchi',
  CharacterType.rabbit: 'rabbit',
  CharacterType.kid: 'kid',
};

const _$GrowthStageEnumMap = {
  GrowthStage.egg: 'egg',
  GrowthStage.baby: 'baby',
  GrowthStage.child: 'child',
  GrowthStage.teen: 'teen',
  GrowthStage.adult: 'adult',
  GrowthStage.secret: 'secret',
  GrowthStage.dead: 'dead',
};

const _$MoodEnumMap = {
  Mood.normal: 'normal',
  Mood.angry: 'angry',
  Mood.crying: 'crying',
  Mood.shocked: 'shocked',
  Mood.sleeping: 'sleeping',
  Mood.happy: 'happy',
};
