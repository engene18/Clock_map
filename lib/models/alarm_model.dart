import 'package:flutter/material.dart';

@immutable
class AlarmModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int radius;
  final bool isActive;

  const AlarmModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.isActive,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
        'isActive': isActive,
      };

  factory AlarmModel.fromJson(Map<String, dynamic> json) => AlarmModel(
        id: json['id'],
        name: json['name'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        radius: json['radius'],
        isActive: json['isActive'],
      );

  AlarmModel copyWith({bool? isActive}) => AlarmModel(
        id: id,
        name: name,
        latitude: latitude,
        longitude: longitude,
        radius: radius,
        isActive: isActive ?? this.isActive,
      );
}
