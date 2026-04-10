// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tamagotchi.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Tamagotchi _$TamagotchiFromJson(Map<String, dynamic> json) {
  return _Tamagotchi.fromJson(json);
}

/// @nodoc
mixin _$Tamagotchi {
  String get id => throw _privateConstructorUsedError;
  CharacterType get type => throw _privateConstructorUsedError;
  GrowthStage get stage => throw _privateConstructorUsedError;
  Mood get mood => throw _privateConstructorUsedError;
  int get age => throw _privateConstructorUsedError;
  int get weight => throw _privateConstructorUsedError;
  double get stamina => throw _privateConstructorUsedError; // 体力 0.0 - 5.0
  double get skill => throw _privateConstructorUsedError; // スキル 0.0 - 5.0
  double get health => throw _privateConstructorUsedError; // 0.0 - 100.0
  int get discipline => throw _privateConstructorUsedError;
  DateTime get birthDate => throw _privateConstructorUsedError;
  DateTime get lastUpdate => throw _privateConstructorUsedError;
  double get gameSpeed => throw _privateConstructorUsedError;
  Duration get accumulatedTime => throw _privateConstructorUsedError;
  bool get isResting => throw _privateConstructorUsedError;
  bool get isSick => throw _privateConstructorUsedError;
  int get poopCount => throw _privateConstructorUsedError;
  bool get needsDiscipline => throw _privateConstructorUsedError;
  DateTime? get healthZeroAt => throw _privateConstructorUsedError;
  int get money => throw _privateConstructorUsedError; // お金 (yen)
  Duration get moneyProgress =>
      throw _privateConstructorUsedError; // Job system fields
  bool get isWorking => throw _privateConstructorUsedError;
  String? get currentJobId => throw _privateConstructorUsedError;
  int get workDurationMinutes => throw _privateConstructorUsedError;
  int get workElapsedMinutes => throw _privateConstructorUsedError;

  /// Serializes this Tamagotchi to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TamagotchiCopyWith<Tamagotchi> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TamagotchiCopyWith<$Res> {
  factory $TamagotchiCopyWith(
    Tamagotchi value,
    $Res Function(Tamagotchi) then,
  ) = _$TamagotchiCopyWithImpl<$Res, Tamagotchi>;
  @useResult
  $Res call({
    String id,
    CharacterType type,
    GrowthStage stage,
    Mood mood,
    int age,
    int weight,
    double stamina,
    double skill,
    double health,
    int discipline,
    DateTime birthDate,
    DateTime lastUpdate,
    double gameSpeed,
    Duration accumulatedTime,
    bool isResting,
    bool isSick,
    int poopCount,
    bool needsDiscipline,
    DateTime? healthZeroAt,
    int money,
    Duration moneyProgress,
    bool isWorking,
    String? currentJobId,
    int workDurationMinutes,
    int workElapsedMinutes,
  });
}

/// @nodoc
class _$TamagotchiCopyWithImpl<$Res, $Val extends Tamagotchi>
    implements $TamagotchiCopyWith<$Res> {
  _$TamagotchiCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? stage = null,
    Object? mood = null,
    Object? age = null,
    Object? weight = null,
    Object? stamina = null,
    Object? skill = null,
    Object? health = null,
    Object? discipline = null,
    Object? birthDate = null,
    Object? lastUpdate = null,
    Object? gameSpeed = null,
    Object? accumulatedTime = null,
    Object? isResting = null,
    Object? isSick = null,
    Object? poopCount = null,
    Object? needsDiscipline = null,
    Object? healthZeroAt = freezed,
    Object? money = null,
    Object? moneyProgress = null,
    Object? isWorking = null,
    Object? currentJobId = freezed,
    Object? workDurationMinutes = null,
    Object? workElapsedMinutes = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as CharacterType,
            stage: null == stage
                ? _value.stage
                : stage // ignore: cast_nullable_to_non_nullable
                      as GrowthStage,
            mood: null == mood
                ? _value.mood
                : mood // ignore: cast_nullable_to_non_nullable
                      as Mood,
            age: null == age
                ? _value.age
                : age // ignore: cast_nullable_to_non_nullable
                      as int,
            weight: null == weight
                ? _value.weight
                : weight // ignore: cast_nullable_to_non_nullable
                      as int,
            stamina: null == stamina
                ? _value.stamina
                : stamina // ignore: cast_nullable_to_non_nullable
                      as double,
            skill: null == skill
                ? _value.skill
                : skill // ignore: cast_nullable_to_non_nullable
                      as double,
            health: null == health
                ? _value.health
                : health // ignore: cast_nullable_to_non_nullable
                      as double,
            discipline: null == discipline
                ? _value.discipline
                : discipline // ignore: cast_nullable_to_non_nullable
                      as int,
            birthDate: null == birthDate
                ? _value.birthDate
                : birthDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            lastUpdate: null == lastUpdate
                ? _value.lastUpdate
                : lastUpdate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            gameSpeed: null == gameSpeed
                ? _value.gameSpeed
                : gameSpeed // ignore: cast_nullable_to_non_nullable
                      as double,
            accumulatedTime: null == accumulatedTime
                ? _value.accumulatedTime
                : accumulatedTime // ignore: cast_nullable_to_non_nullable
                      as Duration,
            isResting: null == isResting
                ? _value.isResting
                : isResting // ignore: cast_nullable_to_non_nullable
                      as bool,
            isSick: null == isSick
                ? _value.isSick
                : isSick // ignore: cast_nullable_to_non_nullable
                      as bool,
            poopCount: null == poopCount
                ? _value.poopCount
                : poopCount // ignore: cast_nullable_to_non_nullable
                      as int,
            needsDiscipline: null == needsDiscipline
                ? _value.needsDiscipline
                : needsDiscipline // ignore: cast_nullable_to_non_nullable
                      as bool,
            healthZeroAt: freezed == healthZeroAt
                ? _value.healthZeroAt
                : healthZeroAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            money: null == money
                ? _value.money
                : money // ignore: cast_nullable_to_non_nullable
                      as int,
            moneyProgress: null == moneyProgress
                ? _value.moneyProgress
                : moneyProgress // ignore: cast_nullable_to_non_nullable
                      as Duration,
            isWorking: null == isWorking
                ? _value.isWorking
                : isWorking // ignore: cast_nullable_to_non_nullable
                      as bool,
            currentJobId: freezed == currentJobId
                ? _value.currentJobId
                : currentJobId // ignore: cast_nullable_to_non_nullable
                      as String?,
            workDurationMinutes: null == workDurationMinutes
                ? _value.workDurationMinutes
                : workDurationMinutes // ignore: cast_nullable_to_non_nullable
                      as int,
            workElapsedMinutes: null == workElapsedMinutes
                ? _value.workElapsedMinutes
                : workElapsedMinutes // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TamagotchiImplCopyWith<$Res>
    implements $TamagotchiCopyWith<$Res> {
  factory _$$TamagotchiImplCopyWith(
    _$TamagotchiImpl value,
    $Res Function(_$TamagotchiImpl) then,
  ) = __$$TamagotchiImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    CharacterType type,
    GrowthStage stage,
    Mood mood,
    int age,
    int weight,
    double stamina,
    double skill,
    double health,
    int discipline,
    DateTime birthDate,
    DateTime lastUpdate,
    double gameSpeed,
    Duration accumulatedTime,
    bool isResting,
    bool isSick,
    int poopCount,
    bool needsDiscipline,
    DateTime? healthZeroAt,
    int money,
    Duration moneyProgress,
    bool isWorking,
    String? currentJobId,
    int workDurationMinutes,
    int workElapsedMinutes,
  });
}

/// @nodoc
class __$$TamagotchiImplCopyWithImpl<$Res>
    extends _$TamagotchiCopyWithImpl<$Res, _$TamagotchiImpl>
    implements _$$TamagotchiImplCopyWith<$Res> {
  __$$TamagotchiImplCopyWithImpl(
    _$TamagotchiImpl _value,
    $Res Function(_$TamagotchiImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? stage = null,
    Object? mood = null,
    Object? age = null,
    Object? weight = null,
    Object? stamina = null,
    Object? skill = null,
    Object? health = null,
    Object? discipline = null,
    Object? birthDate = null,
    Object? lastUpdate = null,
    Object? gameSpeed = null,
    Object? accumulatedTime = null,
    Object? isResting = null,
    Object? isSick = null,
    Object? poopCount = null,
    Object? needsDiscipline = null,
    Object? healthZeroAt = freezed,
    Object? money = null,
    Object? moneyProgress = null,
    Object? isWorking = null,
    Object? currentJobId = freezed,
    Object? workDurationMinutes = null,
    Object? workElapsedMinutes = null,
  }) {
    return _then(
      _$TamagotchiImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as CharacterType,
        stage: null == stage
            ? _value.stage
            : stage // ignore: cast_nullable_to_non_nullable
                  as GrowthStage,
        mood: null == mood
            ? _value.mood
            : mood // ignore: cast_nullable_to_non_nullable
                  as Mood,
        age: null == age
            ? _value.age
            : age // ignore: cast_nullable_to_non_nullable
                  as int,
        weight: null == weight
            ? _value.weight
            : weight // ignore: cast_nullable_to_non_nullable
                  as int,
        stamina: null == stamina
            ? _value.stamina
            : stamina // ignore: cast_nullable_to_non_nullable
                  as double,
        skill: null == skill
            ? _value.skill
            : skill // ignore: cast_nullable_to_non_nullable
                  as double,
        health: null == health
            ? _value.health
            : health // ignore: cast_nullable_to_non_nullable
                  as double,
        discipline: null == discipline
            ? _value.discipline
            : discipline // ignore: cast_nullable_to_non_nullable
                  as int,
        birthDate: null == birthDate
            ? _value.birthDate
            : birthDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastUpdate: null == lastUpdate
            ? _value.lastUpdate
            : lastUpdate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        gameSpeed: null == gameSpeed
            ? _value.gameSpeed
            : gameSpeed // ignore: cast_nullable_to_non_nullable
                  as double,
        accumulatedTime: null == accumulatedTime
            ? _value.accumulatedTime
            : accumulatedTime // ignore: cast_nullable_to_non_nullable
                  as Duration,
        isResting: null == isResting
            ? _value.isResting
            : isResting // ignore: cast_nullable_to_non_nullable
                  as bool,
        isSick: null == isSick
            ? _value.isSick
            : isSick // ignore: cast_nullable_to_non_nullable
                  as bool,
        poopCount: null == poopCount
            ? _value.poopCount
            : poopCount // ignore: cast_nullable_to_non_nullable
                  as int,
        needsDiscipline: null == needsDiscipline
            ? _value.needsDiscipline
            : needsDiscipline // ignore: cast_nullable_to_non_nullable
                  as bool,
        healthZeroAt: freezed == healthZeroAt
            ? _value.healthZeroAt
            : healthZeroAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        money: null == money
            ? _value.money
            : money // ignore: cast_nullable_to_non_nullable
                  as int,
        moneyProgress: null == moneyProgress
            ? _value.moneyProgress
            : moneyProgress // ignore: cast_nullable_to_non_nullable
                  as Duration,
        isWorking: null == isWorking
            ? _value.isWorking
            : isWorking // ignore: cast_nullable_to_non_nullable
                  as bool,
        currentJobId: freezed == currentJobId
            ? _value.currentJobId
            : currentJobId // ignore: cast_nullable_to_non_nullable
                  as String?,
        workDurationMinutes: null == workDurationMinutes
            ? _value.workDurationMinutes
            : workDurationMinutes // ignore: cast_nullable_to_non_nullable
                  as int,
        workElapsedMinutes: null == workElapsedMinutes
            ? _value.workElapsedMinutes
            : workElapsedMinutes // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TamagotchiImpl implements _Tamagotchi {
  const _$TamagotchiImpl({
    required this.id,
    this.type = CharacterType.egg,
    this.stage = GrowthStage.egg,
    this.mood = Mood.normal,
    this.age = 0,
    this.weight = 5,
    this.stamina = 0.0,
    this.skill = 0.0,
    this.health = 100.0,
    this.discipline = 0,
    required this.birthDate,
    required this.lastUpdate,
    this.gameSpeed = 1.0,
    this.accumulatedTime = Duration.zero,
    this.isResting = false,
    this.isSick = false,
    this.poopCount = 0,
    this.needsDiscipline = false,
    this.healthZeroAt,
    this.money = 0,
    this.moneyProgress = Duration.zero,
    this.isWorking = false,
    this.currentJobId,
    this.workDurationMinutes = 0,
    this.workElapsedMinutes = 0,
  });

  factory _$TamagotchiImpl.fromJson(Map<String, dynamic> json) =>
      _$$TamagotchiImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey()
  final CharacterType type;
  @override
  @JsonKey()
  final GrowthStage stage;
  @override
  @JsonKey()
  final Mood mood;
  @override
  @JsonKey()
  final int age;
  @override
  @JsonKey()
  final int weight;
  @override
  @JsonKey()
  final double stamina;
  // 体力 0.0 - 5.0
  @override
  @JsonKey()
  final double skill;
  // スキル 0.0 - 5.0
  @override
  @JsonKey()
  final double health;
  // 0.0 - 100.0
  @override
  @JsonKey()
  final int discipline;
  @override
  final DateTime birthDate;
  @override
  final DateTime lastUpdate;
  @override
  @JsonKey()
  final double gameSpeed;
  @override
  @JsonKey()
  final Duration accumulatedTime;
  @override
  @JsonKey()
  final bool isResting;
  @override
  @JsonKey()
  final bool isSick;
  @override
  @JsonKey()
  final int poopCount;
  @override
  @JsonKey()
  final bool needsDiscipline;
  @override
  final DateTime? healthZeroAt;
  @override
  @JsonKey()
  final int money;
  // お金 (yen)
  @override
  @JsonKey()
  final Duration moneyProgress;
  // Job system fields
  @override
  @JsonKey()
  final bool isWorking;
  @override
  final String? currentJobId;
  @override
  @JsonKey()
  final int workDurationMinutes;
  @override
  @JsonKey()
  final int workElapsedMinutes;

  @override
  String toString() {
    return 'Tamagotchi(id: $id, type: $type, stage: $stage, mood: $mood, age: $age, weight: $weight, stamina: $stamina, skill: $skill, health: $health, discipline: $discipline, birthDate: $birthDate, lastUpdate: $lastUpdate, gameSpeed: $gameSpeed, accumulatedTime: $accumulatedTime, isResting: $isResting, isSick: $isSick, poopCount: $poopCount, needsDiscipline: $needsDiscipline, healthZeroAt: $healthZeroAt, money: $money, moneyProgress: $moneyProgress, isWorking: $isWorking, currentJobId: $currentJobId, workDurationMinutes: $workDurationMinutes, workElapsedMinutes: $workElapsedMinutes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TamagotchiImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.stage, stage) || other.stage == stage) &&
            (identical(other.mood, mood) || other.mood == mood) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.weight, weight) || other.weight == weight) &&
            (identical(other.stamina, stamina) || other.stamina == stamina) &&
            (identical(other.skill, skill) || other.skill == skill) &&
            (identical(other.health, health) || other.health == health) &&
            (identical(other.discipline, discipline) ||
                other.discipline == discipline) &&
            (identical(other.birthDate, birthDate) ||
                other.birthDate == birthDate) &&
            (identical(other.lastUpdate, lastUpdate) ||
                other.lastUpdate == lastUpdate) &&
            (identical(other.gameSpeed, gameSpeed) ||
                other.gameSpeed == gameSpeed) &&
            (identical(other.accumulatedTime, accumulatedTime) ||
                other.accumulatedTime == accumulatedTime) &&
            (identical(other.isResting, isResting) ||
                other.isResting == isResting) &&
            (identical(other.isSick, isSick) || other.isSick == isSick) &&
            (identical(other.poopCount, poopCount) ||
                other.poopCount == poopCount) &&
            (identical(other.needsDiscipline, needsDiscipline) ||
                other.needsDiscipline == needsDiscipline) &&
            (identical(other.healthZeroAt, healthZeroAt) ||
                other.healthZeroAt == healthZeroAt) &&
            (identical(other.money, money) || other.money == money) &&
            (identical(other.moneyProgress, moneyProgress) ||
                other.moneyProgress == moneyProgress) &&
            (identical(other.isWorking, isWorking) ||
                other.isWorking == isWorking) &&
            (identical(other.currentJobId, currentJobId) ||
                other.currentJobId == currentJobId) &&
            (identical(other.workDurationMinutes, workDurationMinutes) ||
                other.workDurationMinutes == workDurationMinutes) &&
            (identical(other.workElapsedMinutes, workElapsedMinutes) ||
                other.workElapsedMinutes == workElapsedMinutes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    type,
    stage,
    mood,
    age,
    weight,
    stamina,
    skill,
    health,
    discipline,
    birthDate,
    lastUpdate,
    gameSpeed,
    accumulatedTime,
    isResting,
    isSick,
    poopCount,
    needsDiscipline,
    healthZeroAt,
    money,
    moneyProgress,
    isWorking,
    currentJobId,
    workDurationMinutes,
    workElapsedMinutes,
  ]);

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TamagotchiImplCopyWith<_$TamagotchiImpl> get copyWith =>
      __$$TamagotchiImplCopyWithImpl<_$TamagotchiImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TamagotchiImplToJson(this);
  }
}

abstract class _Tamagotchi implements Tamagotchi {
  const factory _Tamagotchi({
    required final String id,
    final CharacterType type,
    final GrowthStage stage,
    final Mood mood,
    final int age,
    final int weight,
    final double stamina,
    final double skill,
    final double health,
    final int discipline,
    required final DateTime birthDate,
    required final DateTime lastUpdate,
    final double gameSpeed,
    final Duration accumulatedTime,
    final bool isResting,
    final bool isSick,
    final int poopCount,
    final bool needsDiscipline,
    final DateTime? healthZeroAt,
    final int money,
    final Duration moneyProgress,
    final bool isWorking,
    final String? currentJobId,
    final int workDurationMinutes,
    final int workElapsedMinutes,
  }) = _$TamagotchiImpl;

  factory _Tamagotchi.fromJson(Map<String, dynamic> json) =
      _$TamagotchiImpl.fromJson;

  @override
  String get id;
  @override
  CharacterType get type;
  @override
  GrowthStage get stage;
  @override
  Mood get mood;
  @override
  int get age;
  @override
  int get weight;
  @override
  double get stamina; // 体力 0.0 - 5.0
  @override
  double get skill; // スキル 0.0 - 5.0
  @override
  double get health; // 0.0 - 100.0
  @override
  int get discipline;
  @override
  DateTime get birthDate;
  @override
  DateTime get lastUpdate;
  @override
  double get gameSpeed;
  @override
  Duration get accumulatedTime;
  @override
  bool get isResting;
  @override
  bool get isSick;
  @override
  int get poopCount;
  @override
  bool get needsDiscipline;
  @override
  DateTime? get healthZeroAt;
  @override
  int get money; // お金 (yen)
  @override
  Duration get moneyProgress; // Job system fields
  @override
  bool get isWorking;
  @override
  String? get currentJobId;
  @override
  int get workDurationMinutes;
  @override
  int get workElapsedMinutes;

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TamagotchiImplCopyWith<_$TamagotchiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
