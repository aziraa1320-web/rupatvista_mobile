class DestinationImage {
  final int id;
  final int destinationId;
  final String imageUrl;

  DestinationImage({
    required this.id,
    required this.destinationId,
    required this.imageUrl,
  });

  factory DestinationImage.fromJson(Map<String, dynamic> json) {
    return DestinationImage(
      id: json['id'],
      destinationId: json['destination_id'],
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destination_id': destinationId,
      'image_url': imageUrl,
    };
  }
}
