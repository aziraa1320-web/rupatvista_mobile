import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/empty_state.dart';
import '../../core/theme.dart';
import '../../widgets/loading_indicator.dart';
import '../../providers/destination_provider.dart';
import '../../models/destination.dart';

class FavoriteTab extends StatefulWidget {
  const FavoriteTab({super.key});

  @override
  State<FavoriteTab> createState() => _FavoriteTabState();
}

class _FavoriteTabState extends State<FavoriteTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isLoggedIn) {
        Provider.of<FavoriteProvider>(context, listen: false).fetchFavorites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Destinasi Favorit'),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.oceanGradient,
          ),
        ),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: !authProvider.isLoggedIn
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Belum Login',
              message: 'Silakan login terlebih dahulu untuk melihat daftar destinasi favorit Anda.',
              actionLabel: 'Login Sekarang',
              onAction: () {
                Navigator.pushNamed(context, AppRoutes.login);
              },
            )
          : Consumer<FavoriteProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.favorites.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: ShimmerCardList(itemCount: 3),
                  );
                }

                if (provider.favorites.isEmpty) {
                  return EmptyState(
                    icon: Icons.heart_broken_rounded,
                    title: 'Belum Ada Favorit',
                    message: 'Anda belum menambahkan destinasi apapun ke daftar favorit.',
                    actionLabel: 'Cari Destinasi',
                    onAction: () {
                      Navigator.pushNamed(context, AppRoutes.destinations);
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchFavorites(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: provider.favorites.length,
                    itemBuilder: (context, index) {
                      final favorite = provider.favorites[index];
                      if (favorite.destination == null) return const SizedBox.shrink();
                      
                      // Ambil full destination dari DestinationProvider agar data images termuat
                      final destProvider = Provider.of<DestinationProvider>(context, listen: false);
                      final fullDest = destProvider.destinations.cast<Destination?>().firstWhere(
                        (d) => d?.id == favorite.destinationId,
                        orElse: () => null,
                      );
                      final destinationToShow = fullDest ?? favorite.destination!;

                      return DestinationCard(
                        destination: destinationToShow,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.destinationDetail,
                            arguments: destinationToShow,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
