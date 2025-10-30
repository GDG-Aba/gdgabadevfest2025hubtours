// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$bankAccountNotifierHash() =>
    r'fd9dda037e25f7e0c24d427babef9001a48a07b9';

/// Manages the state and logic for the user's bank account details by
/// interacting with the Django backend API.
///
/// Copied from [BankAccountNotifier].
@ProviderFor(BankAccountNotifier)
final bankAccountNotifierProvider =
    AsyncNotifierProvider<BankAccountNotifier, BankAccountData>.internal(
      BankAccountNotifier.new,
      name: r'bankAccountNotifierProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$bankAccountNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BankAccountNotifier = AsyncNotifier<BankAccountData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
