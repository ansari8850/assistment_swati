import '../../domain/entities/fuel_price_entity.dart';
import '../../domain/entities/historical_price_entity.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/fuel_repository.dart';
import '../datasources/fuel_remote_datasource.dart';

class FuelRepositoryImpl implements FuelRepository {
  final FuelRemoteDataSource remoteDataSource;

  FuelRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<LocationEntity>> getCities() async {
    return await remoteDataSource.getCities();
  }

  @override
  Future<List<LocationEntity>> getStates() async {
    return await remoteDataSource.getStates();
  }

  @override
  Future<List<FuelPriceEntity>> getLiveFuelPrice(String fuelType, String locationType) async {
    return await remoteDataSource.getLiveFuelPrice(fuelType, locationType);
  }

  @override
  Future<List<HistoricalPriceEntity>> getHistoricalFuelPrice(String fuelType, String locationType, String location, int n) async {
    return await remoteDataSource.getHistoricalFuelPrice(fuelType, locationType, location, n);
  }
}
