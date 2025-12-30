import 'dart:math';

import 'package:espace_famille/models/home/home_block.dart';
import 'package:espace_famille/screens/home_page_screens/quick_action_item.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/home_page_repository.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/home_blocks/home_block_factory.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../generated/l10n.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  final HomePageRepository _repository = HomePageRepository();
  final HomeBlockFactory _homeBlockFactory = HomeBlockFactory();
  late Future<List<HomeBlock>> _blocksFuture;
  final ButtonsBusyGate _gate = ButtonsBusyGate();

  Future<void> _onRefresh() async {
    // Trigger a new load and wait for the fresh future to complete so the
    // `RefreshIndicator` shows its progress until data arrives.
    setState(_loadBlocks);
    await _blocksFuture;
  }

  @override
  void initState() {
    super.initState();
    _loadBlocks();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp, // Optional
    ]);
  }

  @override
  void dispose() {
    _gate.dispose();
    super.dispose();
  }

  void _loadBlocks() {
    // Keep the randomizer creation inside the repository to ensure each reload
    // can reshuffle the non-priority blocks.
    _blocksFuture = _repository.loadBlocks(random: Random());
  }

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) => Scaffold(
        appBar: SharedAppBar(
          title: S.of(context).appBarHomePageTitle,
          showProfileAction: true,
          connectionState: screenContext.connectionCheck,
          currentMember: screenContext.member,
        ),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: Colors.redAccent,
          child: FutureBuilder<List<HomeBlock>>(
            future: _blocksFuture,
            builder: (BuildContext context, AsyncSnapshot<List<HomeBlock>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Reuse the shimmer already present in the project to indicate
                // loading while blocks are fetched and materialized.
                return ShimmerLoadingState(
                  loadingTriggerValue: true,
                  shimmerToShow: ShimmerToShow.homePageShimmer,
                  widgetToShow: () => const SizedBox.shrink(),
                );
              }

              if (snapshot.hasError) {
                // Show a gentle error state with a retry CTA so the user can
                // re-attempt network calls without leaving the page.
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  children: <Widget>[
                    _buildHeader(context),
                    const SizedBox(height: 12),
                    _buildErrorCard(context, snapshot.error),
                  ],
                );
              }

              final List<HomeBlock> blocks = snapshot.data ?? <HomeBlock>[];

              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: _buildHeader(context),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.separated(
                      itemCount: blocks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      // The factory returns the correct visual representation
                      // for each block key while keeping layout concerns here.
                      itemBuilder: (BuildContext context, int index) => _homeBlockFactory.build(blocks[index]),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildQuickActions(context),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const <Widget>[
              Icon(Icons.favorite, color: Colors.redAccent, size: 18),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Astuce famille : profitez des offres avant leur fin de semaine.',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    double spaceBetween = 8;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        QuickActionItem(
          icon: Icons.rice_bowl,
          onTap: () => _showSnackBar(context, 'Ajouter un aliment rapidement'),
          background: Colors.white,
          foreground: Colors.red,
        ),
        SizedBox(width: spaceBetween),
        QuickActionItem(
          icon: Icons.diversity_2,
          onTap: () => _showSnackBar(context, 'Créer un post pour le foyer'),
          foreground: Colors.cyan,
          background: Colors.white,
        ),
        SizedBox(width: spaceBetween),
        QuickActionItem(
          icon: Icons.event_available,
          onTap: () => _showSnackBar(context, 'Action rapide à venir'),
          background: Colors.white,
          foreground: Colors.green,
        ),
        SizedBox(width: spaceBetween),
        QuickActionItem(
          icon: Icons.lightbulb_outline,
          onTap: () => _showSnackBar(context, 'Action rapide à venir'),
          background: Colors.white,
          foreground: Colors.green,
        ),
      ],
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.redAccent));
  }

  Widget _buildErrorCard(BuildContext context, Object? error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: const <Widget>[
              Icon(Icons.cloud_off, color: Colors.redAccent),
              SizedBox(width: 8),
              Text('Impossible de charger la page', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Un souci réseau est survenu. Touchez pour réessayer.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: MainButton(
              busyGate: _gate,
              onPressed: () async => _onRefresh(),
              buttonLabel: 'Réessayer',
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              borderRadius: 12,
            ),
          ),
          if (error != null) Text('$error', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
        ],
      ),
    );
  }
}
