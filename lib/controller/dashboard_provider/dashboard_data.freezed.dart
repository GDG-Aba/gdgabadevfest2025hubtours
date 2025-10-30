// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

DashboardData _$DashboardDataFromJson(Map<String, dynamic> json) {
  return _DashboardData.fromJson(json);
}

/// @nodoc
mixin _$DashboardData {
  String get wallet => throw _privateConstructorUsedError;
  String get cashback => throw _privateConstructorUsedError;
  List<Transaction> get transactions => throw _privateConstructorUsedError;

  /// Serializes this DashboardData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardDataCopyWith<DashboardData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardDataCopyWith<$Res> {
  factory $DashboardDataCopyWith(
    DashboardData value,
    $Res Function(DashboardData) then,
  ) = _$DashboardDataCopyWithImpl<$Res, DashboardData>;
  @useResult
  $Res call({String wallet, String cashback, List<Transaction> transactions});
}

/// @nodoc
class _$DashboardDataCopyWithImpl<$Res, $Val extends DashboardData>
    implements $DashboardDataCopyWith<$Res> {
  _$DashboardDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wallet = null,
    Object? cashback = null,
    Object? transactions = null,
  }) {
    return _then(
      _value.copyWith(
            wallet:
                null == wallet
                    ? _value.wallet
                    : wallet // ignore: cast_nullable_to_non_nullable
                        as String,
            cashback:
                null == cashback
                    ? _value.cashback
                    : cashback // ignore: cast_nullable_to_non_nullable
                        as String,
            transactions:
                null == transactions
                    ? _value.transactions
                    : transactions // ignore: cast_nullable_to_non_nullable
                        as List<Transaction>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DashboardDataImplCopyWith<$Res>
    implements $DashboardDataCopyWith<$Res> {
  factory _$$DashboardDataImplCopyWith(
    _$DashboardDataImpl value,
    $Res Function(_$DashboardDataImpl) then,
  ) = __$$DashboardDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String wallet, String cashback, List<Transaction> transactions});
}

/// @nodoc
class __$$DashboardDataImplCopyWithImpl<$Res>
    extends _$DashboardDataCopyWithImpl<$Res, _$DashboardDataImpl>
    implements _$$DashboardDataImplCopyWith<$Res> {
  __$$DashboardDataImplCopyWithImpl(
    _$DashboardDataImpl _value,
    $Res Function(_$DashboardDataImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DashboardData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wallet = null,
    Object? cashback = null,
    Object? transactions = null,
  }) {
    return _then(
      _$DashboardDataImpl(
        wallet:
            null == wallet
                ? _value.wallet
                : wallet // ignore: cast_nullable_to_non_nullable
                    as String,
        cashback:
            null == cashback
                ? _value.cashback
                : cashback // ignore: cast_nullable_to_non_nullable
                    as String,
        transactions:
            null == transactions
                ? _value._transactions
                : transactions // ignore: cast_nullable_to_non_nullable
                    as List<Transaction>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardDataImpl implements _DashboardData {
  const _$DashboardDataImpl({
    required this.wallet,
    required this.cashback,
    required final List<Transaction> transactions,
  }) : _transactions = transactions;

  factory _$DashboardDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardDataImplFromJson(json);

  @override
  final String wallet;
  @override
  final String cashback;
  final List<Transaction> _transactions;
  @override
  List<Transaction> get transactions {
    if (_transactions is EqualUnmodifiableListView) return _transactions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transactions);
  }

  @override
  String toString() {
    return 'DashboardData(wallet: $wallet, cashback: $cashback, transactions: $transactions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardDataImpl &&
            (identical(other.wallet, wallet) || other.wallet == wallet) &&
            (identical(other.cashback, cashback) ||
                other.cashback == cashback) &&
            const DeepCollectionEquality().equals(
              other._transactions,
              _transactions,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    wallet,
    cashback,
    const DeepCollectionEquality().hash(_transactions),
  );

  /// Create a copy of DashboardData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardDataImplCopyWith<_$DashboardDataImpl> get copyWith =>
      __$$DashboardDataImplCopyWithImpl<_$DashboardDataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardDataImplToJson(this);
  }
}

abstract class _DashboardData implements DashboardData {
  const factory _DashboardData({
    required final String wallet,
    required final String cashback,
    required final List<Transaction> transactions,
  }) = _$DashboardDataImpl;

  factory _DashboardData.fromJson(Map<String, dynamic> json) =
      _$DashboardDataImpl.fromJson;

  @override
  String get wallet;
  @override
  String get cashback;
  @override
  List<Transaction> get transactions;

  /// Create a copy of DashboardData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardDataImplCopyWith<_$DashboardDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Transaction _$TransactionFromJson(Map<String, dynamic> json) {
  return _Transaction.fromJson(json);
}

/// @nodoc
mixin _$Transaction {
  String get tId => throw _privateConstructorUsedError;
  String get sId => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get transref => throw _privateConstructorUsedError;
  String get servicename => throw _privateConstructorUsedError;
  String get servicedesc => throw _privateConstructorUsedError;
  String get amount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String get oldbal => throw _privateConstructorUsedError;
  String get newbal => throw _privateConstructorUsedError;
  String? get token => throw _privateConstructorUsedError;
  String get date => throw _privateConstructorUsedError;
  String? get api_response => throw _privateConstructorUsedError;

  /// Serializes this Transaction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TransactionCopyWith<Transaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionCopyWith<$Res> {
  factory $TransactionCopyWith(
    Transaction value,
    $Res Function(Transaction) then,
  ) = _$TransactionCopyWithImpl<$Res, Transaction>;
  @useResult
  $Res call({
    String tId,
    String sId,
    String email,
    String transref,
    String servicename,
    String servicedesc,
    String amount,
    String status,
    String oldbal,
    String newbal,
    String? token,
    String date,
    String? api_response,
  });
}

/// @nodoc
class _$TransactionCopyWithImpl<$Res, $Val extends Transaction>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tId = null,
    Object? sId = null,
    Object? email = null,
    Object? transref = null,
    Object? servicename = null,
    Object? servicedesc = null,
    Object? amount = null,
    Object? status = null,
    Object? oldbal = null,
    Object? newbal = null,
    Object? token = freezed,
    Object? date = null,
    Object? api_response = freezed,
  }) {
    return _then(
      _value.copyWith(
            tId:
                null == tId
                    ? _value.tId
                    : tId // ignore: cast_nullable_to_non_nullable
                        as String,
            sId:
                null == sId
                    ? _value.sId
                    : sId // ignore: cast_nullable_to_non_nullable
                        as String,
            email:
                null == email
                    ? _value.email
                    : email // ignore: cast_nullable_to_non_nullable
                        as String,
            transref:
                null == transref
                    ? _value.transref
                    : transref // ignore: cast_nullable_to_non_nullable
                        as String,
            servicename:
                null == servicename
                    ? _value.servicename
                    : servicename // ignore: cast_nullable_to_non_nullable
                        as String,
            servicedesc:
                null == servicedesc
                    ? _value.servicedesc
                    : servicedesc // ignore: cast_nullable_to_non_nullable
                        as String,
            amount:
                null == amount
                    ? _value.amount
                    : amount // ignore: cast_nullable_to_non_nullable
                        as String,
            status:
                null == status
                    ? _value.status
                    : status // ignore: cast_nullable_to_non_nullable
                        as String,
            oldbal:
                null == oldbal
                    ? _value.oldbal
                    : oldbal // ignore: cast_nullable_to_non_nullable
                        as String,
            newbal:
                null == newbal
                    ? _value.newbal
                    : newbal // ignore: cast_nullable_to_non_nullable
                        as String,
            token:
                freezed == token
                    ? _value.token
                    : token // ignore: cast_nullable_to_non_nullable
                        as String?,
            date:
                null == date
                    ? _value.date
                    : date // ignore: cast_nullable_to_non_nullable
                        as String,
            api_response:
                freezed == api_response
                    ? _value.api_response
                    : api_response // ignore: cast_nullable_to_non_nullable
                        as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TransactionImplCopyWith<$Res>
    implements $TransactionCopyWith<$Res> {
  factory _$$TransactionImplCopyWith(
    _$TransactionImpl value,
    $Res Function(_$TransactionImpl) then,
  ) = __$$TransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String tId,
    String sId,
    String email,
    String transref,
    String servicename,
    String servicedesc,
    String amount,
    String status,
    String oldbal,
    String newbal,
    String? token,
    String date,
    String? api_response,
  });
}

/// @nodoc
class __$$TransactionImplCopyWithImpl<$Res>
    extends _$TransactionCopyWithImpl<$Res, _$TransactionImpl>
    implements _$$TransactionImplCopyWith<$Res> {
  __$$TransactionImplCopyWithImpl(
    _$TransactionImpl _value,
    $Res Function(_$TransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tId = null,
    Object? sId = null,
    Object? email = null,
    Object? transref = null,
    Object? servicename = null,
    Object? servicedesc = null,
    Object? amount = null,
    Object? status = null,
    Object? oldbal = null,
    Object? newbal = null,
    Object? token = freezed,
    Object? date = null,
    Object? api_response = freezed,
  }) {
    return _then(
      _$TransactionImpl(
        tId:
            null == tId
                ? _value.tId
                : tId // ignore: cast_nullable_to_non_nullable
                    as String,
        sId:
            null == sId
                ? _value.sId
                : sId // ignore: cast_nullable_to_non_nullable
                    as String,
        email:
            null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                    as String,
        transref:
            null == transref
                ? _value.transref
                : transref // ignore: cast_nullable_to_non_nullable
                    as String,
        servicename:
            null == servicename
                ? _value.servicename
                : servicename // ignore: cast_nullable_to_non_nullable
                    as String,
        servicedesc:
            null == servicedesc
                ? _value.servicedesc
                : servicedesc // ignore: cast_nullable_to_non_nullable
                    as String,
        amount:
            null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                    as String,
        status:
            null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                    as String,
        oldbal:
            null == oldbal
                ? _value.oldbal
                : oldbal // ignore: cast_nullable_to_non_nullable
                    as String,
        newbal:
            null == newbal
                ? _value.newbal
                : newbal // ignore: cast_nullable_to_non_nullable
                    as String,
        token:
            freezed == token
                ? _value.token
                : token // ignore: cast_nullable_to_non_nullable
                    as String?,
        date:
            null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                    as String,
        api_response:
            freezed == api_response
                ? _value.api_response
                : api_response // ignore: cast_nullable_to_non_nullable
                    as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TransactionImpl implements _Transaction {
  const _$TransactionImpl({
    required this.tId,
    required this.sId,
    required this.email,
    required this.transref,
    required this.servicename,
    required this.servicedesc,
    required this.amount,
    required this.status,
    required this.oldbal,
    required this.newbal,
    this.token,
    required this.date,
    this.api_response,
  });

  factory _$TransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionImplFromJson(json);

  @override
  final String tId;
  @override
  final String sId;
  @override
  final String email;
  @override
  final String transref;
  @override
  final String servicename;
  @override
  final String servicedesc;
  @override
  final String amount;
  @override
  final String status;
  @override
  final String oldbal;
  @override
  final String newbal;
  @override
  final String? token;
  @override
  final String date;
  @override
  final String? api_response;

  @override
  String toString() {
    return 'Transaction(tId: $tId, sId: $sId, email: $email, transref: $transref, servicename: $servicename, servicedesc: $servicedesc, amount: $amount, status: $status, oldbal: $oldbal, newbal: $newbal, token: $token, date: $date, api_response: $api_response)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionImpl &&
            (identical(other.tId, tId) || other.tId == tId) &&
            (identical(other.sId, sId) || other.sId == sId) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.transref, transref) ||
                other.transref == transref) &&
            (identical(other.servicename, servicename) ||
                other.servicename == servicename) &&
            (identical(other.servicedesc, servicedesc) ||
                other.servicedesc == servicedesc) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.oldbal, oldbal) || other.oldbal == oldbal) &&
            (identical(other.newbal, newbal) || other.newbal == newbal) &&
            (identical(other.token, token) || other.token == token) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.api_response, api_response) ||
                other.api_response == api_response));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    tId,
    sId,
    email,
    transref,
    servicename,
    servicedesc,
    amount,
    status,
    oldbal,
    newbal,
    token,
    date,
    api_response,
  );

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      __$$TransactionImplCopyWithImpl<_$TransactionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionImplToJson(this);
  }
}

abstract class _Transaction implements Transaction {
  const factory _Transaction({
    required final String tId,
    required final String sId,
    required final String email,
    required final String transref,
    required final String servicename,
    required final String servicedesc,
    required final String amount,
    required final String status,
    required final String oldbal,
    required final String newbal,
    final String? token,
    required final String date,
    final String? api_response,
  }) = _$TransactionImpl;

  factory _Transaction.fromJson(Map<String, dynamic> json) =
      _$TransactionImpl.fromJson;

  @override
  String get tId;
  @override
  String get sId;
  @override
  String get email;
  @override
  String get transref;
  @override
  String get servicename;
  @override
  String get servicedesc;
  @override
  String get amount;
  @override
  String get status;
  @override
  String get oldbal;
  @override
  String get newbal;
  @override
  String? get token;
  @override
  String get date;
  @override
  String? get api_response;

  /// Create a copy of Transaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
