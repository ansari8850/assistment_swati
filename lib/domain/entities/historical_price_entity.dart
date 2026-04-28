import 'package:equatable/equatable.dart';

class HistoricalPriceEntity extends Equatable {
  final String date;
  final String name;
  final double price;
  final double change;
  final String locationType;

  const HistoricalPriceEntity({
    required this.date,
    required this.name,
    required this.price,
    required this.change,
    required this.locationType,
  });

  @override
  List<Object?> get props => [date, name, price, change, locationType];
}
