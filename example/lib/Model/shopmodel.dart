class ShopModel {
  final List<Shop> shops;
  final String status;

  ShopModel({required this.shops, required this.status});

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    var status = json['status'] as String;

    var list = json['data'] as List<dynamic>;
    List<Shop> shopData = list.map((i) => Shop.fromJson(i)).toList();

    return ShopModel(
      shops: shopData,
      status: status,
    );
  }
}

class Shop {
  final String shopName;
  final String shopLocation;
  final int shopId;

  Shop({required this.shopName, required this.shopLocation,
   required this.shopId});

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      shopName: json['shopName'],
      shopLocation: json['shopLocation'] ?? '',
      shopId: json['shopId'],
          );
  }
}
