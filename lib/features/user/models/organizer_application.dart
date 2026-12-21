import '../../../core/constants/strings.dart';

/// Organizer profile types selectable during registration.
class OrganizerTypes {
  static const String individual = 'individual';
  static const String association = 'association';
  static const String club = 'club';
  static const String agency = 'agency';

  static const List<String> all = [individual, association, club, agency];
}

/// Review status for an organizer upgrade application.
class OrganizerApplicationStatus {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

/// Data model representing a user's application to obtain the 'organizer' role.
class OrganizerApplication {
  final int? id;
  final int userId;
  final String organizerType; // 'individual' | 'association' | 'club' | 'agency'
  final String? organizationName; // Required unless organizerType == 'individual'
  final int yearsExperience;
  final String presentation;
  final String proofPath; // Local path to photo or PDF certificate
  final bool acceptedSafetyCharter;
  final String? socialLink; // Optional Facebook or Instagram URL
  final String status; // 'pending' | 'approved' | 'rejected'
  final String? adminNote;
  final String createdAt;
  final String? reviewedAt;

  const OrganizerApplication({
    this.id,
    required this.userId,
    required this.organizerType,
    this.organizationName,
    required this.yearsExperience,
    required this.presentation,
    required this.proofPath,
    required this.acceptedSafetyCharter,
    this.socialLink,
    this.status = OrganizerApplicationStatus.pending,
    this.adminNote,
    required this.createdAt,
    this.reviewedAt,
  });

  bool get isPending => status == OrganizerApplicationStatus.pending;
  bool get isApproved => status == OrganizerApplicationStatus.approved;
  bool get isRejected => status == OrganizerApplicationStatus.rejected;

  String get organizerTypeLabelFr {
    switch (organizerType) {
      case OrganizerTypes.association:
        return AppStrings.orgTypeAssociation;
      case OrganizerTypes.club:
        return AppStrings.orgTypeClub;
      case OrganizerTypes.agency:
        return AppStrings.orgTypeAgency;
      case OrganizerTypes.individual:
      default:
        return AppStrings.orgTypeIndividual;
    }
  }

  String get statusLabelFr {
    switch (status) {
      case OrganizerApplicationStatus.approved:
        return AppStrings.orgStatusApproved;
      case OrganizerApplicationStatus.rejected:
        return AppStrings.orgStatusRejected;
      case OrganizerApplicationStatus.pending:
      default:
        return AppStrings.orgStatusPending;
    }
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'organizer_type': organizerType,
      'organization_name': organizationName,
      'years_experience': yearsExperience,
      'presentation': presentation,
      'proof_path': proofPath,
      'accepted_safety_charter': acceptedSafetyCharter ? 1 : 0,
      'social_link': socialLink,
      'status': status,
      'admin_note': adminNote,
      'created_at': createdAt,
      'reviewed_at': reviewedAt,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory OrganizerApplication.fromMap(Map<String, dynamic> map) {
    return OrganizerApplication(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      organizerType: map['organizer_type'] as String,
      organizationName: map['organization_name'] as String?,
      yearsExperience: (map['years_experience'] as num).toInt(),
      presentation: map['presentation'] as String,
      proofPath: map['proof_path'] as String,
      acceptedSafetyCharter: (map['accepted_safety_charter'] as int) == 1,
      socialLink: map['social_link'] as String?,
      status: map['status'] as String,
      adminNote: map['admin_note'] as String?,
      createdAt: map['created_at'] as String,
      reviewedAt: map['reviewed_at'] as String?,
    );
  }

  OrganizerApplication copyWith({
    int? id,
    int? userId,
    String? organizerType,
    String? organizationName,
    int? yearsExperience,
    String? presentation,
    String? proofPath,
    bool? acceptedSafetyCharter,
    String? socialLink,
    String? status,
    String? adminNote,
    String? createdAt,
    String? reviewedAt,
  }) {
    return OrganizerApplication(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      organizerType: organizerType ?? this.organizerType,
      organizationName: organizationName ?? this.organizationName,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      presentation: presentation ?? this.presentation,
      proofPath: proofPath ?? this.proofPath,
      acceptedSafetyCharter:
          acceptedSafetyCharter ?? this.acceptedSafetyCharter,
      socialLink: socialLink ?? this.socialLink,
      status: status ?? this.status,
      adminNote: adminNote ?? this.adminNote,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
