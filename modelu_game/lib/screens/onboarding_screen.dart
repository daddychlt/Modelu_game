import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'world_intro_screen.dart'; // 👈 IMPORT
import '../models/world_model.dart'; // 👈 IMPORT

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // --- DONNÉES DES SLIDES ---
  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Bienvenue sur\nModelu !',
      'description': 'Découvre le mot caché derrière des images. Un jeu de rébus magique et relaxant.',
      'image': 'assets/images/mascot.png', 
      'icon': Icons.auto_awesome,
    },
    {
      'title': 'Comment jouer ?',
      'description': 'Observe les indices, trouve le mot et sélectionne les bonnes lettres sur le clavier.',
      'image': 'assets/images/omboarding2.png', 
      'icon': Icons.touch_app,
    },
    {
      'title': 'Progresse et\nCollectionne',
      'description': 'Gagne des étoiles, débloque des mondes et personnalise ton aventure avec des mascottes !',
      'image': 'assets/images/omboarding3.png',
      'icon': Icons.explore,
    },
  ];

  void _onNext() async {
    if (_currentPage == _slides.length - 1) {
      await Hive.box('app_settings').put('isFirstLaunch', false);
      // On marque aussi que l'intro du monde 1 a été vue
      await Hive.box('app_settings').put('world_1_intro_seen', true);
      
      if (mounted) {
        // 👇 ON LANCE L'INTRO DU MONDE 1 👇
        final world1 = allWorlds[0];
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => WorldIntroScreen(
              chapterNumber: world1.id,
              worldName: world1.name,
              description: world1.description,
              illustrationPath: world1.illustrationPath,
              backgroundImagePath: world1.backgroundImagePath,
              onStart: () {
                // Quand on clique sur Commencer, on va au Home
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              },
            ),
          ),
        );
      }
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // --- FOND ANIMÉ ---
          Positioned.fill(
            child: Image.asset(
              'assets/images/victory_background.png', 
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(0.3),
            ),
          ),

          // --- CONTENU ---
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    clipBehavior: Clip.none,
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      return _buildSlide(_slides[index], index); 
                    },
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index 
                            ? AppColors.secondary 
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                  child: GestureDetector(
                    onTap: _onNext,
                    child: Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(16),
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
                        _currentPage == _slides.length - 1 ? 'C\'EST PARTI !' : 'SUIVANT',
                        style: AppTextStyles.buttonText.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> slide, int index) {
    final hasScreenshotFrame = index == 1 || index == 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          clipBehavior: Clip.none, 
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hasScreenshotFrame)
                    Transform.rotate(
                      angle: -0.02, 
                      child: Container(
                        width: 290, 
                        height: 460,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const ui.Color(0xFF575D79), width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 25,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          slide['image'], 
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 240,
                      width: 240,
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(slide['image'], fit: BoxFit.contain),
                    ),

                  const SizedBox(height: 25), 
                  
                  Text(
                    slide['title'],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title.copyWith(
                      fontSize: 32,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  Text(
                    slide['description'],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                      height: 1.5,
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