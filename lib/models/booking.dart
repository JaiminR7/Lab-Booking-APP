import 'package:flutter/material.dart';

class Booking {
  String id;
  String labName;
  String equipment;
  DateTime date; // only date part used
  TimeOfDay startTime;
  TimeOfDay endTime;
  String purpose;
  String requester;
  String? supportingDoc;
  String status; // Pending / Approved / Rejected

  Booking({
    required this.id,
    required this.labName,
    required this.equipment,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.purpose,
    required this.requester,
    this.supportingDoc,
    this.status = 'Pending',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'labName': labName,
    'equipment': equipment,
    'date': date.toIso8601String(),
    'start': '${startTime.hour}:${startTime.minute}',
    'end': '${endTime.hour}:${endTime.minute}',
    'purpose': purpose,
    'requester': requester,
    'supportingDoc': supportingDoc,
    'status': status,
  };

  factory Booking.fromJson(Map<String, dynamic> j) {
    final startParts = (j['start'] as String).split(':');
    final endParts = (j['end'] as String).split(':');
    return Booking(
      id: j['id'] as String,
      labName: j['labName'] as String,
      equipment: j['equipment'] as String,
      date: DateTime.parse(j['date'] as String),
      startTime: TimeOfDay(
        hour: int.parse(startParts[0]),
        minute: int.parse(startParts[1]),
      ),
      endTime: TimeOfDay(
        hour: int.parse(endParts[0]),
        minute: int.parse(endParts[1]),
      ),
      purpose: j['purpose'] as String,
      requester: j['requester'] as String,
      supportingDoc: j['supportingDoc'] as String?,
      status: j['status'] as String? ?? 'Pending',
    );
  }
}
