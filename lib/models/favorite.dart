import 'user.dart';
import 'destination.dart';

class Favorite {
  final int id;
  final int userId;
  final int destinationId;
  final User? user;
  final Destination? destination;

  Favorite({
    required this.id,
    required this.userId,
    required this.destinationId,
    this.user,
    this.destination,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'],
      userId: json['user_id'],
      destinationId: json['destination_id'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      destination: json['destination'] != null ? Destination.fromJson(json['destination']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'destination_id': destinationId,
      'user': user?.toJson(),
      'destination': destination?.toJson(),
    };
  }
}
