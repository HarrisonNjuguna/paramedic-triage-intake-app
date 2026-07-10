enum SubmissionOutcome {
  savedAndSynced,
  savedOffline,
}

class SubmissionResult {
  const SubmissionResult({
    required this.outcome,
  });

  final SubmissionOutcome outcome;
}
