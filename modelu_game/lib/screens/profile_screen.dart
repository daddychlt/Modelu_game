import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../models/quest_model.dart';
import '../models/quest_definition_model.dart';
import '../services/user_repository.dart';
import '../services/quest_repository.dart';
import '../models/user_profile_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _bgController;

  // 👇 Liste des avatars disponibles. 
  // Il suffit d'ajouter les chemins d'images ici au fur et à mesure.
  static const List<String> _availableAvatars = [
    'assets/images/profile_avatars/user.png',
    'assets/images/profile_avatars/male_avatar.png',
    'assets/images/profile_avatars/female_avatar.png',
    // 'assets/images/profile_avatars/avatar_2.png',
    // 'assets/images/profile_avatars/avatar_3.png',
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entryController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  String _userTitle(int levelsCompleted) {
    if (levelsCompleted < 10) return 'Novice';
    if (levelsCompleted < 20) return 'Apprenti des Mots';
    if (levelsCompleted < 50) return 'Maître des Rébus';
    return 'Légende de la Nature';
  }

  Widget _buildAnimatedItem({
    required Widget child,
    required double start,
    required double end,
  }) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: UserRepository.listenToProfile(),
      builder: (context, Box box, _) {
        return ValueListenableBuilder(
          valueListenable: QuestRepository.listenToQuests(),
          builder: (context, Box questBox, _) {
            final UserProfile profile = UserRepository.getProfile();

            final int levelsCompleted = profile.levelStars.length;
            final int wordsFound = profile.levelStars.length;
            final int starsEarned = profile.totalStars;
            final int bestStreak = _getBestStreak();
            final int levelsWithoutHelp = profile.levelsWithoutHelp;
            final List<Quest> achievements =
                QuestRepository.getQuests(QuestCategory.achievement);

            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Stack(
                children: [
                  // --- FOND FLOUTÉ ANIMÉ ---
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _bgController,
                      builder: (context, child) {
                        final scale = 1.0 +
                            (Curves.easeInOut.transform(_bgController.value) *
                                0.1);
                        return Transform.scale(
                          scale: scale,
                          child: ImageFiltered(
                            imageFilter:
                                ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                            child: Image.asset(
                              'assets/images/victory_background.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // --- CONTENU ---
                  Column(
                    children: [
                      _buildTopBar(context),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 20,
                          ),
                          child: Column(
                            children: [
                              // 1. IDENTITÉ
                              _buildAnimatedItem(
                                start: 0.0,
                                end: 0.2,
                                child: _buildAvatarAndIdentity(
                                  context,
                                  profile,
                                  levelsCompleted,
                                ),
                              ),
                              const SizedBox(height: 20),
                              // 2. STATS LIGNE 1
                              _buildAnimatedItem(
                                start: 0.15,
                                end: 0.35,
                                child: Row(
                                  children: [
                                    _buildStatCard(
                                      value: levelsCompleted,
                                      label: 'niveaux',
                                      imagePath:
                                          'assets/images/icon_stat_flag.png',
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatCard(
                                      value: wordsFound,
                                      label: 'mots trouvés',
                                      imagePath:
                                          'assets/images/icon_stat_words.png',
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatCard(
                                      value: starsEarned,
                                      label: 'étoiles',
                                      imagePath:
                                          'assets/images/icon_stat_star.png',
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              // 3. STATS LIGNE 2
                              _buildAnimatedItem(
                                start: 0.3,
                                end: 0.5,
                                child: Row(
                                  children: [
                                    _buildStatCard(
                                      value: bestStreak,
                                      label: 'meilleure série',
                                      imagePath:
                                          'assets/images/icon_stat_flame.png',
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatCard(
                                      value: levelsWithoutHelp,
                                      label: 'sans aide',
                                      imagePath:
                                          'assets/images/icon_stat_brain.png',
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),
                              // 4. SUCCÈS
                              _buildAnimatedItem(
                                start: 0.45,
                                end: 0.65,
                                child: _buildAchievementsSection(
                                  context,
                                  achievements,
                                ),
                              ),
                              const SizedBox(height: 30),
                              // 5. SAUVEGARDE
                              _buildAnimatedItem(
                                start: 0.65,
                                end: 0.85,
                                child: _buildSaveProgressCard(context),
                              ),
                              const SizedBox(height: 30),
                              // 6. LIENS LÉGAUX
                              _buildAnimatedItem(
                                start: 0.85,
                                end: 1.0,
                                child: _buildLegalLinks(context),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  int _getBestStreak() {
    try {
      return QuestRepository.getBestStreak();
    } catch (_) {
      return 0;
    }
  }

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(
        top: topPadding + 12,
        bottom: 12,
        left: 20,
        right: 20,
      ),
      color: AppColors.primary,
      child: Row(
        children: [
          _Custom3DBackButton(
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Profil',
                style: AppTextStyles.title.copyWith(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildAvatarAndIdentity(
    BuildContext context,
    UserProfile profile,
    int levelsCompleted,
  ) {
    return Column(
      children: [
        _AvatarMascotCarousel(
          avatarPath: profile.avatarPath, // 👈 Passe l'avatar
          equippedMascot: profile.equippedMascot,
          onEditAvatar: () => _showAvatarPicker(context, profile.avatarPath), // 👈 Ouvre le sélecteur
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _showEditUsernameDialog(context, profile),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                profile.username,
                style: AppTextStyles.title.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.edit_rounded,
                size: 20,
                color: AppColors.primary.withOpacity(0.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
          ),
          child: Text(
            _userTitle(levelsCompleted),
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required int value,
    required String label,
    required String imagePath,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(imagePath, width: 30, height: 30, fit: BoxFit.contain),
            const SizedBox(height: 8),
            _AnimatedCounter(
              end: value,
              style: AppTextStyles.title.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsSection(
    BuildContext context,
    List<Quest> achievements,
  ) {
    final displayed = achievements.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Succès récents',
              style: AppTextStyles.title.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            GestureDetector(
              onTap: () => _showAllAchievements(context, achievements),
              child: Text(
                'Voir tout',
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: displayed.map((quest) {
              return Expanded(
                child: _buildAchievementBadgeFromQuest(quest),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementBadgeFromQuest(Quest quest) {
    final isUnlocked = quest.isCompleted;
    final imagePath = quest.badgePath ?? quest.iconPath;
    Widget image = Image.asset(
      imagePath,
      width: 65,
      height: 65,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(
        Icons.emoji_events_rounded,
        color: isUnlocked ? AppColors.secondary : Colors.grey,
        size: 40,
      ),
    );
    if (!isUnlocked) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
        child: Opacity(opacity: 0.3, child: image),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 65,
          height: 65,
          child: Center(child: image),
        ),
        const SizedBox(height: 8),
        Text(
          quest.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.subtitle.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isUnlocked ? AppColors.primary : Colors.grey.shade400,
          ),
        ),
      ],
    );
  }

  void _showAllAchievements(BuildContext context, List<Quest> achievements) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Tous les succès',
                    style: AppTextStyles.title.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: achievements.length,
                      itemBuilder: (context, index) {
                        return _buildAchievementBadgeFromQuest(
                          achievements[index],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSaveProgressCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sauvegarde ta progression',
            style: AppTextStyles.title.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aujourd\'hui elle reste sur ce téléphone.',
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 14,
              color: AppColors.primary.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fonctionnalité à venir (Firebase)...'),
                ),
              );
            },
            child: Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFD49A00),
                    offset: Offset(0, 5),
                    blurRadius: 0,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'Lier un compte',
                style: AppTextStyles.buttonText.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalLinks(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Politique de confidentialité...')),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Politique de confidentialité',
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  // --- DIALOG : Modifier le pseudo ---
  void _showEditUsernameDialog(BuildContext context, UserProfile profile) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => _EditUsernameDialog(
        initialUsername: profile.username,
      ),
    );
  }

  // 👇 NOUVEAU : BottomSheet de sélection d'avatar
  void _showAvatarPicker(BuildContext context, String currentAvatar) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Choisis ton avatar',
                    style: AppTextStyles.title.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemCount: _availableAvatars.length,
                      itemBuilder: (context, index) {
                        final avatarPath = _availableAvatars[index];
                        final isSelected = avatarPath == currentAvatar;

                        return GestureDetector(
                          onTap: () async {
                            await UserRepository.updateAvatar(avatarPath);
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.secondary
                                    : Colors.grey.shade300,
                                width: isSelected ? 4 : 2,
                              ),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color:
                                        AppColors.secondary.withOpacity(0.3),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                avatarPath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// WIDGET : CARROUSEL AVATAR + MASCOTTE
// =====================================================================
class _AvatarMascotCarousel extends StatefulWidget {
  final String avatarPath; // 👈 NOUVEAU
  final String equippedMascot;
  final VoidCallback onEditAvatar;

  const _AvatarMascotCarousel({
    required this.avatarPath, // 👈 NOUVEAU
    required this.equippedMascot,
    required this.onEditAvatar,
  });

  @override
  State<_AvatarMascotCarousel> createState() => _AvatarMascotCarouselState();
}

class _AvatarMascotCarouselState extends State<_AvatarMascotCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.35,
      initialPage: 0,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: PageView.builder(
        controller: _pageController,
        itemCount: 2,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _pageController,
            builder: (context, child) {
              double page = _pageController.initialPage.toDouble();
              if (_pageController.hasClients &&
                  _pageController.positions.length == 1 &&
                  _pageController.position.haveDimensions) {
                page = _pageController.page ?? page;
              }
              final double d = (page - index).abs().clamp(0.0, 1.0);
              final scale = 1.0 - (0.5 * d);
              final opacity = 1.0 - (0.7 * d);

              return Center(
                child: Transform.scale(
                  scale: scale,
                  child: Opacity(opacity: opacity, child: child),
                ),
              );
            },
            child: index == 0
                // --- AVATAR (Maintenant avec l'image !) ---
                ? Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EDF5),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        // 👇 Affiche l'image de l'avatar
                        child: ClipOval(
                          child: Image.asset(
                            widget.avatarPath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onEditAvatar,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  )
                // --- MASCOTTE ÉQUIPÉE ---
                : Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.secondary,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        widget.equippedMascot,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/mascot.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

// =====================================================================
// WIDGET : DIALOG DE MODIFICATION DU PSEUDO
// =====================================================================
class _EditUsernameDialog extends StatefulWidget {
  final String initialUsername;
  const _EditUsernameDialog({required this.initialUsername});

  @override
  State<_EditUsernameDialog> createState() => _EditUsernameDialogState();
}

class _EditUsernameDialogState extends State<_EditUsernameDialog> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _isSaving = false;

  static const int _minLength = 3;
  static const int _maxLength = 20;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUsername);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final trimmed = _controller.text.trim();

    if (trimmed.isEmpty) {
      setState(() => _errorText = 'Le pseudo ne peut pas être vide');
      return;
    }
    if (trimmed.length < _minLength) {
      setState(() => _errorText = 'Minimum $_minLength caractères');
      return;
    }
    if (trimmed == widget.initialUsername) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      await UserRepository.updateUsername(trimmed);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = 'Erreur lors de la sauvegarde';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Modifier le pseudo',
              style: AppTextStyles.title.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choisis un pseudo entre $_minLength et $_maxLength caractères.',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 13,
                color: AppColors.primary.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: _maxLength,
              enabled: !_isSaving,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                hintText: 'Ton pseudo',
                errorText: _errorText,
                counterText: '',
                filled: true,
                fillColor: AppColors.primary.withOpacity(0.05),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.error,
                    width: 1.5,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.error,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _isSaving ? null : () => Navigator.pop(context),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'ANNULER',
                        style: AppTextStyles.buttonText.copyWith(
                          fontSize: 14,
                          color: AppColors.primary.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _isSaving ? null : _save,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _isSaving
                            ? Colors.grey.shade300
                            : AppColors.secondary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _isSaving
                            ? []
                            : const [
                                BoxShadow(
                                  color: Color(0xFFD49A00),
                                  offset: Offset(0, 4),
                                  blurRadius: 0,
                                ),
                              ],
                      ),
                      alignment: Alignment.center,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : Text(
                              'ENREGISTRER',
                              style: AppTextStyles.buttonText.copyWith(
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// COMPTEUR ANIMÉ
// =====================================================================
class _AnimatedCounter extends StatelessWidget {
  final int end;
  final TextStyle style;
  final Duration duration;

  const _AnimatedCounter({
    required this.end,
    required this.style,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: end.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(value.toInt().toString(), style: style);
      },
    );
  }
}

// =====================================================================
// BOUTON RETOUR 3D
// =====================================================================
class _Custom3DBackButton extends StatefulWidget {
  final VoidCallback onTap;
  const _Custom3DBackButton({required this.onTap});

  @override
  State<_Custom3DBackButton> createState() => _Custom3DBackButtonState();
}

class _Custom3DBackButtonState extends State<_Custom3DBackButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.85 : 1.0,
        duration: _isPressed
            ? const Duration(milliseconds: 100)
            : const Duration(milliseconds: 500),
        curve: _isPressed ? Curves.easeIn : Curves.elasticOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                offset: Offset(0, _isPressed ? 1 : 4),
                blurRadius: _isPressed ? 2 : 6,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/icon_back_3d.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}