class ThirdPartyRequesterRegistration {
  const ThirdPartyRequesterRegistration({
    required this.displayName,
    required this.email,
    required this.password,
  });

  final String displayName;
  final String email;
  final String password;

  Map<String, Object?> toJson() => {
    'displayName': displayName.trim(),
    'email': email.trim(),
    'password': password,
  };
}

class ThirdPartyRequesterAccount {
  const ThirdPartyRequesterAccount({
    required this.accountId,
    required this.displayName,
    required this.email,
  });

  final String accountId;
  final String displayName;
  final String email;

  factory ThirdPartyRequesterAccount.fromJson(Map<String, dynamic> json) =>
      ThirdPartyRequesterAccount(
        accountId: json['accountId'] as String,
        displayName: json['displayName'] as String,
        email: json['email'] as String,
      );
}
