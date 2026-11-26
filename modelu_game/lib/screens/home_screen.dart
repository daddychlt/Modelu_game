import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';
import '../widgets/daily_challenge_card.dart';
import '../widgets/badge_bientot.dart';
import '../widgets/level_info_widget.dart';
import '../widgets/mascot_progress_widget.dart';
import '../widgets/glass_bottom_nav_bar.dart';
import '../routes/fade_page_route.dart';
import 'settings_screen.dart';
import '../routes/slide_right_page_route.dart';
import 'shop_screen.dart';
import 'profile_screen.dart';
import 'quests_screen.dart';
import 'collection_screen.dart';
import 'map_screen.dart';
import '../models/world_model.dart';
import '../services/user_repository.dart';
import '../services/quest_repository.dart'; // 👈 NOUVEAU
import '../models/user_profile_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: UserRepository.listenToProfile(),
      builder: (context, Box box, _) {
        // 👇 NOUVEAU : 2ème ValueListenableBuilder pour les quêtes
        return ValueListenableBuilder(
          valueListenable: QuestRepository.listenToQuests(),
          builder: (context, Box questBox, _) {
            // Récupération du profil complet
            final UserProfile profile = UserRepository.getProfile();

            // Récupération du monde actuel
            final WorldData currentWorld = allWorlds.firstWhere(
              (w) => w.id == profile.currentWorldId,
              orElse: () => allWorlds.first,
            );

            // Calculs d'affichage
            final double progression =
                (profile.currentLevelId / currentWorld.totalLevels).clamp(0.0, 1.0);
            final String worldNameDisplay =
                'Monde ${currentWorld.id} · ${currentWorld.name.replaceAll('\n', ' ')}';

            // 👇 NOUVEAU : calcul du dot clignotant
            final bool showQuestsNotification =
                QuestRepository.hasQuestsNotification();

            return Scaffold(
              extendBody: true,

              body: Stack(
                children: [
                  // --- IMAGE DE FOND ---
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/home_background.png',
                      fit: BoxFit.cover,
                    ),
                  ),

                  // --- CONTENU DE L'ÉCRAN ---
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        _buildTopBar(context, profile.coins),
                        const Spacer(flex: 1),

                        // --- MASCOTTE ET PROGRESSION ---
                        MascotProgressWidget(
                          mascotte: Image.asset(
                            currentWorld.illustrationPath,
                            width: 160,
                            height: 160,
                            fit: BoxFit.contain,
                          ),
                          progression: progression,
                        ),

                        const SizedBox(height: 15),

                        // --- INFOS DU MONDE ET NIVEAU ---
                        LevelInfoWidget(
                          icone: Image.asset(
                            'assets/images/location_icon.png',
                            width: 65,
                            height: 65,
                            fit: BoxFit.contain,
                          ),
                          monde: worldNameDisplay,
                          niveau: 'Niveau ${profile.currentLevelId}',
                        ),

                        const SizedBox(height: 25),

                        _buildPlayButton(context, profile),

                        const SizedBox(height: 12),

                        _buildMapButton(context),

                        const SizedBox(height: 25),

                        // --- DÉFI DU JOUR ---
                        DailyChallengeCard(
                          icone: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF7A00).withOpacity(0.5),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/calendar_icon.png',
                              width: 28,
                              height: 28,
                              fit: BoxFit.contain,
                            ),
                          ),
                          titre: 'Défi du jour',
                          complement: BadgeBientot(
                            text: 'Bientôt',
                            icone: Image.asset(
                              'assets/images/clock_icon.png',
                              width: 30,
                              height: 30,
                              fit: BoxFit.contain,
                            ),
                            card: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF7043), Color(0xFF8E24AA)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const Spacer(flex: 2),
                      ],
                    ),
                  ),
                ],
              ),

              // --- BARRE DE NAVIGATION EN VERRE ---
              bottomNavigationBar: GlassBottomNavBar(
                // 👇 NOUVEAU : on passe le flag de notification
                showQuestsNotification: showQuestsNotification,
                onTap: (index) {
                  if (index == 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QuestsScreen()),
                    );
                  } else if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ShopScreen()),
                    );
                  } else if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CollectionScreen()),
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, int coins) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/coin_icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Text(
                '$coins',
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    SlideRightPageRoute(page: const SettingsScreen()),
                  );
                },
                child: const Icon(Icons.settings, color: AppColors.white, size: 26),
              ),
              const SizedBox(width: 15),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                child: const Icon(Icons.person_outline, color: AppColors.white, size: 28),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton(BuildContext context, UserProfile profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            FadePageRoute(
              page: GameScreen(
                worldId: profile.currentWorldId,
                levelId: profile.currentLevelId,
              ),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          height: 65,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFFD49A00),
                offset: Offset(0, 5),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 8),
                blurRadius: 10,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'JOUER',
            style: AppTextStyles.buttonText.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: GestureDetector(
        onTap: () {
          final profile = UserRepository.getProfile();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MapScreen(
                worldId: profile.currentWorldId,
              ),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                offset: const Offset(0, 4),
                blurRadius: 8,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/map_icon.png',
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.map_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Voir la carte',
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Positioned(
                right: 16,
                child: Image.asset(
                  'assets/images/arrow_right.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}