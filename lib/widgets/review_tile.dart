import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/review.dart';
import '../utils/helpers.dart';
import '../core/theme.dart';

class ReviewTile extends StatelessWidget {
  final Review review;
  final bool showDelete;
  final VoidCallback? onDelete;

  const ReviewTile({
    super.key,
    required this.review,
    this.showDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final userName = review.user?.name ?? 'Pengguna Anonim';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: AppTheme.oceanGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    if (review.createdAt != null)
                      Text(
                        Helpers.formatDate(review.createdAt!),
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                      ),
                  ],
                ),
              ),
              if (showDelete && onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor, size: 22),
                  onPressed: onDelete,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 16),
          RatingBarIndicator(
            rating: review.rating,
            itemBuilder: (context, index) => const Icon(Icons.star_rounded, color: AppTheme.accentColor),
            itemCount: 5,
            itemSize: 20.0,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: const TextStyle(
              height: 1.6,
              color: AppTheme.textPrimaryColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
