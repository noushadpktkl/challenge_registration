import 'package:cloud_firestore/cloud_firestore.dart';

class Challenge {
  final String? id;
  final String name;
  final String status;
  final String number;
  final String place;
  final String type;
  final double kg;
  final double rice;
  final double masala;
  final int counter;
  final int serial;
  final double totalCost;
  final DateTime addedDateTime;

  Challenge({
    this.id,
    required this.name,
    required this.status,
    required this.number,
    required this.place,
    required this.type,
    required this.kg,
    required this.rice,
    required this.masala,
    required this.counter,
    required this.serial,
    required this.totalCost,
    required this.addedDateTime,
  });

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'],
      name: map['name'] ?? '',
      number: map['number'] ?? '',
      place: map['place'] ?? '',
      type: map['type'] ?? '',
      kg: (map['kg'] as num?)?.toDouble() ?? 0.0, // Defaults to 0.0 if null
      rice: (map['rice'] as num?)?.toDouble() ?? 0.0, // Defaults to 0.0 if null
      masala: (map['masala'] as num?)?.toDouble() ?? 0.0, // Defaults to 0.0 if null
      counter: map['counter'] ?? 0, // Defaults to 0 if null
      serial: map['serial'] ?? 0, // Defaults to 0 if null
      totalCost: (map['totalCost'] as num?)?.toDouble() ?? 0.0, // Defaults to 0.0 if null
      addedDateTime: (map['addedDateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? '',
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'number': number,
      'place': place,
      'type': type,
      'kg': kg,
      'rice': rice,
      'masala': masala,
      'counter': counter,
      'serial': serial,
      'totalCost': totalCost,
      'addedDateTime': Timestamp.fromDate(addedDateTime),
    };
  }

  Challenge copyWith({
    String? id,
    String? name,
    String? status,
    String? number,
    String? place,
    String? type,
    double? kg,
    double? rice,
    double? masala,
    int? counter,
    int? serial,
    double? totalCost,
    DateTime? addedDateTime,
  }) {
    return Challenge(
      id: id ?? this.id,
      name: name ?? this.name,
      number: number ?? this.number,
      place: place ?? this.place,
      type: type ?? this.type,
      kg: kg ?? this.kg,
      rice: rice ?? this.rice,
      masala: masala ?? this.masala,
      counter: counter ?? this.counter,
      serial: serial ?? this.serial,
      totalCost: totalCost ?? this.totalCost,
      addedDateTime: addedDateTime ?? this.addedDateTime, status: status ?? this.status,
    );
  }
}
