import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/user_repository.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _bgController;
  late Animation<double> _bgScaleAnimation;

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

    _bgScaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );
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
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgScaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bgScaleAnimation.value,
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

          Column(
            children: [
              _buildTopBar(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAnimatedItem(
                        start: 0.0,
                        end: 0.2,
                        child: _buildSectionTitle('GAGNER DES PIÈCES'),
                      ),
                      const SizedBox(height: 10),
                      _buildAnimatedItem(
                        start: 0.1,
                        end: 0.3,
                        child: _buildVideoAdCard(context),
                      ),
                      
                      const SizedBox(height: 25),

                      _buildAnimatedItem(
                        start: 0.2,
                        end: 0.4,
                        child: _buildSectionTitle('PACKS DE PIÈCES'),
                      ),
                      const SizedBox(height: 10),
                      
                      _buildAnimatedItem(
                        start: 0.25,
                        end: 0.45,
                        child: _buildCoinPackCard(
                          context,
                          amount: '200',
                          subtitle: 'Pour débuter',
                          price: '1,99 €',
                          imagePath: 'assets/images/coin_icon2.png',
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildAnimatedItem(
                        start: 0.35,
                        end: 0.55,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _buildCoinPackCard(
                              context,
                              amount: '600',
                              subtitle: 'Le plus choisi',
                              price: '4,99 €',
                              isPopular: true,
                              imagePath: 'assets/images/coin_icon3.png',
                            ),
                            Positioned(
                              top: -8,
                              right: 20,
                              child: _PulsingBadge(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF5252),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFF5252).withOpacity(0.4),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      )
                                    ],
                                  ),
                                  child: Text(
                                    'Populaire',
                                    style: AppTextStyles.subtitle.copyWith(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildAnimatedItem(
                        start: 0.45,
                        end: 0.65,
                        child: _buildCoinPackCard(
                          context,
                          amount: '1 500',
                          subtitle: 'Meilleure valeur',
                          price: '9,99 €',
                          imagePath: 'assets/images/coin_icon4.png',
                        ),
                      ),

                      const SizedBox(height: 25),

                      _buildAnimatedItem(
                        start: 0.55,
                        end: 0.75,
                        child: _buildSectionTitle('PACKS D\'AIDES'),
                      ),
                      const SizedBox(height: 10),

                      _buildAnimatedItem(
                        start: 0.6,
                        end: 0.8,
                        child: _buildHelpPackCard(
                          context,
                          title: 'Pack Découverte',
                          description: '10 aides de chaque type',
                          price: '2,99 €',
                          icon: Icons.lightbulb_outline,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildAnimatedItem(
                        start: 0.7,
                        end: 0.9,
                        child: _buildHelpPackCard(
                          context,
                          title: 'Pack Expert',
                          description: '50 aides de chaque type',
                          price: '6,99 €',
                          icon: Icons.auto_fix_high,
                        ),
                      ),

                      const SizedBox(height: 25),

                      _buildAnimatedItem(
                        start: 0.8,
                        end: 1.0,
                        child: _buildRemoveAdsCard(context),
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
  }

  // --- WIDGET : BARRE DU HAUT (Modifiée) ---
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
                'Boutique',
                style: AppTextStyles.title.copyWith(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 44), // Pour équilibrer l'espace avec le bouton
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.subtitle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.primary.withOpacity(0.8), 
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildVideoAdCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Regarder une vidéo',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '+30 pièces, facultatif',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _PressableButton(
            onTap: () async {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pub en cours... (Simulation)'),
                duration: Duration(seconds: 2),
              ),
            );
            
            await UserRepository.simulateAdForCoins();
            
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('+30 pièces !'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFD49A00),
                    offset: Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Text(
                'Gratuit',
                style: AppTextStyles.buttonText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinPackCard(
    BuildContext context, {
    required String amount,
    required String subtitle,
    required String price,
    required String imagePath,
    bool isPopular = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPopular ? Border.all(color: AppColors.secondary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _FloatingImage(imagePath: imagePath),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 14,
                    color: AppColors.primary.withOpacity(0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
          _buildYellowPriceButton(context, price),
        ],
      ),
    );
  }

  Widget _buildHelpPackCard(
    BuildContext context, {
    required String title,
    required String description,
    required String price,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.primary, size: 26),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  description,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 14,
                    color: AppColors.primary.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          
          _buildYellowPriceButton(context, price),
        ],
      ),
    );
  }

  Widget _buildRemoveAdsCard(BuildContext context) {
    return _PressableButton(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Achat : Supprimer les pubs')),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.block, color: Colors.redAccent, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Supprimer les pubs',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Text(
              '2,99 €',
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYellowPriceButton(BuildContext context, String price) {
    return _PressableButton(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Achat initié pour : $price')),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFD49A00),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          price,
          style: AppTextStyles.buttonText.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// WIDGET : BOUTON RETOUR 3D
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
        duration: _isPressed ? const Duration(milliseconds: 100) : const Duration(milliseconds: 500),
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

// =====================================================================
// WIDGETS ANNEXES
// =====================================================================
class _FloatingImage extends StatefulWidget {
  final String imagePath;
  const _FloatingImage({required this.imagePath});

  @override
  State<_FloatingImage> createState() => _FloatingImageState();
}

class _FloatingImageState extends State<_FloatingImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Image.asset(
        widget.imagePath,
        width: 70,
        height: 70,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _PulsingBadge extends StatefulWidget {
  final Widget child;
  const _PulsingBadge({required this.child});

  @override
  State<_PulsingBadge> createState() => _PulsingBadgeState();
}

class _PulsingBadgeState extends State<_PulsingBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: widget.child,
    );
  }
}

class _PressableButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _PressableButton({required this.child, required this.onTap});

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton> {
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
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}