enum RequesterFailureType {
  invalidInput,
  sessionExpired,
  denied,
  notFound,
  conflict,
  unavailable,
  outcomeUnconfirmed,
  unexpected,
}

class RequesterFailure implements Exception {
  const RequesterFailure(this.type);

  final RequesterFailureType type;
}
