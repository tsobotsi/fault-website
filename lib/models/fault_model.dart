import 'package:cloud_firestore/cloud_firestore.dart';

class FaultModel {
  final String id;
  final String type;
  final String description;
  final String location;
  final String photoUrl;
  final String status;
  final DateTime? createdAt;
  final String userId;
  final String userEmail;

  FaultModel({
    required this.id,
    required this.type,
    required this.description,
    required this.location,
    required this.photoUrl,
    required this.status,
    required this.createdAt,
    required this.userId,
    required this.userEmail,
  });

  factory FaultModel.fromMap(Map<String, dynamic> map, String documentId) {
    return FaultModel(
      id: documentId,
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      status: map['status'] ?? 'new',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'description': description,
      'location': location,
      'photoUrl': photoUrl,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'userId': userId,
      'userEmail': userEmail,
    };
  }

  FaultModel copyWith({
    String? id,
    String? type,
    String? description,
    String? location,
    String? photoUrl,
    String? status,
    DateTime? createdAt,
    String? userId,
    String? userEmail,
  }) {
    return FaultModel(
      id: id ?? this.id,
      type: type ?? this.type,
      description: description ?? this.description,
      location: location ?? this.location,
      photoUrl: photoUrl ?? this.photoUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}