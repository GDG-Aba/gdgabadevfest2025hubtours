import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/general/general_state.dart';

class GeneralNotifier extends StateNotifier<GeneralState> {
  final Ref ref;

  GeneralNotifier({required this.ref}) : super(GeneralState());

  void updateCategory(bool category) {
    state = state.copyWith(isPersonal: category);
  }

  void updateCurrency(String currency) {
    state = state.copyWith(currency: currency);
  }

  void updateAccountType(int accountTypeIndex) {
    state = state.copyWith(accountTypeIndex: accountTypeIndex);
  }
}

final generalNotifierProvider =
    StateNotifierProvider<GeneralNotifier, GeneralState>((ref) {
      return GeneralNotifier(ref: ref);
    });
