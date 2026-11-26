import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // <-- AJOUT IMPORTANT
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  // Contrôleurs d'animation
  late AnimationController _entryController;
  late AnimationController _bgController;

  // États locaux des interrupteurs
  bool _isSoundOn = true;
  bool _isMusicOn = true;
  bool _isVibrationOn = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // --- 1. IMAGE DE FOND FLOUTÉE ET ANIMÉE ---
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                final scale = 1.0 + (Curves.easeInOut.transform(_bgController.value) * 0.1);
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

          // --- 2. CONTENU DE L'ÉCRAN ---
          Column(
            children: [
              _buildTopBar(context),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- SECTION AUDIO ---
                      _buildAnimatedItem(
                        start: 0.0,
                        end: 0.2,
                        child: _buildSectionTitle('Audio'),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.1,
                        end: 0.3,
                        child: _buildSettingItem(
                          imagePath: 'assets/images/icon_sound.png',
                          title: 'Sons',
                          trailing: _buildCustomSwitch(_isSoundOn, (val) => setState(() => _isSoundOn = val)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnimatedItem(
                        start: 0.2,
                        end: 0.4,
                        child: _buildSettingItem(
                          imagePath: 'assets/images/icon_music.png',
                          title: 'Musique',
                          trailing: _buildCustomSwitch(_isMusicOn, (val) => setState(() => _isMusicOn = val)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnimatedItem(
                        start: 0.3,
                        end: 0.5,
                        child: _buildSettingItem(
                          imagePath: 'assets/images/icon_vibration.png',
                          title: 'Vibrations',
                          trailing: _buildCustomSwitch(_isVibrationOn, (val) => setState(() => _isVibrationOn = val)),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // --- SECTION GÉNÉRAL ---
                      _buildAnimatedItem(
                        start: 0.4,
                        end: 0.6,
                        child: _buildSectionTitle('Général'),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.5,
                        end: 0.7,
                        child: _buildSettingItem(
                          imagePath: 'assets/images/icon_language.png',
                          title: 'Langue',
                          trailing: Text(
                            'Français',
                            style: AppTextStyles.subtitle.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // --- SECTION COMPTE & LÉGAL ---
                      _buildAnimatedItem(
                        start: 0.6,
                        end: 0.8,
                        child: _buildSectionTitle('Compte & Légal'),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.7,
                        end: 0.85,
                        child: _PressableContainer(
                          onTap: () {},
                          child: _buildSettingItem(
                            imagePath: 'assets/images/icon_restore.png',
                            title: 'Restaurer mes achats',
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnimatedItem(
                        start: 0.8,
                        end: 0.95,
                        child: _PressableContainer(
                          onTap: () {},
                          child: _buildSettingItem(
                            imagePath: 'assets/images/icon_privacy.png',
                            title: 'Politique de confidentialité',
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnimatedItem(
                        start: 0.9,
                        end: 1.0,
                        child: _buildSettingItem(
                          imagePath: 'assets/images/icon_version.png',
                          title: 'Version',
                          trailing: Text(
                            '0.1.0',
                            style: AppTextStyles.subtitle.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),

                      // 👇 --- SECTION DÉVELOPPEUR (TEMPORAIRE) --- 👇
                      const SizedBox(height: 25),
                      _buildAnimatedItem(
                        start: 0.9,
                        end: 1.0,
                        child: _buildSectionTitle('Développeur (Temp)'),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.95,
                        end: 1.0,
                        child: _PressableContainer(
                          onTap: () {
                            // Logique de reset
                            Hive.box('app_settings').put('isFirstLaunch', true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Onboarding réinitialisé ! Redémarre l\'app pour le voir.'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          },
                          child: _buildSettingItem(
                            imagePath: 'assets/images/icon_version.png', // Tu peux changer l'icône si besoin
                            title: 'Reset Onboarding (Dev)',
                            trailing: const Icon(
                              Icons.restart_alt,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.95,
                        end: 1.0,
                        child: _PressableContainer(
                          onTap: () {
                            // Logique de reset
                            Hive.box('app_settings').put('tutorialCompleted', false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Tutoriel réinitialisé ! Lance un niveau.'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          },
                          child: _buildSettingItem(
                            imagePath: 'assets/images/icon_version.png', // Tu peux changer l'icône si besoin
                            title: 'Reset Tutoriel (Dev)',
                            trailing: const Icon(
                              Icons.restart_alt,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ),
                      // 👆 ---------------------------------------- 👆
                      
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
  }

  // --- BARRE DU HAUT ---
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
      child: Center(
        child: Text(
          'Réglages',
          style: AppTextStyles.title.copyWith(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // --- TITRE DE SECTION ---
  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.subtitle.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.primary.withOpacity(0.6),
        letterSpacing: 1.2,
      ),
    );
  }

  // --- SWITCH PERSONNALISÉ ---
  Widget _buildCustomSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.white,
      activeTrackColor: AppColors.primary,
      inactiveThumbColor: AppColors.white,
      inactiveTrackColor: AppColors.primary.withOpacity(0.2),
    );
  }

  // --- LIGNE DE RÉGLAGE ---
  Widget _buildSettingItem({
    required String imagePath,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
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
        children: [
          Image.asset(
            imagePath,
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// =====================================================================
// WIDGET : CONTENEUR CLIQUABLE (Effet d'enfoncement)
// =====================================================================
class _PressableContainer extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _PressableContainer({required this.child, required this.onTap});

  @override
  State<_PressableContainer> createState() => _PressableContainerState();
}

class _PressableContainerState extends State<_PressableContainer> {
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
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}