/// Defines the various states for the Exam Pin Purchase operation.
sealed class BuyExamPinState {
  const BuyExamPinState();
}

/// Initial or idle state.
class BuyExamPinInitial extends BuyExamPinState {
  const BuyExamPinInitial();
}

/// State when the API request is in progress.
class BuyExamPinLoading extends BuyExamPinState {
  const BuyExamPinLoading();
}

/// State when the API request succeeds.
class BuyExamPinSuccess extends BuyExamPinState {
  final String message;
  const BuyExamPinSuccess(this.message);
}

/// State when the API request fails.
class BuyExamPinError extends BuyExamPinState {
  final String message;
  const BuyExamPinError(this.message);
}
