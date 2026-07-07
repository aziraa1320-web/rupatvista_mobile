import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/destination_provider.dart';
import '../../providers/category_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state.dart';
import '../../core/theme.dart';
import '../../widgets/loading_indicator.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedCategoryId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DestinationProvider>(context, listen: false).fetchDestinations();
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Cari Destinasi'),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.heroGradient,
          ),
        ),
        foregroundColor: Colors.white,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: AppTheme.textPrimaryColor),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau lokasi...',
                  hintStyle: const TextStyle(color: AppTheme.textSecondaryColor),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Categories
          Consumer<CategoryProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading || provider.categories.isEmpty) {
                return const SizedBox.shrink();
              }
              
              return Container(
                height: 65,
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final isSelected = _selectedCategoryId == null;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategoryId = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isSelected ? AppTheme.primaryGradient : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              else
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                ),
                            ],
                            border: Border.all(
                              color: isSelected ? Colors.transparent : Colors.grey.shade200,
                            ),
                          ),
                          child: Text(
                            'Semua',
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }
                    
                    final category = provider.categories[index - 1];
                    return CategoryChip(
                      category: category,
                      isSelected: _selectedCategoryId == category.id,
                      onTap: () {
                        setState(() {
                          _selectedCategoryId = category.id;
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),
          
          // Destination List
          Expanded(
            child: Consumer<DestinationProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.destinations.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: ShimmerCardList(itemCount: 4),
                  );
                }

                // Filter logic
                var filtered = provider.destinations;
                
                // 1. Filter by category
                if (_selectedCategoryId != null) {
                  filtered = filtered.where((d) => d.categoryId == _selectedCategoryId).toList();
                }
                
                // 2. Filter by search query (name or location)
                if (_searchQuery.isNotEmpty) {
                  final query = _searchQuery.toLowerCase();
                  filtered = filtered.where((d) {
                    final nameMatch = d.name.toLowerCase().contains(query);
                    final locationMatch = d.location.toLowerCase().contains(query);
                    return nameMatch || locationMatch;
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Tidak Ditemukan',
                    message: 'Coba sesuaikan kata kunci pencarian atau filter kategori Anda.',
                    actionLabel: 'Hapus Filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _selectedCategoryId = null;
                      });
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchDestinations(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final destination = filtered[index];
                      return DestinationCard(
                        destination: destination,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.destinationDetail,
                            arguments: destination,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
