class AccountDeletionRequestModel {
  final String primaryReason;
  final String detailedFeedback;
  final String requestedAt; // Timestamp for when the request was made

  AccountDeletionRequestModel({
    required this.primaryReason,
    required this.detailedFeedback,
    required this.requestedAt,
  });

  /// Converts the model to a JSON map suitable for a Dio request body.
  Map<String, dynamic> toJson() {
    return {
      'primary_reason': primaryReason,
      'detailed_feedback': detailedFeedback,
      'requested_at': requestedAt,
    };
  }
}
