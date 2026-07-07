import 'category.dart';
import 'destination_image.dart';
import 'review.dart';

class Destination {
  final int id;
  final int categoryId;
  final String name;
  final String description;
  final String location;
  final String? district;       // Kecamatan
  final String? village;        // Desa
  final String? howToGetThere;  // Cara Menuju Lokasi
  final double? latitude;
  final double? longitude;
  final Category? category;
  final List<DestinationImage>? images;
  final List<Review>? reviews;

  Destination({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.location,
    this.district,
    this.village,
    this.howToGetThere,
    this.latitude,
    this.longitude,
    this.category,
    this.images,
    this.reviews,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: json['id'],
      categoryId: json['category_id'],
      name: json['name'],
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      district: json['district'],
      village: json['village'],
      howToGetThere: json['how_to_get_there'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      images: json['images'] != null
          ? (json['images'] as List).map((i) => DestinationImage.fromJson(i)).toList()
          : null,
      reviews: json['reviews'] != null
          ? (json['reviews'] as List).map((i) => Review.fromJson(i)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'location': location,
      'district': district,
      'village': village,
      'how_to_get_there': howToGetThere,
      'latitude': latitude,
      'longitude': longitude,
      'category': category?.toJson(),
      'images': images?.map((i) => i.toJson()).toList(),
      'reviews': reviews?.map((i) => i.toJson()).toList(),
    };
  }

  double get averageRating {
    if (reviews == null || reviews!.isEmpty) return 0.0;
    double sum = 0;
    for (var review in reviews!) {
      sum += review.rating;
    }
    return sum / reviews!.length;
  }
}
