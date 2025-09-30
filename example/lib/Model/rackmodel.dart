class RackModel {
  final List<Rack> racks;
  final String status;

  RackModel({required this.racks, required this.status});

  factory RackModel.fromJson(Map<String, dynamic> json) {
    //var status = json['status'] as String;
    final result = json['result'] as Map<String, dynamic>;

    final status = result['status'] as String;
    final list = result['data'] as List<dynamic>;

    //var list = json['data'] as List<dynamic>;
    List<Rack> rackdata = list.map((i) => Rack.fromJson(i)).toList();

    return RackModel(
      racks: rackdata,
      status: status,
    );
  }
}

class Rack {
  final String rackNumber;
  final int rackId;

  Rack({required this.rackNumber, required this.rackId});

  factory Rack.fromJson(Map<String, dynamic> json) {
    return Rack(
      rackNumber: json['rackNumber'] ?? '',
      rackId: json['rackId'],
    );
  }
}
