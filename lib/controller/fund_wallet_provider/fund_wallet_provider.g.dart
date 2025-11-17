// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_wallet_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$accountDetailsNotifierHash() =>
    r'5188529a880aa140d3850eaee4ac1c90b21e221b';

/// See also [AccountDetailsNotifier].
@ProviderFor(AccountDetailsNotifier)
final accountDetailsNotifierProvider = AutoDisposeAsyncNotifierProvider<
  AccountDetailsNotifier,
  AccountDetailsModel
>.internal(
  AccountDetailsNotifier.new,
  name: r'accountDetailsNotifierProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$accountDetailsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AccountDetailsNotifier =
    AutoDisposeAsyncNotifier<AccountDetailsModel>;
String _$dynamicAccountNotifierHash() =>
    r'1fe8867af8b8769e113517cc3005de0d44e8118c';

/// See also [DynamicAccountNotifier].
@ProviderFor(DynamicAccountNotifier)
final dynamicAccountNotifierProvider = AutoDisposeAsyncNotifierProvider<
  DynamicAccountNotifier,
  DynamicAccountModel?
>.internal(
  DynamicAccountNotifier.new,
  name: r'dynamicAccountNotifierProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$dynamicAccountNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DynamicAccountNotifier =
    AutoDisposeAsyncNotifier<DynamicAccountModel?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
