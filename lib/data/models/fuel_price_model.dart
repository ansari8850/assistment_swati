import '../../domain/entities/fuel_price_entity.dart';

class FuelPriceModel extends FuelPriceEntity {
  const FuelPriceModel({
    required super.city,
    required super.price,
    required super.change,
  });

  factory FuelPriceModel.fromJson(Map<String, dynamic> json) {
    return FuelPriceModel(
      city: json['city'] ?? '',
      price: json['price'] ?? '',
      change: json['change'] ?? '',
    );
  }
}
