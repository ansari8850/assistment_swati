import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final String name;
  final String value;

  const LocationEntity({required this.name, required this.value});

  @override
  List<Object?> get props => [name, value];
}
