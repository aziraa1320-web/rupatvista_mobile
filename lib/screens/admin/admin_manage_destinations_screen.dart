import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/destination.dart';
import '../../providers/destination_provider.dart';
import '../../utils/helpers.dart';
import '../../core/theme.dart';
import '../../widgets/loading_indicator.dart';

class AdminManageDestinationsScreen extends StatefulWidget {
  const AdminManageDestinationsScreen({super.key});

  @override
  State<AdminManageDestinationsScreen> createState() =>
      _AdminManageDestinationsScreenState();
}

class _AdminManageDestinationsScreenState
    extends State<AdminManageDestinationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DestinationProvider>(context, listen: false)
          .fetchDestinations();
    });
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, Destination destination) {
    showDialog(
      context: context,
      builder: (ctx) {
        bool isDeleting = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Konfirmasi Hapus'),
              content: Text(
                  'Apakah Anda yakin ingin menghapus data ini?\n\n"${destination.name}"'),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setState(() => isDeleting = true);
                          try {
                            await Provider.of<DestinationProvider>(context,
                                    listen: false)
                                .deleteDestination(destination.id);
                            if (mounted) {
                              Navigator.pop(ctx);
                              Helpers.showSnackBar(
                                  context, 'Destinasi berhasil dihapus');
                            }
                          } catch (e) {
                            if (mounted) {
                              Navigator.pop(ctx);
                              Helpers.showSnackBar(context, e.toString(),
                                  isError: true);
                            }
                          }
                        },
                  style:
                      ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
                  child: isDeleting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Hapus',
                          style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Kelola Destinasi', style: TextStyle(fontWeight: FontWeight.bold)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.oceanGradient)),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                Provider.of<DestinationProvider>(context, listen: false)
                    .fetchDestinations(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: AppTheme.textPrimaryColor),
                cursorColor: AppTheme.primaryColor,
                decoration: InputDecoration(
                  hintText: 'Cari destinasi...',
                  hintStyle: const TextStyle(color: AppTheme.textSecondaryColor),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            await Navigator.pushNamed(context, '/admin-destination-form');
            if (mounted) {
              Provider.of<DestinationProvider>(context, listen: false)
                  .fetchDestinations();
            }
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
      body: Consumer<DestinationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.destinations.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerCardList(itemCount: 4),
            );
          }

          final filtered = provider.destinations.where((d) {
            if (_searchQuery.isEmpty) return true;
            return d.name.toLowerCase().contains(_searchQuery) ||
                (d.category?.name.toLowerCase().contains(_searchQuery) ??
                    false) ||
                d.location.toLowerCase().contains(_searchQuery);
          }).toList();

          if (provider.destinations.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.landscape_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Belum ada destinasi',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada hasil untuk\n"$_searchQuery"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final destination = filtered[index];
              return _buildDestinationCard(context, destination);
            },
          );
        },
      ),
    );
  }

  Widget _buildDestinationCard(BuildContext context, Destination destination) {
    final imageUrl = destination.images?.isNotEmpty == true
        ? Helpers.getImageUrl(destination.images!.first.imageUrl)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Thumbnail foto
          ClipRRect(
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(16)),
            child: SizedBox(
              width: 100,
              height: 100,
              child: imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primaryColor)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: const Icon(Icons.landscape_rounded,
                            color: AppTheme.primaryColor, size: 32),
                      ),
                    )
                  : Container(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      child: const Icon(Icons.landscape_rounded,
                          color: AppTheme.primaryColor, size: 32),
                    ),
            ),
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimaryColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  if (destination.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        destination.category!.name,
                        style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: AppTheme.textSecondaryColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          destination.location,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondaryColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded,
                      color: AppTheme.primaryColor, size: 22),
                  onPressed: () async {
                    await Navigator.pushNamed(
                        context, '/admin-destination-form',
                        arguments: destination);
                    if (mounted) {
                      Provider.of<DestinationProvider>(context, listen: false)
                          .fetchDestinations();
                    }
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete_rounded,
                      color: AppTheme.errorColor, size: 22),
                  onPressed: () => _showDeleteDialog(context, destination),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
