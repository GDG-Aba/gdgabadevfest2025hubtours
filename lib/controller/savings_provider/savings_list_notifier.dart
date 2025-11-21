// lib/controller/savings_provider/savings_list_notifier.dart

import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'savings_list_notifier.g.dart';

// Savings Model
class SavingsModel {
  final String savingName;
  final String interestCategory;
  final int amount;
  final String? withdrawalDate;
  final String? createdAt;
  final int? id;

  SavingsModel({
    required this.savingName,
    required this.interestCategory,
    required this.amount,
    this.withdrawalDate,
    this.createdAt,
    this.id,
  });

  factory SavingsModel.fromJson(Map<String, dynamic> json) {
    return SavingsModel(
      savingName: json['saving_name'] ?? json['name'] ?? '',
      interestCategory: json['interest_category'] ?? json['category'] ?? '',
      amount:
          json['amount'] is int
              ? json['amount']
              : int.tryParse(json['amount'].toString()) ?? 0,
      withdrawalDate: json['withdrawal_date'],
      createdAt: json['created_at'],
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'saving_name': savingName,
      'interest_category': interestCategory,
      'amount': amount,
      'withdrawal_date': withdrawalDate,
      'created_at': createdAt,
      'id': id,
    };
  }
}

// Savings List State
sealed class SavingsListState {
  const SavingsListState();
}

class SavingsListInitial extends SavingsListState {
  const SavingsListInitial();
}

class SavingsListLoading extends SavingsListState {
  const SavingsListLoading();
}

class SavingsListSuccess extends SavingsListState {
  final List<SavingsModel> savings;

  const SavingsListSuccess(this.savings);
}

class SavingsListError extends SavingsListState {
  final String message;

  const SavingsListError(this.message);
}

// Extension for when pattern matching
extension SavingsListStateX on SavingsListState {
  T when<T>({
    required T Function() initial,
    required T Function() loading,
    required T Function(List<SavingsModel> savings) success,
    required T Function(String message) error,
  }) {
    final state = this;
    if (state is SavingsListInitial) {
      return initial();
    } else if (state is SavingsListLoading) {
      return loading();
    } else if (state is SavingsListSuccess) {
      return success(state.savings);
    } else if (state is SavingsListError) {
      return error(state.message);
    }
    throw Exception('Unknown state: $state');
  }
}

@riverpod
class SavingsListNotifier extends _$SavingsListNotifier {
  @override
  SavingsListState build() {
    return const SavingsListInitial();
  }

  Future<void> fetchSavings() async {
    state = const SavingsListLoading();

    try {
      final dio = ref.read(apiServiceProvider);

      final response = await dio.get('https://maxplug.xyz/app/service/savings');

      // Handle different response formats
      List<SavingsModel> savingsList = [];

      if (response.data is List) {
        savingsList =
            (response.data as List)
                .map((json) => SavingsModel.fromJson(json))
                .toList();
      } else if (response.data is Map<String, dynamic>) {
        // If API returns an object with a 'data' or 'savings' key
        if (response.data['data'] != null && response.data['data'] is List) {
          savingsList =
              (response.data['data'] as List)
                  .map((json) => SavingsModel.fromJson(json))
                  .toList();
        } else if (response.data['savings'] != null &&
            response.data['savings'] is List) {
          savingsList =
              (response.data['savings'] as List)
                  .map((json) => SavingsModel.fromJson(json))
                  .toList();
        }
      }

      state = SavingsListSuccess(savingsList);
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ??
          e.message ??
          'Failed to fetch savings plans';
      state = SavingsListError(errorMessage);
    } catch (e) {
      state = SavingsListError('An unexpected error occurred: ${e.toString()}');
    }
  }

  // Method to refresh savings list
  Future<void> refresh() async {
    await fetchSavings();
  }
}
