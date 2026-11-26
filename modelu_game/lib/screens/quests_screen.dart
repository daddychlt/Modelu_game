import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../models/quest_model.dart';
import '../models/quest_definition_model.dart';
import '../services/quest_repository.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _bgController;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    // 👇 NOUVEAU : marque tous les succès comme vus
    QuestRepository.markAchievementsAsSeen();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _entryController.dispose();
    _bgController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedItem({
    required Widget child,
    required double start,
    required double end,
  }) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(
        start.clamp(0.0, 1.0),
        end.clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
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

  // =====================================================================
  // CLAIM : Récupérer la récompense
  // =====================================================================
  Future<void> _handleClaim(BuildContext context, Quest quest) async {
    final messenger = ScaffoldMessenger.of(context);
    final success = await QuestRepository.claimReward(quest.id);

    if (!mounted) return;

    if (success) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('+${quest.reward} pièces récupérées !'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Impossible de récupérer cette récompense.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    (Curves.easeInOut.transform(_bgController.value) * 0.1);
                return Transform.scale(
                  scale: scale,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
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

              // --- TAB BAR ---
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(0.8)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.primary,
                  labelStyle: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                  unselectedLabelStyle: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Tous'),
                    Tab(text: 'Quotidiennes'),
                    Tab(text: 'Hebdo'),
                    Tab(text: 'Succès'),
                  ],
                ),
              ),

              // --- TAB BAR VIEW (données réelles) ---
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: QuestRepository.listenToQuests(),
                  builder: (context, Box box, _) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _buildAllTab(),
                        _buildCategoryList(QuestCategory.daily),
                        _buildCategoryList(QuestCategory.weekly),
                        _buildCategoryList(QuestCategory.achievement),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // ONGLET "TOUS" : Sections avec en-têtes
  // =====================================================================
  Widget _buildAllTab() {
    final dailyQuests = QuestRepository.getQuests(QuestCategory.daily);
    final weeklyQuests = QuestRepository.getQuests(QuestCategory.weekly);
    final achievements = QuestRepository.getQuests(QuestCategory.achievement);

    // Tri : on affiche d'abord les quêtes "récupérables", puis "en cours", puis "terminées"
    dailyQuests.sort(_sortQuests);
    weeklyQuests.sort(_sortQuests);
    achievements.sort(_sortQuests);

    int globalIndex = 0;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        if (dailyQuests.isNotEmpty) ...[
          _buildSectionHeader('🌞 Quotidiennes'),
          ...dailyQuests.map((quest) {
            final widget = _buildAnimatedItem(
              start: 0.1 + (globalIndex * 0.02),
              end: 0.3 + (globalIndex * 0.02),
              child: _QuestCard(
                quest: quest,
                onClaim: () => _handleClaim(context, quest),
              ),
            );
            globalIndex++;
            return widget;
          }),
        ],
        if (weeklyQuests.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSectionHeader('📅 Hebdomadaires'),
          ...weeklyQuests.map((quest) {
            final widget = _buildAnimatedItem(
              start: 0.1 + (globalIndex * 0.02),
              end: 0.3 + (globalIndex * 0.02),
              child: _QuestCard(
                quest: quest,
                onClaim: () => _handleClaim(context, quest),
              ),
            );
            globalIndex++;
            return widget;
          }),
        ],
        if (achievements.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSectionHeader('🏆 Succès'),
          ...achievements.map((quest) {
            final widget = _buildAnimatedItem(
              start: 0.1 + (globalIndex * 0.02),
              end: 0.3 + (globalIndex * 0.02),
              child: _QuestCard(
                quest: quest,
                onClaim: () => _handleClaim(context, quest),
              ),
            );
            globalIndex++;
            return widget;
          }),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  // Tri : canClaim > en cours > terminé
  int _sortQuests(Quest a, Quest b) {
    int rank(Quest q) {
      if (q.canClaim && q.reward > 0) return 0; // Récupérable (prioritaire)
      if (!q.isCompleted) return 1; // En cours
      return 2; // Terminé
    }

    return rank(a).compareTo(rank(b));
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 5),
      child: Text(
        title,
        style: AppTextStyles.title.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // =====================================================================
  // ONGLET PAR CATÉGORIE
  // =====================================================================
  Widget _buildCategoryList(QuestCategory category) {
    final quests = QuestRepository.getQuests(category);
    quests.sort(_sortQuests);

    if (quests.isEmpty) {
      return const Center(
        child: Text(
          "Aucune quête pour le moment.\nReviens plus tard !",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: quests.length,
      itemBuilder: (context, index) {
        final quest = quests[index];
        final start = 0.1 + (index * 0.05);
        final end = start + 0.3;

        return _buildAnimatedItem(
          start: start.clamp(0.0, 1.0),
          end: end.clamp(0.0, 1.0),
          child: _QuestCard(
            quest: quest,
            onClaim: () => _handleClaim(context, quest),
          ),
        );
      },
    );
  }

  // =====================================================================
  // TOP BAR
  // =====================================================================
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
                'Quêtes',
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
}

// =====================================================================
// WIDGET : CARTE DE QUÊTE (GLASSMORPHISM)
// =====================================================================
class _QuestCard extends StatelessWidget {
  final Quest quest;
  final VoidCallback onClaim;

  const _QuestCard({
    required this.quest,
    required this.onClaim,
  });

  // Couleur selon la rareté (pour les succès)
  Color? _rarityColor(Rarity? rarity) {
    switch (rarity) {
      case Rarity.common:
        return const Color(0xFFCD7F32); // Bronze
      case Rarity.rare:
        return const Color(0xFFB0B0B0); // Argent
      case Rarity.epic:
        return const Color(0xFFF4B41A); // Or
      case Rarity.legendary:
        return const Color(0xFF4FC3F7); // Diamant
      case null:
        return null;
    }
  }

  String? _rarityLabel(Rarity? rarity) {
    switch (rarity) {
      case Rarity.common:
        return 'BRONZE';
      case Rarity.rare:
        return 'ARGENT';
      case Rarity.epic:
        return 'OR';
      case Rarity.legendary:
        return 'DIAMANT';
      case null:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = quest.progressRatio;
    final isAchievement = quest.category == QuestCategory.achievement;
    final displayIcon = quest.badgePath ?? quest.iconPath;
    final rarityColor = _rarityColor(quest.rarity);
    final rarityLabel = _rarityLabel(quest.rarity);

    // 👇 Logique du bouton
    final showClaimButton = quest.canClaim && quest.reward > 0;
    final showCompletedBadge = quest.isCompleted && !showClaimButton;

    // 👇 Icône grisée si succès verrouillé
    final iconWidget = Image.asset(
      displayIcon,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.emoji_events_rounded,
        color: AppColors.primary.withOpacity(0.5),
        size: 28,
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showClaimButton
              ? AppColors.secondary
              : Colors.white.withOpacity(0.9),
          width: showClaimButton ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: showClaimButton
                ? AppColors.secondary.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
            blurRadius: showClaimButton ? 15 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. ICÔNE (grisée si succès verrouillé)
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isAchievement && rarityColor != null
                  ? rarityColor.withOpacity(0.15)
                  : AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
              border: isAchievement && rarityColor != null
                  ? Border.all(color: rarityColor, width: 2)
                  : null,
            ),
            padding: const EdgeInsets.all(12),
            child: isAchievement && !quest.isCompleted
                ? Opacity(
                    opacity: 0.4,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Colors.grey,
                        BlendMode.saturation,
                      ),
                      child: iconWidget,
                    ),
                  )
                : iconWidget,
          ),
          const SizedBox(width: 16),

          // 2. TEXTE + PROGRESSION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre + badge de rareté (succès)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        quest.title,
                        style: AppTextStyles.subtitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    if (isAchievement && rarityLabel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: rarityColor?.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          rarityLabel,
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: rarityColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  quest.description,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 12,
                    color: AppColors.primary.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 10),
                // Barre de progression
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      quest.isCompleted ? Colors.green : AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${quest.current} / ${quest.target}',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 3. RÉCOMPENSE + BOUTON
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (quest.reward > 0)
                Row(
                  children: [
                    Image.asset(
                      'assets/images/coin_icon.png',
                      width: 18,
                      height: 18,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.monetization_on,
                        size: 18,
                        color: Color(0xFFF4B41A),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${quest.reward}',
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                )
              else
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFF4B41A),
                  size: 24,
                ),
              const SizedBox(height: 10),

              // Bouton
              if (showClaimButton)
                GestureDetector(
                  onTap: onClaim,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFD49A00),
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      'RÉCUPÉRER',
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
              else if (showCompletedBadge)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'TERMINÉ',
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.blue.shade800,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'EN COURS',
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// BOUTON RETOUR 3D IMMERSIF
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
          curve: Curves.easeInOut,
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