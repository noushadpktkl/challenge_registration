// class Challenge {
//   final String name;
//   final String number;
//   final int liters;
//   final double totalCost;
//   final DateTime addedDateTime;
//
//   Challenge({
//     required this.name,
//     required this.number,
//     required this.liters,
//     required this.totalCost,
//     required this.addedDateTime,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'name': name,
//       'number': number,
//       'liters': liters,
//       'totalCost': totalCost,
//       'addedDateTime': addedDateTime.toIso8601String(),
//     };
//   }
//
//   static Challenge fromMap(Map<String, dynamic> map) {
//     return Challenge(
//       name: map['name'],
//       number: map['number'],
//       liters: map['liters'],
//       totalCost: map['totalCost'],
//       addedDateTime: DateTime.parse(map['addedDateTime']),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';

class Challenge {
  final String? id;
  final String name;
  final String status;
  final String number;
  final String place;
  final String type;
  final double kg;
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
    required this.counter,
    required this.serial,
    required this.totalCost,
    required this.addedDateTime,
  });

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'],
      name: map['name'],
      number: map['number'],
      place: map['place'],
      type: map['type'],
      kg: (map['kg'] as num).toDouble(), // Ensures int is converted to double
      counter: map['counter'],
      serial: map['serial'],
      totalCost: (map['totalCost'] as num).toDouble(), // Ensure totalCost is also a double
      addedDateTime: (map['addedDateTime'] as Timestamp).toDate(),
      status: map['status'],
    );
  }

  // factory Challenge.fromMap(Map<String, dynamic> map) {
  //   return Challenge(
  //     id: map['id'],
  //     name: map['name'],
  //     number: map['number'],
  //     place: map['place'],
  //     type: map['type'],
  //     kg: map['kg'],
  //     counter: map['counter'],
  //     serial: map['serial'],
  //     totalCost: map['totalCost'],
  //     addedDateTime: (map['addedDateTime'] as Timestamp).toDate(),
  //     status: map['status'],
  //   );
  // }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'number': number,
      'place': place,
      'type': type,
      'kg': kg,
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
      counter: counter ?? this.counter,
      serial: serial ?? this.serial,
      totalCost: totalCost ?? this.totalCost,
      addedDateTime: addedDateTime ?? this.addedDateTime, status: status ?? this.status,
    );
  }
}
