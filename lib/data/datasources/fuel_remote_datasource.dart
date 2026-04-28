import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/api_config.dart';
import '../models/fuel_price_model.dart';
import '../models/historical_price_model.dart';
import '../models/location_model.dart';

abstract class FuelRemoteDataSource {
  Future<List<LocationModel>> getCities();
  Future<List<LocationModel>> getStates();
  Future<List<FuelPriceModel>> getLiveFuelPrice(
    String fuelType,
    String locationType,
  );
  Future<List<HistoricalPriceModel>> getHistoricalFuelPrice(
    String fuelType,
    String locationType,
    String location,
    int n,
  );
}

class FuelRemoteDataSourceImpl implements FuelRemoteDataSource {
  final http.Client client;

  final Map<String, _CacheEntry> _cache = {};

  static const Duration _locationCacheTTL = Duration(minutes: 5);
  static const Duration _priceCacheTTL = Duration(minutes: 2);

  FuelRemoteDataSourceImpl({required this.client});

  Future<T> _fetchWithCache<T>({
    required String cacheKey,
    required Uri uri,
    required T Function(String responseBody) parser,
    Duration ttl = const Duration(minutes: 2),
  }) async {
    final cached = _cache[cacheKey];
    if (cached != null && !cached.isExpired) {
      return cached.data as T;
    }

    final response = await client
        .get(uri, headers: ApiConfig.headers)
        .timeout(
          Duration(seconds: ApiConfig.connectionTimeout),
          onTimeout: () => throw Exception('Connection timed out'),
        );

    if (response.statusCode == 200) {
      final parsed = parser(response.body);
      _cache[cacheKey] = _CacheEntry(
        data: parsed,
        expiry: DateTime.now().add(ttl),
      );
      return parsed;
    } else {
      throw Exception('HTTP ${response.statusCode}');
    }
  }

  @override
  Future<List<LocationModel>> getCities() {
    return _fetchWithCache<List<LocationModel>>(
      cacheKey: 'cities',
      uri: Uri.parse('${ApiConfig.baseUrl}/cities'),
      parser: _parseLocations,
      ttl: _locationCacheTTL,
    );
  }

  @override
  Future<List<LocationModel>> getStates() {
    return _fetchWithCache<List<LocationModel>>(
      cacheKey: 'states',
      uri: Uri.parse('${ApiConfig.baseUrl}/states'),
      parser: _parseLocations,
      ttl: _locationCacheTTL,
    );
  }

  @override
  Future<List<FuelPriceModel>> getLiveFuelPrice(
    String fuelType,
    String locationType,
  ) {
    return _fetchWithCache<List<FuelPriceModel>>(
      cacheKey: 'live_${fuelType}_$locationType',
      uri: Uri.parse(
        '${ApiConfig.baseUrl}/live_fuel_price?fuel_type=$fuelType&location_type=$locationType',
      ),
      parser: _parseLivePrices,
      ttl: _priceCacheTTL,
    );
  }

  @override
  Future<List<HistoricalPriceModel>> getHistoricalFuelPrice(
    String fuelType,
    String locationType,
    String location,
    int n,
  ) {
    return _fetchWithCache<List<HistoricalPriceModel>>(
      cacheKey: 'hist_${fuelType}_${locationType}_${location}_$n',
      uri: Uri.parse(
        '${ApiConfig.baseUrl}/historical_fuel_price?fuel_type=$fuelType&location_type=$locationType&location=$location&n=$n',
      ),
      parser: _parseHistoricalPrices,
      ttl: _priceCacheTTL,
    );
  }

  static List<LocationModel> _parseLocations(String responseBody) {
    final List jsonList = json.decode(responseBody);
    return jsonList.map((e) => LocationModel.fromJson(e)).toList();
  }

  static List<FuelPriceModel> _parseLivePrices(String responseBody) {
    final List jsonList = json.decode(responseBody);
    return jsonList.map((e) => FuelPriceModel.fromJson(e)).toList();
  }

  static List<HistoricalPriceModel> _parseHistoricalPrices(
    String responseBody,
  ) {
    final List jsonList = json.decode(responseBody);
    return jsonList.map((e) => HistoricalPriceModel.fromJson(e)).toList();
  }
}

class _CacheEntry {
  final dynamic data;
  final DateTime expiry;

  _CacheEntry({required this.data, required this.expiry});

  bool get isExpired => DateTime.now().isAfter(expiry);
}
