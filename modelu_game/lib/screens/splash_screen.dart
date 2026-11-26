import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // <-- AJOUT
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart'; // <-- AJOUT

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          
          // 👇 VÉRIFICATION DU PREMIER LANCEMENT 👇
          final box = Hive.box('app_settings');
          final isFirstLaunch = box.get('isFirstLaunch', defaultValue: true);

          if (isFirstLaunch) {
            // Premier lancement : On montre l'onboarding
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const OnboardingScreen()),
            );
          } else {
            // Déjà lancé auparavant : On va direct à l'accueil
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
          // 👆 FIN DE LA VÉRIFICATION 👆
        }
      });

    _progressController.forward();
  }

  // ... Le reste du code du SplashScreen reste inchangé (build, dispose)
  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Garde ton design actuel du SplashScreen ici
    // ...
    return Scaffold(
      backgroundColor: AppColors.primary, 
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Image.asset('assets/images/logo.png', width: 300, fit: BoxFit.contain),
                ),
                const Spacer(flex: 4),
                Text(
                  'Chargement des niveaux...',
                  style: AppTextStyles.subtitle.copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 15),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, child) {
                      return Container(
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.loadingBarBg, 
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.loadingBarBorder, width: 2),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _progressController.value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}