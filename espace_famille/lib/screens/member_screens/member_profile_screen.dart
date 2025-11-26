import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/about_us_screen.dart';
import 'package:espace_famille/screens/notification_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class _MemberProfileData {
  final Member member;
  final List<Household> households;
  final bool isCurrentUser;

  _MemberProfileData({required this.member, required this.households, required this.isCurrentUser});
}

class MemberProfileScreen extends StatefulWidget {
  final String? memberId;

  const MemberProfileScreen({super.key, this.memberId});

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  final MemberService _memberService = MemberService();
  final SharedService _sharedService = SharedService();

  Future<_MemberProfileData?>? _memberFuture;
  String? _targetMemberId;

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) {
        _ensureMemberFuture(screenContext.member.id, context);

        final theme = Theme.of(context);
        final bool isDarkMode = theme.brightness == Brightness.dark;

        return Scaffold(
          //backgroundColor:
          //    isDarkMode ? theme.scaffoldBackgroundColor : Colors.cyan.shade50,
          appBar: AppBar(
            title: const Text('Mon profil'),
            backgroundColor: Colors.cyan,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          body: FutureBuilder<_MemberProfileData?>(
            future: _memberFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.cyan));
              }

              if (snapshot.hasError) {
                return _buildErrorState(context);
              }

              final profileData = snapshot.data;
              if (profileData == null) {
                return _buildEmptyState(context);
              }

              final member = profileData.member;
              final birthdayText = DateFormat('d MMMM yyyy', Intl.getCurrentLocale()).format(member.birthday);
              final bool isBirthday = _isBirthdayToday(member.birthday);
              final currentHouseholds = context.read<CurrentUserProvider>().getAllHouseHolds;
              final sharedHouseholds = profileData.isCurrentUser
                  ? <Household>[]
                  : profileData.households.where((h) => currentHouseholds.any((c) => c.id == h.id)).toList();

              return RefreshIndicator(
                color: Colors.cyan,
                onRefresh: _refreshMember,
                child: profileData.isCurrentUser
                    ? _buildProfileContent(context, member, profileData.households, isDarkMode, birthdayText, isBirthday)
                    : _buildVisitorProfile(context, member, sharedHouseholds, isDarkMode, birthdayText),
              );
            },
          ),
        );
      },
    );
  }

  void _ensureMemberFuture(String userId, BuildContext context) {
    final targetMemberId = widget.memberId ?? userId;

    if (_targetMemberId != targetMemberId || _memberFuture == null) {
      _targetMemberId = targetMemberId;
      _memberFuture = _loadMemberProfile(context, targetMemberId, userId);
    }
  }

  Future<void> _refreshMember() async {
    if (_targetMemberId == null) return;
    final future = _loadMemberProfile(context, _targetMemberId!, context.read<CurrentUserProvider>().member?.id ?? '');
    setState(() {
      _memberFuture = future;
    });
    await future;
  }

  Future<_MemberProfileData?> _loadMemberProfile(BuildContext context, String targetMemberId, String currentUserId) async {
    final member = await _memberService.getMember(targetMemberId);

    if (member == null) return null;

    final bool isCurrentUser = targetMemberId == currentUserId;
    final households = isCurrentUser ? context.read<CurrentUserProvider>().getAllHouseHolds : await _sharedService.getUserhouseholds(userId: targetMemberId);

    return _MemberProfileData(member: member, households: households, isCurrentUser: isCurrentUser);
  }

  Widget _buildProfileContent(
    BuildContext context,
    Member member,
    List<Household> households,
    bool isDarkMode,
    String birthdayText,
    bool isBirthday,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      children: [
        _buildHeaderCard(context, member, birthdayText),
        if (isBirthday) ...[const SizedBox(height: 18), _buildBirthdayBanner(member)],
        const SizedBox(height: 22),
        _buildDescriptionCard(context, member, isDarkMode),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _buildHouseholdsSection(households, isDarkMode)),
            const SizedBox(width: 16),
            Expanded(child: _buildNotificationsCard(context, isDarkMode)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildAboutUsCard(context, isDarkMode)),
            const SizedBox(width: 16),
            Expanded(child: _buildEditProfileCard(context, isDarkMode)),
          ],
        ),
        const SizedBox(height: 22),
        _buildHighlightsSection(isDarkMode),
        const SizedBox(height: 22),
        _buildLogoutCard(context, isDarkMode),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildVisitorProfile(
    BuildContext context,
    Member member,
    List<Household> sharedHouseholds,
    bool isDarkMode,
    String birthdayText,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      children: [
        _buildHeaderCard(context, member, birthdayText),
        const SizedBox(height: 22),
        _buildDescriptionCard(context, member, isDarkMode),
        const SizedBox(height: 22),
        _buildSharedHouseholdsCard(sharedHouseholds, isDarkMode),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildHeaderCard(BuildContext context, Member member, String birthdayText) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.cyan.shade400, Colors.cyan.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 12))],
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
                  boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: ClipOval(child: SizedBox(height: 116, width: 116, child: _buildProfileImage(member))),
              ),
              const SizedBox(height: 16),
              Text(
                member.username,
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
                      birthdayText,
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
        color: Colors.cyan.shade100,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.cyan.shade300, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          const Icon(Icons.celebration, color: Colors.cyan, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Joyeuse anniversaire ${member.username} !',
              style: TextStyle(color: Colors.cyan.shade900, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, Member member, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;
    final description = member.profileDescr.trim().isEmpty
        ? 'Ajoute une petite description pour que ta famille apprenne à mieux te connaître.'
        : member.profileDescr.trim();

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: Colors.cyan.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'À propos de moi',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isDarkMode ? Colors.cyan.shade200 : Colors.cyan,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            description,
            style:
                Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: isDarkMode ? Colors.grey[100] : Colors.grey[800], height: 1.5) ??
                TextStyle(color: isDarkMode ? Colors.grey[100] : Colors.grey[800], fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildHouseholdsSection(List<Household> households, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.house_rounded, color: Colors.cyan.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Mes foyers',
                style: TextStyle(
                  color: isDarkMode ? Colors.cyan.shade200 : Colors.cyan.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (households.isEmpty)
            Text(
              'Aucun foyer trouvé pour le moment.',
              style: TextStyle(color: Colors.grey.shade600),
            )
          else
            ...households.map(
              (household) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.cyan.withOpacity(0.12),
                      child: Icon(Icons.home, color: Colors.cyan.shade700),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            household.name,
                            style: TextStyle(
                              color: isDarkMode ? Colors.grey[100] : Colors.grey[900],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (household.code.isNotEmpty)
                            Text(
                              'Code: ${household.code}',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHighlightsSection(bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;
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
        boxShadow: [
          if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_mosaic, color: Colors.cyan.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Petits clins d’œil',
                style: TextStyle(
                  color: isDarkMode ? Colors.cyan.shade200 : Colors.cyan.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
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
      backgroundColor: Colors.cyan.withOpacity(0.12),
      avatar: Icon(icon, color: Colors.cyan.shade600, size: 20),
      label: Text(
        label,
        style: TextStyle(color: Colors.cyan.shade800, fontWeight: FontWeight.w600),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off, color: Colors.cyan.shade400, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Oups ! Impossible de charger le profil.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _refreshMember,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, foregroundColor: Colors.white),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_search, color: Colors.cyan.shade400, size: 52),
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

  Widget _buildProfileImage(Member member) {
    final placeholder = Image.asset('assets/images/cat_profile_img.jpg', fit: BoxFit.cover);

    if (member.profileImgUrl.isEmpty) {
      return placeholder;
    }

    return Image.network(
      member.profileImgUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan.shade200)),
          ),
        );
      },
    );
  }

  Widget _buildSharedHouseholdsCard(List<Household> sharedHouseholds, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_2, color: Colors.cyan.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Foyers en commun',
                style: TextStyle(
                  color: isDarkMode ? Colors.cyan.shade200 : Colors.cyan.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (sharedHouseholds.isEmpty)
            Text(
              'Aucun foyer en commun pour le moment.',
              style: TextStyle(color: Colors.grey.shade600),
            )
          else
            Column(
              children: sharedHouseholds
                  .map(
                    (household) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.cyan.withOpacity(0.12),
                            child: Icon(Icons.home_work_outlined, color: Colors.cyan.shade700),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              household.name,
                              style: TextStyle(
                                color: isDarkMode ? Colors.grey[100] : Colors.grey[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard(BuildContext context, bool isDarkMode) {
    return _buildActionCard(
      context,
      isDarkMode: isDarkMode,
      icon: Icons.notifications_active,
      iconColor: Colors.green,
      title: 'Notifications',
      subtitle: 'Consulte les alertes et rappels de ta famille.',
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen())),
    );
  }

  Widget _buildAboutUsCard(BuildContext context, bool isDarkMode) {
    return _buildActionCard(
      context,
      isDarkMode: isDarkMode,
      icon: Icons.info_outline,
      iconColor: Colors.blueAccent,
      title: 'About Us',
      subtitle: 'Découvre la mission de ton espace famille.',
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutUsScreen())),
    );
  }

  Widget _buildEditProfileCard(BuildContext context, bool isDarkMode) {
    return _buildActionCard(
      context,
      isDarkMode: isDarkMode,
      icon: Icons.edit,
      iconColor: Colors.cyan,
      title: 'Edit My Profile',
      subtitle: 'Personnalise tes informations et ta photo.',
      onTap: () => Navigator.pushNamed(context, '/edit_profile'),
    );
  }

  Widget _buildLogoutCard(BuildContext context, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: Colors.redAccent.withOpacity(0.12),
          child: const Icon(Icons.exit_to_app, color: Colors.redAccent),
        ),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: () => _showLogoutDialog(context),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required bool isDarkMode,
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            if (!isDarkMode) BoxShadow(color: Colors.cyan.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: iconColor.withOpacity(0.12),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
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
              child: const Text('Cancel', style: TextStyle(color: Colors.cyan)),
            ),
            TextButton(
              onPressed: () async {
                final provider = context.read<CurrentUserProvider>();
                await provider.clear();
                NavigationService.navigateTo(SignInScreen(), navType: NavType.pushRemoveUntil);
              },
              child: const Text('Logout', style: TextStyle(color: Colors.cyan)),
            ),
          ],
        );
      },
    );
  }
}
