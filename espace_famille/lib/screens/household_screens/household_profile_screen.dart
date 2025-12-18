import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/household_screens/household_edit_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class HouseholdProfileScreen extends StatefulWidget {
  final Household? household;

  const HouseholdProfileScreen({super.key, this.household});

  @override
  State<HouseholdProfileScreen> createState() => _HouseholdProfileScreenState();
}

class _HouseholdProfileScreenState extends State<HouseholdProfileScreen> {
  final _screenColor = Colors.red;
  final _householdService = HouseholdService();
  final _memberService = MemberService();
  Household? _householdDetails;
  Household? _selectedHousehold;
  List<Household> _households = [];

  @override
  Widget build(BuildContext context) {
    return ScreenManager(
      screenToBuild: (screenContext) {
        final provider = Provider.of<CurrentUserProvider>(context);

        if (widget.household != null) {
          screenContext.household = widget.household!;
        }

        _households = provider.getAllHouseHolds.isNotEmpty ? provider.getAllHouseHolds : [screenContext.household];
        _selectedHousehold ??= widget.household ?? screenContext.household;
        final activeHousehold = _selectedHousehold ?? screenContext.household;

        // Keep screen context in sync with the selected household for downstream consumers
        screenContext.household = activeHousehold;

        return Scaffold(
          appBar: _buildAppBar(screenContext, activeHousehold),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade50, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              color: _screenColor,
              child: _buildHouseholdContent(screenContext, activeHousehold),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final updatedHousehold = await NavigationService.navigateTo(
                HouseholdEditScreen(household: _householdDetails ?? activeHousehold),
              );

              if (updatedHousehold is Household) {
                setState(() {
                  _householdDetails = updatedHousehold;
                });
              }
            },
            backgroundColor: _screenColor.shade400,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Modifier le ménage'),
          ),
          bottomNavigationBar: WidgetService().navigationBar(context, 2, setState),
        );
      },
    );
  }

  Widget _buildHouseholdContent(ScreenContext screenContext) {
    return StreamBuilder<Household?>(
      stream: _householdService.streamHousehold(screenContext.household.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting && _householdDetails == null) {
          return Center(child: WidgetService().loadingCircle(color: _screenColor));
        }

        final household = snapshot.data ?? _householdDetails ?? screenContext.household;
        _householdDetails = household;

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          children: [
            _buildHeaderCard(household),
            const SizedBox(height: 18),
            _buildMembersSection(household),
            const SizedBox(height: 16),
            _buildHouseholdCode(household),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(ScreenContext screenContext, Household activeHousehold) {
    return SharedAppBar(
      backgroundColor: _screenColor,
      widgetTitle: PopupMenuButton<Household>(
        onSelected: (selected) {
          setState(() {
            _selectedHousehold = selected;
            _householdDetails = null;
            screenContext.household = selected;
          });
        },
        itemBuilder: (context) {
          return _households
              .map(
                (household) => PopupMenuItem(
                  value: household,
                  child: Row(
                    children: [
                      ImageDisplay(imageUrl: household.imgUrl, ovalShaped: true, size: 24),
                      const SizedBox(width: 10),
                      Text(household.name),
                    ],
                  ),
                ),
              )
              .toList();
        },
        icon: Row(
          children: [
            ImageDisplay(imageUrl: activeHousehold.imgUrl, ovalShaped: true, size: 24),
            const SizedBox(width: 6),
            Text(
              'Family Space',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white),
          ],
        ),
      ),
      currentMember: screenContext.member,
      connectionState: screenContext.connectionCheck,
      title: 'Profil du ménage',
      titleColor: Colors.white,
      showLeading: true,
    );
  }

  Widget _buildHeaderCard(Household household) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_screenColor.shade400, _screenColor.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(0.35)),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: ImageDisplay(imageUrl: household.imgUrl, size: 120, ovalShaped: true),
              ),
              const SizedBox(height: 14),
              Text(
                household.name,
                style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold) ??
                    const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(24)),
                child: const Text(
                  'Gérez les informations partagées avec votre famille',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Positioned(top: -14, left: 20, child: Icon(Icons.house_rounded, color: Colors.white.withOpacity(0.26), size: 46)),
        Positioned(bottom: -16, right: 32, child: Icon(Icons.star_rounded, color: Colors.white.withOpacity(0.32), size: 40)),
      ],
    );
  }

  Widget _buildMembersSection(Household household) {
    return StreamBuilder<List<Member>>(
      stream: _memberService.streamHouseholdMembers(household.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }

        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final members = snapshot.data ?? [];

        if (isLoading && members.isEmpty) {
          return Center(child: WidgetService().loadingCircle(color: _screenColor));
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.people_outline, color: _screenColor.shade400),
                  const SizedBox(width: 10),
                  Text(
                    'Membres (${members.length})',
                    style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: _screenColor, fontWeight: FontWeight.w700) ??
                        TextStyle(color: _screenColor, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (members.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey.shade500),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Aucun membre pour le moment. Invitez votre famille à rejoindre ce ménage !',
                          style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: members.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isBirthday = _isBirthdayToday(member.birthday);
                    final memberName = member.displayName.trim().isEmpty ? member.username : member.displayName.trim();

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        leading: ImageDisplay(imageUrl: member.profileImgUrl, size: 52, ovalShaped: true),
                        title: Text(memberName, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('@${member.username}', style: TextStyle(color: Colors.grey.shade700)),
                            const SizedBox(height: 4),
                            Text('Anniversaire : ${Helpers().formatDate(member.birthday)}'),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isBirthday)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.cake_outlined, color: Colors.orange, size: 20),
                                  SizedBox(width: 4),
                                  Text('Aujourd\'hui', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
                                ],
                              )
                            else
                              Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
                          ],
                        ),
                        onTap: () => NavigationService.navigateTo(MemberProfileScreen(memberId: member.id)),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHouseholdCode(Household household) {
    if (household.code.trim().isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Icon(Icons.vpn_key_outlined, color: _screenColor.shade400),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Code du ménage', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  household.code,
                  style: TextStyle(letterSpacing: 1.4, color: Colors.grey.shade800, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: household.code));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié !')));
            },
            icon: const Icon(Icons.copy_outlined),
            color: _screenColor.shade400,
          ),
        ],
      ),
    );
  }

  bool _isBirthdayToday(DateTime birthday) {
    final now = DateTime.now();
    return birthday.day == now.day && birthday.month == now.month;
  }
}
