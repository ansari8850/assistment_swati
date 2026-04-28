import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/historical_price_entity.dart';
import '../../domain/repositories/fuel_repository.dart';
import 'fuel_event.dart';
import 'fuel_state.dart';

class FuelBloc extends Bloc<FuelEvent, FuelState> {
  final FuelRepository repository;

  FuelBloc({required this.repository}) : super(FuelInitial()) {
    on<LoadAllLocationsEvent>(_onLoadAllLocations);
    on<FetchFuelDataEvent>(_onFetchFuelData);
  }

  List<LocationEntity> _getStates() {
    final s = state;
    if (s is LocationsLoaded) return s.states;
    if (s is FuelDataLoaded) return s.states;
    if (s is FuelDataFetching) return s.states;
    if (s is FuelError) return s.states;
    return [];
  }

  List<LocationEntity> _getCities() {
    final s = state;
    if (s is LocationsLoaded) return s.cities;
    if (s is FuelDataLoaded) return s.cities;
    if (s is FuelDataFetching) return s.cities;
    if (s is FuelError) return s.cities;
    return [];
  }

  Future<void> _onLoadAllLocations(
    LoadAllLocationsEvent event,
    Emitter<FuelState> emit,
  ) async {
    emit(FuelLoading());
    try {
      final results = await Future.wait([
        repository.getStates(),
        repository.getCities(),
      ]);
      emit(LocationsLoaded(states: results[0], cities: results[1]));
    } catch (e) {
      emit(
        const FuelError(message: 'Failed to load locations. Pull to retry.'),
      );
    }
  }

  Future<void> _onFetchFuelData(
    FetchFuelDataEvent event,
    Emitter<FuelState> emit,
  ) async {
    final states = _getStates();
    final cities = _getCities();

    emit(FuelDataFetching(states: states, cities: cities));

    try {
      final livePrices = await repository.getLiveFuelPrice(
        event.fuelType,
        event.locationType,
      );

      var filteredLivePrices = livePrices;
      if (event.location.isNotEmpty) {
        filteredLivePrices = livePrices
            .where((e) => e.city.toLowerCase() == event.location.toLowerCase())
            .toList();
      }

      final historicalPrices =
          event.fetchHistorical && event.location.isNotEmpty
          ? await repository.getHistoricalFuelPrice(
              event.fuelType,
              event.locationType,
              event.location,
              2,
            )
          : <HistoricalPriceEntity>[];

      emit(
        FuelDataLoaded(
          states: states,
          cities: cities,
          livePrices: filteredLivePrices,
          historicalPrices: historicalPrices,
          fuelType: event.fuelType,
          locationType: event.locationType,
          selectedLocation: event.location,
        ),
      );
    } catch (e) {
      emit(
        FuelError(
          message: 'Failed to fetch fuel data. Try again.',
          states: states,
          cities: cities,
        ),
      );
    }
  }
}
