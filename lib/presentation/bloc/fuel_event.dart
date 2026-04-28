import 'package:equatable/equatable.dart';

abstract class FuelEvent extends Equatable {
  const FuelEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllLocationsEvent extends FuelEvent {}

class FetchFuelDataEvent extends FuelEvent {
  final String fuelType;
  final String locationType;
  final String location;
  final bool fetchHistorical;

  const FetchFuelDataEvent({
    required this.fuelType,
    required this.locationType,
    required this.location,
    required this.fetchHistorical,
  });

  @override
  List<Object?> get props => [fuelType, locationType, location, fetchHistorical];
}
