import 'user.dart';
import 'destination.dart';

class Review {
  final int id;
  final int userId;
  final int destinationId;
  final double rating;
  final String comment;
  final User? user;
  final Destination? destination;
  final DateTime? createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.destinationId,
    required this.rating,
    required this.comment,
    this.user,
    this.destination,
    this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      userId: json['user_id'],
      destinationId: json['destination_id'],
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      comment: json['comment'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      destination: json['destination'] != null ? Destination.fromJson(json['destination']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'destination_id': destinationId,
      'rating': rating,
      'comment': comment,
      'user': user?.toJson(),
      'destination': destination?.toJson(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
