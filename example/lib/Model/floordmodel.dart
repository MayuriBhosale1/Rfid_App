class FloorModel {
  final List<Floor> floors;
  final String status;

  FloorModel({required this.floors, required this.status});

  factory FloorModel.fromJson(Map<String, dynamic> json) {
    // var status = json['status'] as String;
    final result = json['result'] as Map<String, dynamic>;

    final status = result['status'] as String;
    final list = result['data'] as List<dynamic>;

    //var list = json['data'] as List<dynamic>;
    List<Floor> floorData = list.map((i) => Floor.fromJson(i)).toList();

    return FloorModel(
      floors: floorData,
      status: status,
    );
  }
}

class Floor {
  final String floorNumber;
  final int floorId;

  Floor({required this.floorNumber, required this.floorId});

  factory Floor.fromJson(Map<String, dynamic> json) {
    return Floor(
      floorNumber: json['floorNumber'] ?? '',
      floorId: json['floorId'],
    );
  }
}
