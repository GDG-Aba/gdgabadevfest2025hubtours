// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$verificationStatusNotifierHash() =>
    r'1fe596dcaa162337311856fdfe70c012316a0507';

/// See also [verificationStatusNotifier].
@ProviderFor(verificationStatusNotifier)
final verificationStatusNotifierProvider =
    AutoDisposeFutureProvider<bool>.internal(
      verificationStatusNotifier,
      name: r'verificationStatusNotifierProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$verificationStatusNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef VerificationStatusNotifierRef = AutoDisposeFutureProviderRef<bool>;
String _$verificationControllerHash() =>
    r'e28b92c6f8946cac55257668d8fd3e1617511f0b';

/// See also [VerificationController].
@ProviderFor(VerificationController)
final verificationControllerProvider = AutoDisposeNotifierProvider<
  VerificationController,
  Map<String, dynamic>?
>.internal(
  VerificationController.new,
  name: r'verificationControllerProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$verificationControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$VerificationController = AutoDisposeNotifier<Map<String, dynamic>?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
