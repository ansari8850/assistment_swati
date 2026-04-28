import 'package:flutter/material.dart';
import '../../domain/entities/fuel_price_entity.dart';

class PriceCard extends StatelessWidget {
  final FuelPriceEntity price;
  final String fuelType;
  final int index;

  const PriceCard({
    super.key,
    required this.price,
    required this.fuelType,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final changeStr = price.change.replaceAll(RegExp(r'[^\d.\-]'), '');
    final changeVal = double.tryParse(changeStr) ?? 0.0;
    final changeColor = changeVal > 0
        ? Colors.red.shade600
        : changeVal < 0
            ? Colors.green.shade600
            : Colors.grey.shade600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                fuelType == 'petrol'
                    ? Icons.local_gas_station_outlined
                    : Icons.oil_barrel_outlined,
                size: 22,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      price.city,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      price.change,
                      style: TextStyle(
                        fontSize: 12,
                        color: changeColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${price.price}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
