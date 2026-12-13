import 'beneficiary_request.dart';
import '../../auth/domain/beneficiary_profile_hint.dart';

class CatalogChoice {
  const CatalogChoice({
    required this.categoryCode,
    required this.serviceName,
    required this.standardName,
    required this.standardVersionId,
    required this.components,
  });
  final String categoryCode, serviceName, standardName, standardVersionId;
  final List<CatalogComponent> components;
  factory CatalogChoice.fromJson(Map<String, dynamic> json) => CatalogChoice(
    categoryCode: json['categoryCode'] as String,
    serviceName: json['serviceName'] as String,
    standardName: json['standardName'] as String,
    standardVersionId: json['standardVersionId'] as String,
    components: (json['components'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CatalogComponent.fromJson)
        .toList(growable: false),
  );
}

class CatalogComponent {
  const CatalogComponent({
    required this.name,
    required this.quantity,
    required this.unit,
  });
  final String name, unit;
  final num quantity;
  factory CatalogComponent.fromJson(Map<String, dynamic> json) =>
      CatalogComponent(
        name: json['name'] as String,
        quantity: json['quantity'] as num,
        unit: json['unit'] as String,
      );
}

class NeedDraft {
  const NeedDraft({required this.choice, required this.quantity});
  final CatalogChoice choice;
  final String quantity;
  NeedDraft copyWith({CatalogChoice? choice, String? quantity}) => NeedDraft(
    choice: choice ?? this.choice,
    quantity: quantity ?? this.quantity,
  );
  num? get parsedQuantity => num.tryParse(quantity.trim());
}

class MultiNeedSubmission {
  const MultiNeedSubmission({
    required this.description,
    required this.needs,
    required this.authorityConfirmed,
    required this.sharingAgreed,
  });
  final String description;
  final List<NeedDraft> needs;
  final bool authorityConfirmed, sharingAgreed;
  Map<String, Object?> toJson(String beneficiaryId) => {
    'beneficiaryId': beneficiaryId,
    'description': description.trim(),
    'authorityConfirmed': authorityConfirmed,
    'sharingAgreed': sharingAgreed,
    'needs': needs
        .map(
          (line) => {
            'standardVersionId': line.choice.standardVersionId,
            'quantity': line.parsedQuantity,
          },
        )
        .toList(),
  };
}

abstract interface class MultiNeedRepository {
  Future<List<CatalogChoice>> loadCatalog();
  Future<BeneficiaryRequest> submit(
    MultiNeedSubmission submission, {
    BeneficiaryProfileHint? profileHint,
  });
}

enum MultiNeedFailureType {
  invalidInput,
  sessionExpired,
  denied,
  profileUnavailable,
  staleCatalog,
  conflict,
  outcomeUnconfirmed,
  unavailable,
  unexpected,
}

class MultiNeedFailure implements Exception {
  const MultiNeedFailure(this.type);
  final MultiNeedFailureType type;
}
