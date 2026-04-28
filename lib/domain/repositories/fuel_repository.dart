import '../entities/fuel_price_entity.dart';
import '../entities/historical_price_entity.dart';
import '../entities/location_entity.dart';

abstract class FuelRepository {
  Future<List<LocationEntity>> getCities();
  Future<List<LocationEntity>> getStates();
  Future<List<FuelPriceEntity>> getLiveFuelPrice(String fuelType, String locationType);
  Future<List<HistoricalPriceEntity>> getHistoricalFuelPrice(String fuelType, String locationType, String location, int n);
}
