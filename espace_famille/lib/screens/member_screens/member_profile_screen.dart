import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/about_us_screen.dart';
import 'package:espace_famille/screens/household_screens/household_profile_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_edit_screen.dart';
import 'package:espace_famille/screens/notification_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/loading_circle.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

class MemberProfileScreen extends StatefulWidget {
  final String? memberId;

  const MemberProfileScreen({super.key, this.memberId});

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  Member? _otherMember;
  final MemberService _memberService = MemberService();
  final HouseholdService _householdService = HouseholdService();
  List<Household> _otherMemberHouseholds = [];
  List<Household> _currentMemberHouseholds = [];
  List<Household> _sharedMemberHouseholds = [];
  final MaterialColor _screenColor = Colors.red;
  final ButtonsBusyGate _gate = ButtonsBusyGate();

  @override
  void dispose() {
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) {
        return Scaffold(
          appBar: SharedAppBar(
            title: 'Mon profil',
            backgroundColor: _screenColor,
            titleColor: Colors.white,
            currentMember: screenContext.member,
            connectionState: screenContext.connectionCheck,
            showProfileAction: false,
          ),
          body: RefreshIndicator(
            color: _screenColor,
            onRefresh: _refreshMember,
            child: Builder(
              builder: (_) {
                if (widget.memberId == null || widget.memberId == screenContext.member.id) {
                  return _buildCurrentMemberProfile(screenContext: screenContext);
                }
                return _buildOtherMemberProfile(screenContext: screenContext);
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _refreshMember() async {
    setState(() {});
  }

  Future<Member?> _loadOtherMember(BuildContext context, String targetMemberId, Member currentUser) async {
    _otherMember = await _memberService.getMember(targetMemberId);

    if (_otherMember == null) return null;
    final member = _otherMember!;
    _otherMemberHouseholds = await _householdService.getMemberHouseholds(memberId: targetMemberId);
    _currentMemberHouseholds = await _householdService.getMemberHouseholds(memberId: currentUser.id);
    _sharedMemberHouseholds = _otherMemberHouseholds
        .where((h) => _currentMemberHouseholds.any((c) => c.id == h.id))
        .toList();
    return Member(
      id: member.id,
      username: member.username,
      birthday: member.birthday,
      profileImgUrl: member.profileImgUrl,
      profileDescr: member.profileDescr,
    );
  }

  Widget _buildCurrentMemberProfile({required BaseContext screenContext}) {
    final member = screenContext.member;

    return CustomFutureBuilder(
      future: _householdService.getMemberHouseholds(memberId: screenContext.member.id),
      hasErrorWidget: _buildErrorState(),
      widgetToShow: (memberHouseholds) {
        _currentMemberHouseholds = memberHouseholds;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            _buildHeaderCard(screenContext),
            if (_isBirthdayToday(member.birthday)) ...[const SizedBox(height: 18), _buildBirthdayBanner(member)],
            const SizedBox(height: 22),
            _buildDescriptionCard(screenContext),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(child: _buildCurrentMemberHouseholdsSection()),
                const SizedBox(width: 16),
                Expanded(child: _buildNotificationsCard()),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildAboutUsCard()),
                const SizedBox(width: 16),
                Expanded(child: _buildEditProfileCard()),
              ],
            ),
            const SizedBox(height: 22),
            _buildHighlightsSection(),
            const SizedBox(height: 22),
            _buildLogoutCard(),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }

  Widget _buildOtherMemberProfile({required BaseContext screenContext}) {
    if (widget.memberId == null) {
      return _buildErrorState();
    }

    return CustomFutureBuilder(
      future: _loadOtherMember(context, widget.memberId!, screenContext.member),
      hasErrorWidget: _buildOtherMemberErrorState(),
      widgetToShow: (member) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          _buildHeaderCard(screenContext),
          const SizedBox(height: 22),
          _buildDescriptionCard(screenContext),
          const SizedBox(height: 22),
          _buildSharedHouseholdsCard(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BaseContext screenContext) {
    final member = _otherMember ?? screenContext.member;
    String memberNameToDisplay = member.username;
    if (member.displayName.trim() != "") {
      memberNameToDisplay = member.displayName;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_screenColor.shade400, _screenColor.shade200],
              stops: [0.5, 3],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 12))],
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(0.4)),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                //child: ClipOval(child: SizedBox(height: 116, width: 116, child: _buildProfileImage(member))),
                child: ImageDisplay(imageUrl: member.profileImgUrl, size: 116, ovalShaped: true),
              ),
              const SizedBox(height: 16),
              Text(
                memberNameToDisplay,
                textAlign: TextAlign.center,
                style:
                    Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold) ??
                    const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(24)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cake, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      Helpers().formatDate(member.birthday, inText: true),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(top: -14, left: 22, child: Icon(Icons.family_restroom, color: Colors.white.withOpacity(0.28), size: 48)),
        Positioned(bottom: -16, right: 36, child: Icon(Icons.star_rounded, color: Colors.white.withOpacity(0.35), size: 42)),
      ],
    );
  }

  Widget _buildBirthdayBanner(Member member) {
    return Container(
      decoration: BoxDecoration(
        color: _screenColor.shade100,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _screenColor.shade300, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(Icons.celebration, color: _screenColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Joyeuse anniversaire ${member.username} !',
              style: TextStyle(color: _screenColor.shade900, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BaseContext screenContext) {
    final cardColor = Colors.white;
    final member = _otherMember ?? screenContext.member;
    final hasDescription = member.profileDescr.trim().isNotEmpty;
    final description = hasDescription
        ? member.profileDescr.trim()
        : 'Ajoute une petite description pour que ta famille apprenne à mieux te connaître.';
    final canAddDescription = _otherMember == null && !hasDescription;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: canAddDescription ? () => _showDescriptionDialog(screenContext) : null,
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 10))],
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: _screenColor.shade400, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'À propos de moi',
                    style:
                        Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: _screenColor, fontWeight: FontWeight.w700) ??
                        TextStyle(color: _screenColor, fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  if (canAddDescription) ...[
                    const Spacer(),
                    Icon(Icons.edit_outlined, color: _screenColor.shade300, size: 20),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                description,
                style:
                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: hasDescription ? Colors.grey[800] : Colors.grey[600],
                      height: 1.5,
                    ) ??
                    TextStyle(color: hasDescription ? Colors.grey[800] : Colors.grey[600], fontSize: 14, height: 1.5),
              ),
              if (canAddDescription)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Ajoute une description en appuyant sur ce bloc.',
                    style: TextStyle(color: _screenColor.shade400, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDescriptionDialog(BaseContext screenContext) async {
    final formKey = GlobalKey<FormState>();
    final descriptionController = TextEditingController();
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Ajoute une description'),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: descriptionController,
                  maxLength: 80,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Parle un peu de toi...', border: OutlineInputBorder()),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'La description ne peut pas être vide';
                    if (text.length > 80) return 'Maximum 80 caractères';
                    return null;
                  },
                ),
              ),
              actions: [
                MainButton(
                  busyGate: _gate,
                  onPressed: isSaving
                      ? null
                      : () async {
                          Navigator.of(dialogContext).pop();
                        },
                  buttonLabel: 'Annuler',
                  mainButton: false,
                  foregroundColor: _screenColor,
                  backgroundColor: Colors.grey.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                  borderRadius: 12,
                ),
                MainButton(
                  busyGate: _gate,
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setStateDialog(() => isSaving = true);
                          final description = descriptionController.text.trim();
                          final updatedMember = Member(
                            id: screenContext.member.id,
                            username: screenContext.member.username,
                            displayName: screenContext.member.displayName,
                            profileDescr: description,
                            profileImgUrl: screenContext.member.profileImgUrl,
                            birthday: screenContext.member.birthday,
                            lastHouseholdSelected: screenContext.member.lastHouseholdSelected,
                          );

                          await _memberService.updateMemberProfile(
                            updatedMember: updatedMember,
                            currentImgUrl: screenContext.member.profileImgUrl,
                          );
                          screenContext.member.profileDescr = description;

                          if (mounted) {
                            setState(() {});
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(const SnackBar(content: Text('Description ajoutée !')));
                          }
                        },
                  buttonLabel: isSaving ? 'Enregistrement...' : 'Enregistrer',
                  icon: isSaving ? LoadingCircle(color: Colors.white, size: 20) : const Icon(Icons.save_rounded),
                  backgroundColor: _screenColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                  borderRadius: 12,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCurrentMemberHouseholdsSection() {
    final cardColor = Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.house_rounded, color: _screenColor.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Mes foyers',
                style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_currentMemberHouseholds.isEmpty)
            Text('Aucun foyer', style: TextStyle(color: Colors.grey.shade600))
          else
            ..._currentMemberHouseholds.map(
              (household) => GestureDetector(
                onTap: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => HouseholdProfileScreen(household: household))),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ImageDisplay(imageUrl: household.imgUrl, ovalShaped: true, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(household.name, style: TextStyle(color: Colors.grey[900])),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHighlightsSection() {
    final cardColor = Colors.white;
    final List<Widget> chips = [
      _buildFunChip(Icons.fastfood_outlined, 'Mes aliments favoris'),
      _buildFunChip(Icons.rocket_launch, "Membre de l'espace famille"),
      _buildFunChip(Icons.people_alt_outlined, 'Mes proches'),
      _buildFunChip(Icons.pending_outlined, 'Option à déterminer'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_mosaic, color: _screenColor.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Petits clins d’œil',
                style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 12, children: chips),
        ],
      ),
    );
  }

  Widget _buildFunChip(IconData icon, String label) {
    return Chip(
      backgroundColor: _screenColor.withOpacity(0.12),
      avatar: Icon(icon, color: _screenColor.shade600, size: 20),
      label: Text(
        label,
        style: TextStyle(color: _screenColor.shade800, fontWeight: FontWeight.w600),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: _screenColor.shade50),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: _screenColor.shade400, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Oups ! Impossible de charger le profil.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            MainButton(
              busyGate: _gate,
              onPressed: () async => _refreshMember(),
              icon: const Icon(Icons.refresh),
              buttonLabel: 'Réessayer',
              backgroundColor: _screenColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              borderRadius: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherMemberErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_search, color: _screenColor.shade400, size: 52),
            const SizedBox(height: 16),
            const Text(
              'Profil introuvable pour le moment.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Reviens un peu plus tard ou crée ton profil pour que toute la famille en profite !',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool _isBirthdayToday(DateTime birthday) {
    final now = DateTime.now();
    return birthday.month == now.month && birthday.day == now.day;
  }

  Widget _buildSharedHouseholdsCard() {
    final cardColor = Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_2, color: _screenColor.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Foyers en commun',
                style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_sharedMemberHouseholds.isEmpty)
            Text('Aucun foyer en commun pour le moment.', style: TextStyle(color: Colors.grey.shade600))
          else
            Column(
              children: _sharedMemberHouseholds
                  .map(
                    (household) => GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HouseholdProfileScreen(household: household)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: _screenColor.withOpacity(0.12),
                              child: Icon(Icons.home_work_outlined, color: _screenColor.shade700),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                household.name,
                                style: TextStyle(color: Colors.grey[900], fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard() {
    return _buildActionCard(
      icon: Icons.notifications_active,
      iconColor: _screenColor,
      title: 'Notifications',
      subtitle: 'Consulte les alertes et rappels de ta famille.',
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen())),
    );
  }

  Widget _buildAboutUsCard() {
    return _buildActionCard(
      icon: Icons.info_outline,
      iconColor: _screenColor,
      title: 'About Us',
      subtitle: 'Découvre la mission de ton espace famille.',
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutUsScreen())),
    );
  }

  Widget _buildEditProfileCard() {
    return _buildActionCard(
      icon: Icons.person,
      iconColor: _screenColor,
      title: 'Edit Profile',
      subtitle: 'Personnalise tes informations et ta photo.',
      onTap: () => pushScreen(context, screen: MemberProfileEditScreen()),
    );
  }

  Widget _buildLogoutCard() {
    final cardColor = Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: Colors.redAccent.withOpacity(0.12),
          child: const Icon(Icons.exit_to_app, color: Colors.redAccent),
        ),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: () => _showLogoutDialog(),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final cardColor = Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade800, height: 1.45)),
            ],
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel', style: TextStyle(color: _screenColor)),
            ),
            TextButton(
              onPressed: () async {
                final provider = context.read<CurrentUserProvider>();
                await provider.clear();
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SignInScreen()), (route) => false);
              },
              child: Text('Logout', style: TextStyle(color: _screenColor)),
            ),
          ],
        );
      },
    );
  }
}
