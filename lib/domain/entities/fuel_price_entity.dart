import 'package:equatable/equatable.dart';

class FuelPriceEntity extends Equatable {
  final String city;
  final String price;
  final String change;

  const FuelPriceEntity({
    required this.city,
    required this.price,
    required this.change,
  });

  @override
  List<Object?> get props => [city, price, change];
}
