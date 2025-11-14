import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MemberProfileScreen extends StatefulWidget {
  const MemberProfileScreen({super.key});

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  final MemberService _memberService = MemberService();
  Future<Member?>? _memberFuture;
  String? _currentUserId;

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) {
        _ensureMemberFuture(screenContext.member.id);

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
          body: FutureBuilder<Member?>(
            future: _memberFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.cyan),
                );
              }

              if (snapshot.hasError) {
                return _buildErrorState(context);
              }

              final member = snapshot.data;
              if (member == null) {
                return _buildEmptyState(context);
              }

              return RefreshIndicator(
                color: Colors.cyan,
                onRefresh: _refreshMember,
                child: _buildProfileContent(context, member, isDarkMode),
              );
            },
          ),
        );
      },
    );
  }

  void _ensureMemberFuture(String userId) {
    if (_currentUserId != userId || _memberFuture == null) {
      _currentUserId = userId;
      _memberFuture = _memberService.getMember(userId);
    }
  }

  Future<void> _refreshMember() async {
    if (_currentUserId == null) return;
    final future = _memberService.getMember(_currentUserId!);
    setState(() {
      _memberFuture = future;
    });
    await future;
  }

  Widget _buildProfileContent(
      BuildContext context, Member member, bool isDarkMode) {
    final birthdayText = DateFormat('d MMMM yyyy', Intl.getCurrentLocale())
        .format(member.anniversary);
    final bool isBirthday = _isBirthdayToday(member.anniversary);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      children: [
        _buildHeaderCard(context, member, birthdayText),
        if (isBirthday) ...[
          const SizedBox(height: 18),
          _buildBirthdayBanner(member),
        ],
        const SizedBox(height: 22),
        _buildDescriptionCard(context, member, isDarkMode),
        const SizedBox(height: 22),
        _buildStatsRow(member, isDarkMode),
        const SizedBox(height: 22),
        _buildHighlightsSection(member, isDarkMode),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildHeaderCard(
      BuildContext context, Member member, String birthdayText) {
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
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.25),
                blurRadius: 24,
                offset: const Offset(0, 12),
              )
            ],
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Icon(
                  Icons.auto_awesome,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: ClipOval(
                  child: SizedBox(
                    height: 116,
                    width: 116,
                    child: _buildProfileImage(member),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                member.username,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ) ??
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cake, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      birthdayText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -14,
          left: 22,
          child: Icon(
            Icons.family_restroom,
            color: Colors.white.withOpacity(0.28),
            size: 48,
          ),
        ),
        Positioned(
          bottom: -16,
          right: 36,
          child: Icon(
            Icons.star_rounded,
            color: Colors.white.withOpacity(0.35),
            size: 42,
          ),
        ),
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
              style: TextStyle(
                color: Colors.cyan.shade900,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(
      BuildContext context, Member member, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;
    final description = member.profileDescr.trim().isEmpty
        ? 'Ajoute une petite description pour que ta famille apprenne à mieux te connaître.'
        : member.profileDescr.trim();

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.cyan.withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded,
                  color: Colors.cyan.shade400, size: 24),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDarkMode ? Colors.grey[100] : Colors.grey[800],
                      height: 1.5,
                    ) ??
                TextStyle(
                  color: isDarkMode ? Colors.grey[100] : Colors.grey[800],
                  fontSize: 14,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Member member, bool isDarkMode) {
    return Row(
      children: [
        Expanded(
          child: _buildMiniInfoCard(
            icon: Icons.star_rounded,
            title: 'Étoiles reçues',
            value: member.avgStars.isNaN
                ? '0'
                : member.avgStars.toStringAsFixed(1),
            isDarkMode: isDarkMode,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMiniInfoCard(
            icon: Icons.house_rounded,
            title: 'Dernier foyer',
            value: (member.lastHouseholdSelected == null)
                ? 'À découvrir'
                : member.lastHouseholdSelected!.name,
            isDarkMode: isDarkMode,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required bool isDarkMode,
  }) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.cyan.withOpacity(0.14),
              blurRadius: 16,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.cyan.shade400, size: 28),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: isDarkMode ? Colors.cyan.shade200 : Colors.cyan.shade700,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: isDarkMode ? Colors.grey[100] : Colors.grey[800],
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightsSection(Member member, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.grey.shade900 : Colors.white;
    final List<Widget> chips = [
      _buildFunChip(Icons.family_restroom, 'Esprit de famille'),
      _buildFunChip(Icons.rocket_launch, 'Membre de la Space Famille'),
      _buildFunChip(Icons.emoji_emotions, 'Bonne humeur garantie'),
    ];

    if (member.avgStars >= 4) {
      chips.add(_buildFunChip(Icons.workspace_premium,
          'Superstar ${member.avgStars.toStringAsFixed(1)}★'));
    }

    if (member.profileDescr.trim().length > 50) {
      chips.add(_buildFunChip(Icons.chat_bubble, 'Grand raconteur'));
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.cyan.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_mosaic,
                  color: Colors.cyan.shade400, size: 24),
              const SizedBox(width: 12),
              Text(
                'Petits clins d’œil',
                style: TextStyle(
                  color:
                      isDarkMode ? Colors.cyan.shade200 : Colors.cyan.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: chips,
          ),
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
        style: TextStyle(
          color: Colors.cyan.shade800,
          fontWeight: FontWeight.w600,
        ),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
              ),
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
    final placeholder = Image.asset(
      'assets/images/cat_profile_img.jpg',
      fit: BoxFit.cover,
    );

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
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan.shade200),
            ),
          ),
        );
      },
    );
  }
}
