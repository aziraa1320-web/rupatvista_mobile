import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/destination.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/custom_text_field.dart';
import '../../core/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class DestinationDetailScreen extends StatefulWidget {
  final Destination destination;

  const DestinationDetailScreen({super.key, required this.destination});

  @override
  State<DestinationDetailScreen> createState() => _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final destProvider = Provider.of<DestinationProvider>(context, listen: false);
    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    
    await destProvider.fetchDestinationDetail(widget.destination.id);
    await reviewProvider.fetchReviews(widget.destination.id);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showAddReviewSheet() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      Helpers.showAuthRequiredDialog(context);
      return;
    }

    final commentController = TextEditingController();
    double currentRating = 5.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Tulis Ulasan', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 24),
              
              const Text('Rating:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Center(
                child: RatingBar.builder(
                  initialRating: currentRating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => const Icon(Icons.star_rounded, color: AppTheme.accentColor),
                  onRatingUpdate: (rating) {
                    currentRating = rating;
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              CustomTextField(
                label: 'Komentar',
                hint: 'Bagaimana pengalaman Anda di sini?',
                controller: commentController,
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    if (commentController.text.trim().isEmpty) {
                      Helpers.showSnackBar(context, 'Komentar tidak boleh kosong', isError: true);
                      return;
                    }
                    
                    Navigator.pop(context); // Close sheet
                    
                    try {
                      await Provider.of<ReviewProvider>(context, listen: false).createReview(
                        widget.destination.id,
                        currentRating,
                        commentController.text.trim(),
                      );
                      if (mounted) {
                        Helpers.showSnackBar(context, 'Ulasan berhasil ditambahkan');
                        _loadData(); // Reload detail to update average rating
                      }
                    } catch (e) {
                      if (mounted) {
                        Helpers.showSnackBar(context, e.toString(), isError: true);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text('Kirim Ulasan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get full destination data if available, otherwise use basic one
    final provider = Provider.of<DestinationProvider>(context);
    final destination = provider.selectedDestination?.id == widget.destination.id 
        ? provider.selectedDestination! 
        : widget.destination;

    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final reviewProvider = Provider.of<ReviewProvider>(context);

    final isFavorite = favoriteProvider.isFavorite(destination.id);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
        : CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: AppTheme.primaryColor,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFavorite ? Colors.redAccent : Colors.white,
                      ),
                      onPressed: () {
                        if (!authProvider.isLoggedIn) {
                          Helpers.showAuthRequiredDialog(context);
                          return;
                        }
                        favoriteProvider.toggleFavorite(destination.id);
                      },
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      destination.images != null && destination.images!.isNotEmpty
                          ? Hero(
                              tag: 'dest_image_${destination.id}',
                              child: CachedNetworkImage(
                                imageUrl: Helpers.getImageUrl(destination.images!.first.imageUrl),
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(color: Colors.grey.shade300),
                      // Bottom gradient for smooth transition
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppTheme.backgroundColor.withValues(alpha: 0.8),
                                AppTheme.backgroundColor,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama destinasi - full width
                      Text(
                        destination.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textPrimaryColor,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Lokasi & Rating dalam satu baris
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded,
                              color: AppTheme.primaryColor.withValues(alpha: 0.8),
                              size: 18),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              destination.location,
                              style: const TextStyle(
                                  color: AppTheme.textSecondaryColor, fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppTheme.accentColor, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  destination.averageRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      if (destination.category != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            destination.category!.name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 24),
                      
                      // Info Grid (Kecamatan, Desa)
                      if (destination.district != null || destination.village != null) ...[
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              if (destination.district != null)
                                Expanded(
                                  child: _buildInfoItem(Icons.map_outlined, 'Kecamatan', destination.district!),
                                ),
                              if (destination.district != null && destination.village != null)
                                Container(width: 1, height: 40, color: Colors.grey.shade200),
                              if (destination.village != null)
                                Expanded(
                                  child: _buildInfoItem(Icons.home_work_outlined, 'Desa', destination.village!),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Description
                      Text('Deskripsi', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text(
                        destination.description.isNotEmpty ? destination.description : 'Tidak ada deskripsi tersedia.',
                        style: TextStyle(height: 1.8, fontSize: 15, color: AppTheme.textSecondaryColor.withValues(alpha: 0.9)),
                      ),
                      
                      const SizedBox(height: 32),

                      // Cara Menuju Lokasi
                      if (destination.howToGetThere != null && destination.howToGetThere!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.directions_car_rounded, color: AppTheme.primaryColor, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Text('Cara Menuju Lokasi', style: Theme.of(context).textTheme.titleMedium),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                destination.howToGetThere!,
                                style: TextStyle(height: 1.6, color: AppTheme.textSecondaryColor),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                      
                      // Gallery
                      if (destination.images != null && destination.images!.length > 1) ...[
                        Text('Galeri', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: destination.images!.length,
                            itemBuilder: (context, index) {
                              return Container(
                                margin: const EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: CachedNetworkImage(
                                    imageUrl: Helpers.getImageUrl(destination.images![index].imageUrl),
                                    width: 140,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                      
                      const Divider(),
                      const SizedBox(height: 24),
                      
                      // Reviews Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text('Ulasan ', style: Theme.of(context).textTheme.titleLarge),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${reviewProvider.reviews.length}',
                                  style: const TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: _showAddReviewSheet,
                            icon: const Icon(Icons.add_comment_rounded, size: 18),
                            label: const Text('Tulis Ulasan'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.primaryColor,
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      if (reviewProvider.isLoading)
                        const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                      else if (reviewProvider.reviews.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.rate_review_outlined, size: 48, color: Colors.grey.shade300),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada ulasan',
                                style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: reviewProvider.reviews.length,
                          itemBuilder: (context, index) {
                            final review = reviewProvider.reviews[index];
                            final isOwnReview = authProvider.user?.id == review.userId;
                            
                            return ReviewTile(
                              review: review,
                              showDelete: isOwnReview,
                              onDelete: isOwnReview ? () async {
                                try {
                                  await reviewProvider.deleteReview(review.id, destination.id);
                                  _loadData();
                                } catch (e) {
                                  if (mounted) {
                                    Helpers.showSnackBar(context, e.toString(), isError: true);
                                  }
                                }
                              } : null,
                            );
                          },
                        ),
                        
                      const SizedBox(height: 100), // Padding for bottom FAB
                    ],
                  ),
                ),
              ),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final lat = destination.latitude;
          final lng = destination.longitude;
          
          Uri url;
          if (lat != null && lng != null) {
            // Jika ada koordinat, gunakan geo link (lebih akurat)
            url = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(destination.name)})');
          } else {
            // Cari berdasarkan nama destinasi di Google Maps
            url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(destination.name + ' Pulau Rupat')}');
          }
          
          try {
            final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
            if (!launched && mounted) {
              // Fallback ke Google Maps web
              final webUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(destination.name + ' Pulau Rupat')}');
              await launchUrl(webUrl, mode: LaunchMode.externalApplication);
            }
          } catch (e) {
            if (mounted) {
              Helpers.showSnackBar(context, 'Tidak dapat membuka peta: $e', isError: true);
            }
          }
        },
        icon: const Icon(Icons.directions_rounded),
        label: const Text('Lihat Rute', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
  
  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.secondaryColor, size: 24),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
