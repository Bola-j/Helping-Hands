enum RequestProgressFailureType {
  sessionExpired,
  denied,
  notAvailable,
  unavailable,
  stale,
  invalid,
  outcomeUnconfirmed,
  unexpected,
}

class RequestProgressFailure implements Exception {
  const RequestProgressFailure(this.type);

  final RequestProgressFailureType type;
}
