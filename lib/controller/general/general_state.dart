import 'package:equatable/equatable.dart';

class GeneralState extends Equatable {
  bool isPersonal;
  String currency;
  int accountTypeIndex;

  GeneralState({
    this.isPersonal = true,
    this.currency = "NGN",
    this.accountTypeIndex = 0,
  });

  GeneralState copyWith({
    bool? isPersonal,
    String? currency,
    int? accountTypeIndex,
  }) {
    return GeneralState(
      isPersonal: isPersonal ?? this.isPersonal,
      currency: currency ?? this.currency,
      accountTypeIndex: accountTypeIndex ?? this.accountTypeIndex,
    );
  }

  @override
  List<Object?> get props => [isPersonal, currency, accountTypeIndex];
}
