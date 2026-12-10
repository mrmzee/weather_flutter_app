import 'package:equatable/equatable.dart';

class City extends Equatable {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.countryCode = '',
    this.country = '',
    this.state = '',
    this.persianName,
    this.placeId,
  });

  factory City.fromJson(Map<dynamic, dynamic> json) => City(
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    countryCode: json['countryCode'] as String? ?? '',
    country: json['country'] as String? ?? '',
    state: json['state'] as String? ?? '',
    persianName: json['persianName'] as String?,
    placeId: json['placeId'] as int?,
  );

  final String name;
  final double latitude;
  final double longitude;

  /// ISO 3166-1 alpha-2.
  final String countryCode;
  final String country;
  final String state;
  final String? persianName;

  /// GeoNames id, used to look up the name in another language.
  final int? placeId;

  /// Two cities can share a name, so the coordinates are the identity.
  String get id =>
      '${latitude.toStringAsFixed(2)},${longitude.toStringAsFixed(2)}';

  String get region => [
    state,
    country,
  ].where((part) => part.isNotEmpty && part != name).join(' · ');

  /// The flag emoji of the country, made of two regional indicator letters.
  String get flag => countryCode.length != 2
      ? ''
      : String.fromCharCodes(
          countryCode.toUpperCase().codeUnits.map((c) => c + 0x1F1A5),
        );

  String label(String languageCode) =>
      languageCode == 'fa' ? persianName ?? name : name;

  City withNames({required String name, String? persianName}) => City(
    name: name,
    persianName: persianName,
    latitude: latitude,
    longitude: longitude,
    countryCode: countryCode,
    country: country,
    state: state,
    placeId: placeId,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'countryCode': countryCode,
    'country': country,
    'state': state,
    'persianName': persianName,
    'placeId': placeId,
  };

  @override
  List<Object?> get props => [
    name,
    latitude,
    longitude,
    countryCode,
    country,
    state,
    persianName,
    placeId,
  ];
}
