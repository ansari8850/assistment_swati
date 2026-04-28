import 'package:equatable/equatable.dart';
import '../../domain/entities/fuel_price_entity.dart';
import '../../domain/entities/historical_price_entity.dart';
import '../../domain/entities/location_entity.dart';

abstract class FuelState extends Equatable {
  const FuelState();

  @override
  List<Object?> get props => [];
}

class FuelInitial extends FuelState {}

class FuelLoading extends FuelState {}

class LocationsLoaded extends FuelState {
  final List<LocationEntity> states;
  final List<LocationEntity> cities;

  const LocationsLoaded({required this.states, required this.cities});

  @override
  List<Object?> get props => [states, cities];
}

class FuelDataFetching extends FuelState {
  final List<LocationEntity> states;
  final List<LocationEntity> cities;

  const FuelDataFetching({required this.states, required this.cities});

  @override
  List<Object?> get props => [states, cities];
}

class FuelDataLoaded extends FuelState {
  final List<LocationEntity> states;
  final List<LocationEntity> cities;
  final List<FuelPriceEntity> livePrices;
  final List<HistoricalPriceEntity> historicalPrices;
  final String fuelType;
  final String locationType;
  final String selectedLocation;

  const FuelDataLoaded({
    required this.states,
    required this.cities,
    required this.livePrices,
    required this.historicalPrices,
    this.fuelType = 'petrol',
    this.locationType = 'state',
    this.selectedLocation = '',
  });

  @override
  List<Object?> get props => [
    states,
    cities,
    livePrices,
    historicalPrices,
    fuelType,
    locationType,
    selectedLocation,
  ];
}

class FuelError extends FuelState {
  final String message;
  final List<LocationEntity> states;
  final List<LocationEntity> cities;

  const FuelError({
    required this.message,
    this.states = const [],
    this.cities = const [],
  });

  @override
  List<Object?> get props => [message, states, cities];
}
