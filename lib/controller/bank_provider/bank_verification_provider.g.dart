// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_verification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$bankListHash() => r'f27c43d969824bbadd586fcaee8bdb338d11525e';

/// Provider to fetch the list of banks from the API
///
/// Copied from [bankList].
@ProviderFor(bankList)
final bankListProvider = AutoDisposeFutureProvider<List<BankData>>.internal(
  bankList,
  name: r'bankListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$bankListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BankListRef = AutoDisposeFutureProviderRef<List<BankData>>;
String _$accountVerificationHash() =>
    r'6e0b615297a9532b7e7fb9bd9f58c02c6f91d26c';

/// Notifier for managing account verification state
///
/// Copied from [AccountVerification].
@ProviderFor(AccountVerification)
final accountVerificationProvider = AutoDisposeNotifierProvider<
  AccountVerification,
  AccountVerificationResult?
>.internal(
  AccountVerification.new,
  name: r'accountVerificationProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$accountVerificationHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AccountVerification = AutoDisposeNotifier<AccountVerificationResult?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
