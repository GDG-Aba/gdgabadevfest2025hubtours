// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'referral_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ReferralData _$ReferralDataFromJson(Map<String, dynamic> json) {
  return _ReferralData.fromJson(json);
}

/// @nodoc
mixin _$ReferralData {
  int get referralCode => throw _privateConstructorUsedError;
  String get bonus => throw _privateConstructorUsedError;
  int get referralCount => throw _privateConstructorUsedError;
  List<dynamic> get referralList => throw _privateConstructorUsedError;

  /// Serializes this ReferralData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReferralData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReferralDataCopyWith<ReferralData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReferralDataCopyWith<$Res> {
  factory $ReferralDataCopyWith(
    ReferralData value,
    $Res Function(ReferralData) then,
  ) = _$ReferralDataCopyWithImpl<$Res, ReferralData>;
  @useResult
  $Res call({
    int referralCode,
    String bonus,
    int referralCount,
    List<dynamic> referralList,
  });
}

/// @nodoc
class _$ReferralDataCopyWithImpl<$Res, $Val extends ReferralData>
    implements $ReferralDataCopyWith<$Res> {
  _$ReferralDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReferralData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? referralCode = null,
    Object? bonus = null,
    Object? referralCount = null,
    Object? referralList = null,
  }) {
    return _then(
      _value.copyWith(
            referralCode:
                null == referralCode
                    ? _value.referralCode
                    : referralCode // ignore: cast_nullable_to_non_nullable
                        as int,
            bonus:
                null == bonus
                    ? _value.bonus
                    : bonus // ignore: cast_nullable_to_non_nullable
                        as String,
            referralCount:
                null == referralCount
                    ? _value.referralCount
                    : referralCount // ignore: cast_nullable_to_non_nullable
                        as int,
            referralList:
                null == referralList
                    ? _value.referralList
                    : referralList // ignore: cast_nullable_to_non_nullable
                        as List<dynamic>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReferralDataImplCopyWith<$Res>
    implements $ReferralDataCopyWith<$Res> {
  factory _$$ReferralDataImplCopyWith(
    _$ReferralDataImpl value,
    $Res Function(_$ReferralDataImpl) then,
  ) = __$$ReferralDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int referralCode,
    String bonus,
    int referralCount,
    List<dynamic> referralList,
  });
}

/// @nodoc
class __$$ReferralDataImplCopyWithImpl<$Res>
    extends _$ReferralDataCopyWithImpl<$Res, _$ReferralDataImpl>
    implements _$$ReferralDataImplCopyWith<$Res> {
  __$$ReferralDataImplCopyWithImpl(
    _$ReferralDataImpl _value,
    $Res Function(_$ReferralDataImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ReferralData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? referralCode = null,
    Object? bonus = null,
    Object? referralCount = null,
    Object? referralList = null,
  }) {
    return _then(
      _$ReferralDataImpl(
        referralCode:
            null == referralCode
                ? _value.referralCode
                : referralCode // ignore: cast_nullable_to_non_nullable
                    as int,
        bonus:
            null == bonus
                ? _value.bonus
                : bonus // ignore: cast_nullable_to_non_nullable
                    as String,
        referralCount:
            null == referralCount
                ? _value.referralCount
                : referralCount // ignore: cast_nullable_to_non_nullable
                    as int,
        referralList:
            null == referralList
                ? _value._referralList
                : referralList // ignore: cast_nullable_to_non_nullable
                    as List<dynamic>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ReferralDataImpl implements _ReferralData {
  const _$ReferralDataImpl({
    required this.referralCode,
    required this.bonus,
    required this.referralCount,
    required final List<dynamic> referralList,
  }) : _referralList = referralList;

  factory _$ReferralDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReferralDataImplFromJson(json);

  @override
  final int referralCode;
  @override
  final String bonus;
  @override
  final int referralCount;
  final List<dynamic> _referralList;
  @override
  List<dynamic> get referralList {
    if (_referralList is EqualUnmodifiableListView) return _referralList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_referralList);
  }

  @override
  String toString() {
    return 'ReferralData(referralCode: $referralCode, bonus: $bonus, referralCount: $referralCount, referralList: $referralList)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReferralDataImpl &&
            (identical(other.referralCode, referralCode) ||
                other.referralCode == referralCode) &&
            (identical(other.bonus, bonus) || other.bonus == bonus) &&
            (identical(other.referralCount, referralCount) ||
                other.referralCount == referralCount) &&
            const DeepCollectionEquality().equals(
              other._referralList,
              _referralList,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    referralCode,
    bonus,
    referralCount,
    const DeepCollectionEquality().hash(_referralList),
  );

  /// Create a copy of ReferralData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReferralDataImplCopyWith<_$ReferralDataImpl> get copyWith =>
      __$$ReferralDataImplCopyWithImpl<_$ReferralDataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReferralDataImplToJson(this);
  }
}

abstract class _ReferralData implements ReferralData {
  const factory _ReferralData({
    required final int referralCode,
    required final String bonus,
    required final int referralCount,
    required final List<dynamic> referralList,
  }) = _$ReferralDataImpl;

  factory _ReferralData.fromJson(Map<String, dynamic> json) =
      _$ReferralDataImpl.fromJson;

  @override
  int get referralCode;
  @override
  String get bonus;
  @override
  int get referralCount;
  @override
  List<dynamic> get referralList;

  /// Create a copy of ReferralData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReferralDataImplCopyWith<_$ReferralDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
