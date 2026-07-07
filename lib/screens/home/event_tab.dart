import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/event_card.dart';
import '../../widgets/empty_state.dart';
import '../../core/theme.dart';
import '../../widgets/loading_indicator.dart';

class EventTab extends StatefulWidget {
  const EventTab({super.key});

  @override
  State<EventTab> createState() => _EventTabState();
}

class _EventTabState extends State<EventTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).fetchEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Event Budaya'),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.oceanGradient,
          ),
        ),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Consumer<EventProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.events.isEmpty) {
            return const ShimmerCardList(itemCount: 3);
          }

          if (provider.events.isEmpty) {
            return const EmptyState(
              icon: Icons.event_busy,
              title: 'Tidak Ada Event',
              message: 'Belum ada event budaya yang dijadwalkan saat ini.',
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchEvents(),
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: provider.events.length,
              itemBuilder: (context, index) {
                final event = provider.events[index];
                return EventCard(
                  event: event,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.eventDetail,
                      arguments: event,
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
