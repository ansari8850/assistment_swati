import 'package:flutter/material.dart';
import '../../domain/entities/location_entity.dart';

class FilterPanel extends StatelessWidget {
  final String fuelType;
  final String selectedLocation;
  final String locationType;
  final List<LocationEntity> locations;
  final TextEditingController locationController;
  final ValueChanged<String> onFuelTypeChanged;
  final ValueChanged<String?> onLocationSelected;
  final VoidCallback onSearch;
  final bool isLoading;

  const FilterPanel({
    super.key,
    required this.fuelType,
    required this.selectedLocation,
    required this.locationType,
    required this.locations,
    required this.locationController,
    required this.onFuelTypeChanged,
    required this.onLocationSelected,
    required this.onSearch,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, DropdownMenuEntry<String>> uniqueEntries = {};
    for (var loc in locations) {
      uniqueEntries[loc.value] = DropdownMenuEntry<String>(
        value: loc.value,
        label: loc.name,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'petrol',
                    label: Text('Petrol'),
                    icon: Icon(Icons.local_gas_station_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: 'diesel',
                    label: Text('Diesel'),
                    icon: Icon(Icons.oil_barrel_outlined, size: 18),
                  ),
                ],
                selected: {fuelType},
                onSelectionChanged: (val) => onFuelTypeChanged(val.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: Theme.of(
                    context,
                  ).colorScheme.primary,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6B7280),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              LayoutBuilder(
                builder: (context, constraints) {
                  return DropdownMenu<String>(
                    width: constraints.maxWidth,
                    controller: locationController,
                    enableFilter: true,
                    requestFocusOnTap: true,
                    label: Text(locationType == 'state' ? 'State' : 'City'),
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    dropdownMenuEntries: uniqueEntries.values.toList(),
                    onSelected: onLocationSelected,
                  );
                },
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: isLoading ? null : onSearch,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Check Price',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
