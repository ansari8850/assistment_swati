import '../../domain/entities/historical_price_entity.dart';

class HistoricalPriceModel extends HistoricalPriceEntity {
  const HistoricalPriceModel({
    required super.date,
    required super.name,
    required super.price,
    required super.change,
    required super.locationType,
  });

  factory HistoricalPriceModel.fromJson(Map<String, dynamic> json) {
    return HistoricalPriceModel(
      date: json['date'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      change: (json['change'] as num?)?.toDouble() ?? 0.0,
      locationType: json['location_type'] ?? '',
    );
  }
}
