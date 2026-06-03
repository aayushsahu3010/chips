// lib/core/constants/mock_data.dart
import 'package:latlong2/latlong.dart';
import '../../models/user.dart';
import '../../models/station.dart';
import '../../models/geo_models.dart';

// ─── USERS ──────────────────────────────────────────────────────────────────
const users = <String, _Credential>{
  'operator_rp001': _Credential('123456', UserRole.fieldOperator),
  'block_abhanpur': _Credential('123456', UserRole.blockOfficer),
  'district_raipur': _Credential('123456', UserRole.districtOfficer),
  'state_admin':     _Credential('123456', UserRole.stateAdmin),
};

class _Credential {
  final String password;
  final UserRole role;
  const _Credential(this.password, this.role);
}

AppUser? authenticateUser(String username, String password, String deviceId) {
  final cred = users[username];
  if (cred == null || cred.password != password) return null;

  final displayNames = {
    'operator_rp001': 'Ramesh Kumar (RP001)',
    'block_abhanpur': 'Suresh Verma – Block Officer',
    'district_raipur': 'Priya Singh – District Officer',
    'state_admin': 'Amit Sharma – State Admin',
  };
  final stationMap = {'operator_rp001': 'RP001'};
  final blockMap = {'block_abhanpur': 'abhanpur', 'operator_rp001': 'abhanpur'};
  final districtMap = {
    'operator_rp001': 'raipur',
    'block_abhanpur': 'raipur',
    'district_raipur': 'raipur',
  };

  return AppUser(
    username: username,
    displayName: displayNames[username]!,
    role: cred.role,
    stationId: stationMap[username],
    blockId: blockMap[username],
    districtId: districtMap[username],
    deviceId: deviceId,
  );
}

// ─── GEOGRAPHY ──────────────────────────────────────────────────────────────
const district = District(
  id: 'raipur',
  name: 'Raipur',
  stateId: 'cg',
  blockIds: ['abhanpur', 'dharsiwa', 'arang'],
);

const blocks = <BlockArea>[
  BlockArea(id: 'abhanpur', name: 'Abhanpur', districtId: 'raipur',
      villageIds: ['v_abhA', 'v_abhB', 'v_abhC', 'v_abhD']),
  BlockArea(id: 'dharsiwa', name: 'Dharsiwa', districtId: 'raipur',
      villageIds: ['v_dhaA', 'v_dhaB', 'v_dhaC']),
  BlockArea(id: 'arang', name: 'Arang', districtId: 'raipur',
      villageIds: ['v_araA', 'v_araB', 'v_araC']),
];

const villages = <Village>[
  // Abhanpur
  Village(id: 'v_abhA', name: 'Siltara', blockId: 'abhanpur', stationIds: ['RP001']),
  Village(id: 'v_abhB', name: 'Kharora', blockId: 'abhanpur', stationIds: ['RP002']),
  Village(id: 'v_abhC', name: 'Bhatagaon', blockId: 'abhanpur', stationIds: ['RP003']),
  Village(id: 'v_abhD', name: 'Abhanpur', blockId: 'abhanpur', stationIds: ['RP004']),
  // Dharsiwa
  Village(id: 'v_dhaA', name: 'Dharsiwa', blockId: 'dharsiwa', stationIds: ['RP005']),
  Village(id: 'v_dhaB', name: 'Nandour', blockId: 'dharsiwa', stationIds: ['RP006']),
  Village(id: 'v_dhaC', name: 'Tilda', blockId: 'dharsiwa', stationIds: ['RP007']),
  // Arang
  Village(id: 'v_araA', name: 'Arang', blockId: 'arang', stationIds: ['RP008']),
  Village(id: 'v_araB', name: 'Palari', blockId: 'arang', stationIds: ['RP009']),
  Village(id: 'v_araC', name: 'Chhura', blockId: 'arang', stationIds: ['RP010']),
];

// ─── RAINFALL STATIONS ──────────────────────────────────────────────────────
// Raipur area lat/lng — realistic coordinates spread across the district
List<RainfallStation> buildStations() => [
  // Abhanpur Block
  RainfallStation(id: 'RP001', name: 'Siltara Station',
      villageId: 'v_abhA', blockId: 'abhanpur', districtId: 'raipur',
      location: const LatLng(21.2364, 81.7456)),
  RainfallStation(id: 'RP002', name: 'Kharora Station',
      villageId: 'v_abhB', blockId: 'abhanpur', districtId: 'raipur',
      location: const LatLng(21.1987, 81.8123)),
  RainfallStation(id: 'RP003', name: 'Bhatagaon Station',
      villageId: 'v_abhC', blockId: 'abhanpur', districtId: 'raipur',
      location: const LatLng(21.1654, 81.7890)),
  RainfallStation(id: 'RP004', name: 'Abhanpur Station',
      villageId: 'v_abhD', blockId: 'abhanpur', districtId: 'raipur',
      location: const LatLng(21.1432, 81.8234)),
  // Dharsiwa Block
  RainfallStation(id: 'RP005', name: 'Dharsiwa Station',
      villageId: 'v_dhaA', blockId: 'dharsiwa', districtId: 'raipur',
      location: const LatLng(21.2987, 81.6543)),
  RainfallStation(id: 'RP006', name: 'Nandour Station',
      villageId: 'v_dhaB', blockId: 'dharsiwa', districtId: 'raipur',
      location: const LatLng(21.3215, 81.6890)),
  RainfallStation(id: 'RP007', name: 'Tilda Station',
      villageId: 'v_dhaC', blockId: 'dharsiwa', districtId: 'raipur',
      location: const LatLng(21.3456, 81.7234)),
  // Arang Block
  RainfallStation(id: 'RP008', name: 'Arang Station',
      villageId: 'v_araA', blockId: 'arang', districtId: 'raipur',
      location: const LatLng(21.1876, 82.0345)),
  RainfallStation(id: 'RP009', name: 'Palari Station',
      villageId: 'v_araB', blockId: 'arang', districtId: 'raipur',
      location: const LatLng(21.1543, 82.0678)),
  RainfallStation(id: 'RP010', name: 'Chhura Station',
      villageId: 'v_araC', blockId: 'arang', districtId: 'raipur',
      location: const LatLng(21.2123, 82.0987)),
];

Village? villageForStation(String stationId) {
  for (final v in villages) {
    if (v.stationIds.contains(stationId)) return v;
  }
  return null;
}

BlockArea? blockForId(String blockId) {
  for (final b in blocks) {
    if (b.id == blockId) return b;
  }
  return null;
}

List<Village> villagesForBlock(String blockId) =>
    villages.where((v) => v.blockId == blockId).toList();
