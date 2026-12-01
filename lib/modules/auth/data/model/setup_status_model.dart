import 'package:flutter_hris_app/modules/auth/domain/entity/setup_status.dart';

class SetupStatusModel extends SetupStatus {
  const SetupStatusModel({
    required super.needsSetup,
    required super.hasOwner,
    required super.totalUsers,
    required super.activeOwners,
    required super.isOnboardingCompleted,
    required super.message,
  });

  factory SetupStatusModel.fromJson(
    Map<String, dynamic> json, {
    bool localOnboardingCompleted = false,
  }) =>
      SetupStatusModel(
        needsSetup: json['needs_setup'] == true || json['needsSetup'] == true,
        hasOwner: json['has_owner'] == true || json['hasOwner'] == true,
        totalUsers: json['total_users'] is int
            ? json['total_users'] as int
            : (json['totalUsers'] is int ? json['totalUsers'] as int : 0),
        activeOwners: json['active_owners'] is int
            ? json['active_owners'] as int
            : (json['activeOwners'] is int ? json['activeOwners'] as int : 0),
        isOnboardingCompleted: json['is_onboarding_completed'] == true ||
            json['isOnboardingCompleted'] == true ||
            localOnboardingCompleted,
        message: json['message']?.toString() ?? '',
      );
}
