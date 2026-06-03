// lib/models/village.dart
class Village {
  final String id;
  final String name;
  final String blockId;
  final List<String> stationIds;

  const Village({
    required this.id,
    required this.name,
    required this.blockId,
    required this.stationIds,
  });
}

// lib/models/block_model.dart — named separately to avoid Flutter's Block conflict
class BlockArea {
  final String id;
  final String name;
  final String districtId;
  final List<String> villageIds;

  const BlockArea({
    required this.id,
    required this.name,
    required this.districtId,
    required this.villageIds,
  });
}

class District {
  final String id;
  final String name;
  final String stateId;
  final List<String> blockIds;

  const District({
    required this.id,
    required this.name,
    required this.stateId,
    required this.blockIds,
  });
}
