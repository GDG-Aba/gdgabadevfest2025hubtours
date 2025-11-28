// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'network_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

NetworkModel _$NetworkModelFromJson(Map<String, dynamic> json) {
  return _NetworkModel.fromJson(json);
}

/// @nodoc
mixin _$NetworkModel {
  int get id => throw _privateConstructorUsedError;
  String get network => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String get airtime => throw _privateConstructorUsedError;
  String get data => throw _privateConstructorUsedError;
  String get prefix => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this NetworkModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NetworkModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NetworkModelCopyWith<NetworkModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NetworkModelCopyWith<$Res> {
  factory $NetworkModelCopyWith(
    NetworkModel value,
    $Res Function(NetworkModel) then,
  ) = _$NetworkModelCopyWithImpl<$Res, NetworkModel>;
  @useResult
  $Res call({
    int id,
    String network,
    String status,
    String airtime,
    String data,
    String prefix,
    @JsonKey(name: 'created_at') String createdAt,
    @JsonKey(name: 'updated_at') String updatedAt,
  });
}

/// @nodoc
class _$NetworkModelCopyWithImpl<$Res, $Val extends NetworkModel>
    implements $NetworkModelCopyWith<$Res> {
  _$NetworkModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NetworkModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? network = null,
    Object? status = null,
    Object? airtime = null,
    Object? data = null,
    Object? prefix = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as int,
            network:
                null == network
                    ? _value.network
                    : network // ignore: cast_nullable_to_non_nullable
                        as String,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            airtime:
                null == airtime
                    ? _value.airtime
                    : airtime // ignore: cast_nullable_to_non_nullable
                        as String,
            data:
                null == data
                    ? _value.data
                    : data // ignore: cast_nullable_to_non_nullable
                        as String,
            prefix:
                null == prefix
                    ? _value.prefix
                    : prefix // ignore: cast_nullable_to_non_nullable
                        as String,
            createdAt:
                null == createdAt
                    ? _value.createdAt
                    : createdAt // ignore: cast_nullable_to_non_nullable
                        as String,
            updatedAt:
                null == updatedAt
                    ? _value.updatedAt
                    : updatedAt // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NetworkModelImplCopyWith<$Res>
    implements $NetworkModelCopyWith<$Res> {
  factory _$$NetworkModelImplCopyWith(
    _$NetworkModelImpl value,
    $Res Function(_$NetworkModelImpl) then,
  ) = __$$NetworkModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    String network,
    String status,
    String airtime,
    String data,
    String prefix,
    @JsonKey(name: 'created_at') String createdAt,
    @JsonKey(name: 'updated_at') String updatedAt,
  });
}

/// @nodoc
class __$$NetworkModelImplCopyWithImpl<$Res>
    extends _$NetworkModelCopyWithImpl<$Res, _$NetworkModelImpl>
    implements _$$NetworkModelImplCopyWith<$Res> {
  __$$NetworkModelImplCopyWithImpl(
    _$NetworkModelImpl _value,
    $Res Function(_$NetworkModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NetworkModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? network = null,
    Object? status = null,
    Object? airtime = null,
    Object? data = null,
    Object? prefix = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$NetworkModelImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as int,
        network:
            null == network
                ? _value.network
                : network // ignore: cast_nullable_to_non_nullable
                    as String,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        airtime:
            null == airtime
                ? _value.airtime
                : airtime // ignore: cast_nullable_to_non_nullable
                    as String,
        data:
            null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                    as String,
        prefix:
            null == prefix
                ? _value.prefix
                : prefix // ignore: cast_nullable_to_non_nullable
                    as String,
        createdAt:
            null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                    as String,
        updatedAt:
            null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NetworkModelImpl implements _NetworkModel {
  const _$NetworkModelImpl({
    required this.id,
    required this.network,
    required this.status,
    required this.airtime,
    required this.data,
    required this.prefix,
    @JsonKey(name: 'created_at') required this.createdAt,
    @JsonKey(name: 'updated_at') required this.updatedAt,
  });

  factory _$NetworkModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$NetworkModelImplFromJson(json);

  @override
  final int id;
  @override
  final String network;
  @override
  final String status;
  @override
  final String airtime;
  @override
  final String data;
  @override
  final String prefix;
  @override
  @JsonKey(name: 'created_at')
  final String createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  @override
  String toString() {
    return 'NetworkModel(id: $id, network: $network, status: $status, airtime: $airtime, data: $data, prefix: $prefix, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetworkModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.network, network) || other.network == network) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.airtime, airtime) || other.airtime == airtime) &&
            (identical(other.data, data) || other.data == data) &&
            (identical(other.prefix, prefix) || other.prefix == prefix) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    network,
    status,
    airtime,
    data,
    prefix,
    createdAt,
    updatedAt,
  );

  /// Create a copy of NetworkModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NetworkModelImplCopyWith<_$NetworkModelImpl> get copyWith =>
      __$$NetworkModelImplCopyWithImpl<_$NetworkModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NetworkModelImplToJson(this);
  }
}

abstract class _NetworkModel implements NetworkModel {
  const factory _NetworkModel({
    required final int id,
    required final String network,
    required final String status,
    required final String airtime,
    required final String data,
    required final String prefix,
    @JsonKey(name: 'created_at') required final String createdAt,
    @JsonKey(name: 'updated_at') required final String updatedAt,
  }) = _$NetworkModelImpl;

  factory _NetworkModel.fromJson(Map<String, dynamic> json) =
      _$NetworkModelImpl.fromJson;

  @override
  int get id;
  @override
  String get network;
  @override
  String get status;
  @override
  String get airtime;
  @override
  String get data;
  @override
  String get prefix;
  @override
  @JsonKey(name: 'created_at')
  String get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  String get updatedAt;

  /// Create a copy of NetworkModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NetworkModelImplCopyWith<_$NetworkModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
