sealed class SignupState {}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupSuccess extends SignupState {}

class SignupError extends SignupState {
  final String message;
  final Map<String, dynamic>? validationErrors;

  SignupError(this.message, {this.validationErrors});
}
