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
  int get weight =>
      throw _privateConstructorUsedError; // Original care stats (always active)
  double get hunger => throw _privateConstructorUsedError; // 0.0 - 5.0
  double get happiness => throw _privateConstructorUsedError; // 0.0 - 5.0
  double get energy => throw _privateConstructorUsedError; // 0.0 - 5.0
  double get health => throw _privateConstructorUsedError; // 0.0 - 100.0
  int get discipline => throw _privateConstructorUsedError;
  DateTime get birthDate => throw _privateConstructorUsedError;
  DateTime get lastUpdate => throw _privateConstructorUsedError;
  double get gameSpeed => throw _privateConstructorUsedError;
  Duration get accumulatedTime => throw _privateConstructorUsedError;
  bool get isSleeping => throw _privateConstructorUsedError;
  bool get isSick => throw _privateConstructorUsedError;
  int get poopCount => throw _privateConstructorUsedError;
  bool get needsDiscipline => throw _privateConstructorUsedError;
  bool get isLightOff => throw _privateConstructorUsedError;
  DateTime? get healthZeroAt => throw _privateConstructorUsedError;
  int get points => throw _privateConstructorUsedError;
  Duration get pointProgress =>
      throw _privateConstructorUsedError; // Work system fields (active after age 6)
  int get money => throw _privateConstructorUsedError;
  Map<String, double> get skills => throw _privateConstructorUsedError;
  bool get isWorking => throw _privateConstructorUsedError;
  String? get currentJobId => throw _privateConstructorUsedError;
  int get workDurationMinutes => throw _privateConstructorUsedError;
  int get workElapsedMinutes => throw _privateConstructorUsedError;
  bool get diedFromOverwork => throw _privateConstructorUsedError;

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
    double hunger,
    double happiness,
    double energy,
    double health,
    int discipline,
    DateTime birthDate,
    DateTime lastUpdate,
    double gameSpeed,
    Duration accumulatedTime,
    bool isSleeping,
    bool isSick,
    int poopCount,
    bool needsDiscipline,
    bool isLightOff,
    DateTime? healthZeroAt,
    int points,
    Duration pointProgress,
    int money,
    Map<String, double> skills,
    bool isWorking,
    String? currentJobId,
    int workDurationMinutes,
    int workElapsedMinutes,
    bool diedFromOverwork,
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
    Object? hunger = null,
    Object? happiness = null,
    Object? energy = null,
    Object? health = null,
    Object? discipline = null,
    Object? birthDate = null,
    Object? lastUpdate = null,
    Object? gameSpeed = null,
    Object? accumulatedTime = null,
    Object? isSleeping = null,
    Object? isSick = null,
    Object? poopCount = null,
    Object? needsDiscipline = null,
    Object? isLightOff = null,
    Object? healthZeroAt = freezed,
    Object? points = null,
    Object? pointProgress = null,
    Object? money = null,
    Object? skills = null,
    Object? isWorking = null,
    Object? currentJobId = freezed,
    Object? workDurationMinutes = null,
    Object? workElapsedMinutes = null,
    Object? diedFromOverwork = null,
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
            hunger: null == hunger
                ? _value.hunger
                : hunger // ignore: cast_nullable_to_non_nullable
                      as double,
            happiness: null == happiness
                ? _value.happiness
                : happiness // ignore: cast_nullable_to_non_nullable
                      as double,
            energy: null == energy
                ? _value.energy
                : energy // ignore: cast_nullable_to_non_nullable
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
            isSleeping: null == isSleeping
                ? _value.isSleeping
                : isSleeping // ignore: cast_nullable_to_non_nullable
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
            isLightOff: null == isLightOff
                ? _value.isLightOff
                : isLightOff // ignore: cast_nullable_to_non_nullable
                      as bool,
            healthZeroAt: freezed == healthZeroAt
                ? _value.healthZeroAt
                : healthZeroAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            points: null == points
                ? _value.points
                : points // ignore: cast_nullable_to_non_nullable
                      as int,
            pointProgress: null == pointProgress
                ? _value.pointProgress
                : pointProgress // ignore: cast_nullable_to_non_nullable
                      as Duration,
            money: null == money
                ? _value.money
                : money // ignore: cast_nullable_to_non_nullable
                      as int,
            skills: null == skills
                ? _value.skills
                : skills // ignore: cast_nullable_to_non_nullable
                      as Map<String, double>,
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
            diedFromOverwork: null == diedFromOverwork
                ? _value.diedFromOverwork
                : diedFromOverwork // ignore: cast_nullable_to_non_nullable
                      as bool,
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
    double hunger,
    double happiness,
    double energy,
    double health,
    int discipline,
    DateTime birthDate,
    DateTime lastUpdate,
    double gameSpeed,
    Duration accumulatedTime,
    bool isSleeping,
    bool isSick,
    int poopCount,
    bool needsDiscipline,
    bool isLightOff,
    DateTime? healthZeroAt,
    int points,
    Duration pointProgress,
    int money,
    Map<String, double> skills,
    bool isWorking,
    String? currentJobId,
    int workDurationMinutes,
    int workElapsedMinutes,
    bool diedFromOverwork,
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
    Object? hunger = null,
    Object? happiness = null,
    Object? energy = null,
    Object? health = null,
    Object? discipline = null,
    Object? birthDate = null,
    Object? lastUpdate = null,
    Object? gameSpeed = null,
    Object? accumulatedTime = null,
    Object? isSleeping = null,
    Object? isSick = null,
    Object? poopCount = null,
    Object? needsDiscipline = null,
    Object? isLightOff = null,
    Object? healthZeroAt = freezed,
    Object? points = null,
    Object? pointProgress = null,
    Object? money = null,
    Object? skills = null,
    Object? isWorking = null,
    Object? currentJobId = freezed,
    Object? workDurationMinutes = null,
    Object? workElapsedMinutes = null,
    Object? diedFromOverwork = null,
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
        hunger: null == hunger
            ? _value.hunger
            : hunger // ignore: cast_nullable_to_non_nullable
                  as double,
        happiness: null == happiness
            ? _value.happiness
            : happiness // ignore: cast_nullable_to_non_nullable
                  as double,
        energy: null == energy
            ? _value.energy
            : energy // ignore: cast_nullable_to_non_nullable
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
        isSleeping: null == isSleeping
            ? _value.isSleeping
            : isSleeping // ignore: cast_nullable_to_non_nullable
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
        isLightOff: null == isLightOff
            ? _value.isLightOff
            : isLightOff // ignore: cast_nullable_to_non_nullable
                  as bool,
        healthZeroAt: freezed == healthZeroAt
            ? _value.healthZeroAt
            : healthZeroAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        points: null == points
            ? _value.points
            : points // ignore: cast_nullable_to_non_nullable
                  as int,
        pointProgress: null == pointProgress
            ? _value.pointProgress
            : pointProgress // ignore: cast_nullable_to_non_nullable
                  as Duration,
        money: null == money
            ? _value.money
            : money // ignore: cast_nullable_to_non_nullable
                  as int,
        skills: null == skills
            ? _value._skills
            : skills // ignore: cast_nullable_to_non_nullable
                  as Map<String, double>,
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
        diedFromOverwork: null == diedFromOverwork
            ? _value.diedFromOverwork
            : diedFromOverwork // ignore: cast_nullable_to_non_nullable
                  as bool,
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
    this.hunger = 0.0,
    this.happiness = 0.0,
    this.energy = 0.0,
    this.health = 100.0,
    this.discipline = 0,
    required this.birthDate,
    required this.lastUpdate,
    this.gameSpeed = 1.0,
    this.accumulatedTime = Duration.zero,
    this.isSleeping = false,
    this.isSick = false,
    this.poopCount = 0,
    this.needsDiscipline = false,
    this.isLightOff = false,
    this.healthZeroAt,
    this.points = 0,
    this.pointProgress = Duration.zero,
    this.money = 0,
    final Map<String, double> skills = const {},
    this.isWorking = false,
    this.currentJobId,
    this.workDurationMinutes = 0,
    this.workElapsedMinutes = 0,
    this.diedFromOverwork = false,
  }) : _skills = skills;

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
  // Original care stats (always active)
  @override
  @JsonKey()
  final double hunger;
  // 0.0 - 5.0
  @override
  @JsonKey()
  final double happiness;
  // 0.0 - 5.0
  @override
  @JsonKey()
  final double energy;
  // 0.0 - 5.0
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
  final bool isSleeping;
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
  @JsonKey()
  final bool isLightOff;
  @override
  final DateTime? healthZeroAt;
  @override
  @JsonKey()
  final int points;
  @override
  @JsonKey()
  final Duration pointProgress;
  // Work system fields (active after age 6)
  @override
  @JsonKey()
  final int money;
  final Map<String, double> _skills;
  @override
  @JsonKey()
  Map<String, double> get skills {
    if (_skills is EqualUnmodifiableMapView) return _skills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_skills);
  }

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
  @JsonKey()
  final bool diedFromOverwork;

  @override
  String toString() {
    return 'Tamagotchi(id: $id, type: $type, stage: $stage, mood: $mood, age: $age, weight: $weight, hunger: $hunger, happiness: $happiness, energy: $energy, health: $health, discipline: $discipline, birthDate: $birthDate, lastUpdate: $lastUpdate, gameSpeed: $gameSpeed, accumulatedTime: $accumulatedTime, isSleeping: $isSleeping, isSick: $isSick, poopCount: $poopCount, needsDiscipline: $needsDiscipline, isLightOff: $isLightOff, healthZeroAt: $healthZeroAt, points: $points, pointProgress: $pointProgress, money: $money, skills: $skills, isWorking: $isWorking, currentJobId: $currentJobId, workDurationMinutes: $workDurationMinutes, workElapsedMinutes: $workElapsedMinutes, diedFromOverwork: $diedFromOverwork)';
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
            (identical(other.hunger, hunger) || other.hunger == hunger) &&
            (identical(other.happiness, happiness) ||
                other.happiness == happiness) &&
            (identical(other.energy, energy) || other.energy == energy) &&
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
            (identical(other.isSleeping, isSleeping) ||
                other.isSleeping == isSleeping) &&
            (identical(other.isSick, isSick) || other.isSick == isSick) &&
            (identical(other.poopCount, poopCount) ||
                other.poopCount == poopCount) &&
            (identical(other.needsDiscipline, needsDiscipline) ||
                other.needsDiscipline == needsDiscipline) &&
            (identical(other.isLightOff, isLightOff) ||
                other.isLightOff == isLightOff) &&
            (identical(other.healthZeroAt, healthZeroAt) ||
                other.healthZeroAt == healthZeroAt) &&
            (identical(other.points, points) || other.points == points) &&
            (identical(other.pointProgress, pointProgress) ||
                other.pointProgress == pointProgress) &&
            (identical(other.money, money) || other.money == money) &&
            const DeepCollectionEquality().equals(other._skills, _skills) &&
            (identical(other.isWorking, isWorking) ||
                other.isWorking == isWorking) &&
            (identical(other.currentJobId, currentJobId) ||
                other.currentJobId == currentJobId) &&
            (identical(other.workDurationMinutes, workDurationMinutes) ||
                other.workDurationMinutes == workDurationMinutes) &&
            (identical(other.workElapsedMinutes, workElapsedMinutes) ||
                other.workElapsedMinutes == workElapsedMinutes) &&
            (identical(other.diedFromOverwork, diedFromOverwork) ||
                other.diedFromOverwork == diedFromOverwork));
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
    hunger,
    happiness,
    energy,
    health,
    discipline,
    birthDate,
    lastUpdate,
    gameSpeed,
    accumulatedTime,
    isSleeping,
    isSick,
    poopCount,
    needsDiscipline,
    isLightOff,
    healthZeroAt,
    points,
    pointProgress,
    money,
    const DeepCollectionEquality().hash(_skills),
    isWorking,
    currentJobId,
    workDurationMinutes,
    workElapsedMinutes,
    diedFromOverwork,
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
    final double hunger,
    final double happiness,
    final double energy,
    final double health,
    final int discipline,
    required final DateTime birthDate,
    required final DateTime lastUpdate,
    final double gameSpeed,
    final Duration accumulatedTime,
    final bool isSleeping,
    final bool isSick,
    final int poopCount,
    final bool needsDiscipline,
    final bool isLightOff,
    final DateTime? healthZeroAt,
    final int points,
    final Duration pointProgress,
    final int money,
    final Map<String, double> skills,
    final bool isWorking,
    final String? currentJobId,
    final int workDurationMinutes,
    final int workElapsedMinutes,
    final bool diedFromOverwork,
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
  int get weight; // Original care stats (always active)
  @override
  double get hunger; // 0.0 - 5.0
  @override
  double get happiness; // 0.0 - 5.0
  @override
  double get energy; // 0.0 - 5.0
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
  bool get isSleeping;
  @override
  bool get isSick;
  @override
  int get poopCount;
  @override
  bool get needsDiscipline;
  @override
  bool get isLightOff;
  @override
  DateTime? get healthZeroAt;
  @override
  int get points;
  @override
  Duration get pointProgress; // Work system fields (active after age 6)
  @override
  int get money;
  @override
  Map<String, double> get skills;
  @override
  bool get isWorking;
  @override
  String? get currentJobId;
  @override
  int get workDurationMinutes;
  @override
  int get workElapsedMinutes;
  @override
  bool get diedFromOverwork;

  /// Create a copy of Tamagotchi
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TamagotchiImplCopyWith<_$TamagotchiImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
