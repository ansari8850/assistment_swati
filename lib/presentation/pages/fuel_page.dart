import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/fuel_bloc.dart';
import '../bloc/fuel_event.dart';
import '../bloc/fuel_state.dart';
import '../widgets/filter_panel.dart';
import '../widgets/price_card.dart';
import '../widgets/historical_card.dart';
import '../widgets/section_header.dart';
import '../widgets/shimmer_loading.dart';
import '../../domain/entities/location_entity.dart';

class FuelPage extends StatefulWidget {
  const FuelPage({super.key});

  @override
  State<FuelPage> createState() => _FuelPageState();
}

class _FuelPageState extends State<FuelPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<FuelBloc>().add(LoadAllLocationsEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fuel Prices'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'State'),
            Tab(text: 'City'),
          ],
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _LocationTabContent(locationType: 'state'),
          _LocationTabContent(locationType: 'city'),
        ],
      ),
    );
  }
}

class _LocationTabContent extends StatefulWidget {
  final String locationType;

  const _LocationTabContent({required this.locationType});

  @override
  State<_LocationTabContent> createState() => _LocationTabContentState();
}

class _LocationTabContentState extends State<_LocationTabContent>
    with AutomaticKeepAliveClientMixin {
  String _fuelType = 'petrol';
  String _selectedLocation = '';
  final TextEditingController _locationController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  void _fetchData() {
    context.read<FuelBloc>().add(
      FetchFuelDataEvent(
        fuelType: _fuelType,
        locationType: widget.locationType,
        location: _selectedLocation,
        fetchHistorical: _selectedLocation.isNotEmpty,
      ),
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  List<LocationEntity> _getLocations(FuelState state) {
    if (state is LocationsLoaded) {
      return widget.locationType == 'state' ? state.states : state.cities;
    } else if (state is FuelDataLoaded) {
      return widget.locationType == 'state' ? state.states : state.cities;
    } else if (state is FuelDataFetching) {
      return widget.locationType == 'state' ? state.states : state.cities;
    } else if (state is FuelError) {
      return widget.locationType == 'state' ? state.states : state.cities;
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocConsumer<FuelBloc, FuelState>(
      listener: (context, state) {
        if (state is FuelError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        final locations = _getLocations(state);
        final isDataFetching = state is FuelDataFetching;
        final isInitialLoading = state is FuelLoading;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (isInitialLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),

            if (!isInitialLoading)
              SliverToBoxAdapter(
                child: FilterPanel(
                  fuelType: _fuelType,
                  selectedLocation: _selectedLocation,
                  locationType: widget.locationType,
                  locations: locations,
                  locationController: _locationController,
                  isLoading: isDataFetching,
                  onFuelTypeChanged: (value) {
                    setState(() => _fuelType = value);
                  },
                  onLocationSelected: (value) {
                    if (value != null) {
                      setState(() => _selectedLocation = value);
                    }
                  },
                  onSearch: _fetchData,
                ),
              ),

            if (isDataFetching) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 4)),
              const ShimmerLoadingList(itemCount: 5),
            ],

            if (state is FuelDataLoaded) ...[
              if (state.livePrices.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Live Prices',
                    count: state.livePrices.length,
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => PriceCard(
                      price: state.livePrices[index],
                      fuelType: _fuelType,
                      index: index,
                    ),
                    childCount: state.livePrices.length,
                  ),
                ),
              ],

              if (state.livePrices.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        'No prices found.',
                        style: TextStyle(color: Color(0xFF9CA3AF)),
                      ),
                    ),
                  ),
                ),

              if (state.historicalPrices.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: SectionHeader(title: 'Price History'),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => HistoricalCard(
                      price: state.historicalPrices[index],
                      index: index,
                    ),
                    childCount: state.historicalPrices.length,
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],

            if (state is LocationsLoaded || state is FuelError)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      'Select a location and check prices.',
                      style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
