// lib/models/user.dart
enum UserRole { fieldOperator, blockOfficer, districtOfficer, stateAdmin }

class AppUser {
  final String username;
  final String displayName;
  final UserRole role;
  final String? stationId;
  final String? blockId;
  final String? districtId;
  final String deviceId;

  const AppUser({
    required this.username,
    required this.displayName,
    required this.role,
    this.stationId,
    this.blockId,
    this.districtId,
    required this.deviceId,
  });
}
