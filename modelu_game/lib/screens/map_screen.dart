import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../models/world_model.dart';
import 'world_intro_screen.dart';
import '../services/user_repository.dart';
import 'game_screen.dart';
import '../widgets/level_info_modal.dart';

// =====================================================================
// MODÈLE DE DONNÉES
// =====================================================================
class MapLevel {
  final int id;
  final double xPercent;
  final double yPercent;
  final int stars;
  final bool isUnlocked;
  final bool isCurrent;

  MapLevel({
    required this.id,
    required this.xPercent,
    required this.yPercent,
    this.stars = 0,
    this.isUnlocked = false,
    this.isCurrent = false,
  });
}

class MapScreen extends StatefulWidget {
  final int worldId;
  final int? previousLevelId;

  const MapScreen({super.key, required this.worldId, this.previousLevelId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  late int _currentWorldIndex;

  bool _isCardExpanded = true;
  Timer? _idleTimer;

  AnimationController? _mascotController;
  late List<MapLevel> levels;

  int? _animatedFromLevelId;

  static const double mapAspectRatio = 2.25;

  final List<List<double>> _world1Coords = [
    [0.91, 0.84],
    [0.72, 0.74],
    [0.38, 0.73],
    [0.16, 0.68],
    [0.42, 0.60],
    [0.72, 0.57],
    [0.92, 0.48],
    [0.60, 0.32],
    [0.24, 0.29],
    [0.26, 0.18],
    [0.60, 0.15],
    [0.80, 0.10],
    [0.45, 0.05],
    [0.65, 0.02],
    [0.90, 0.01],
  ];

  @override
  void initState() {
    super.initState();
    _currentWorldIndex = widget.worldId - 1;
    _animatedFromLevelId = widget.previousLevelId;

    _mascotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    levels = _generateLevels(allWorlds[_currentWorldIndex].id);

    final profile = UserRepository.getProfile();
    if (_animatedFromLevelId != null &&
        _animatedFromLevelId != profile.currentLevelId &&
        widget.worldId == profile.currentWorldId) {
      _mascotController?.forward();
    } else {
      _mascotController?.value = 1.0;
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToCurrentLevel(),
    );
    _startIdleTimer();
  }

  List<MapLevel> _generateLevels(int worldId) {
    final profile = UserRepository.getProfile();
    final List<MapLevel> generated = [];
    final world = allWorlds.firstWhere(
      (w) => w.id == worldId,
      orElse: () => allWorlds.first,
    );

    for (int i = 1; i <= world.totalLevels; i++) {
      final starKey = '${worldId}_$i';
      final stars = profile.levelStars[starKey] ?? 0;

      final isCurrent =
          (profile.currentWorldId == worldId) && (profile.currentLevelId == i);

      final isUnlocked =
          (profile.currentWorldId > worldId) ||
          (profile.currentWorldId == worldId && profile.currentLevelId >= i);

      double x = 0.5;
      double y = 0.5;
      if (worldId == 1 && i <= _world1Coords.length) {
        x = _world1Coords[i - 1][0];
        y = _world1Coords[i - 1][1];
      } else {
        x = i.isEven ? 0.7 : 0.3;
        y = 0.9 - (i * 0.06);
      }

      generated.add(
        MapLevel(
          id: i,
          xPercent: x,
          yPercent: y,
          stars: stars,
          isCurrent: isCurrent,
          isUnlocked: isUnlocked,
        ),
      );
    }
    return generated;
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isCardExpanded = false;
        });
      }
    });
  }

  void _onUserInteraction() {
    if (!_isCardExpanded) {
      setState(() {
        _isCardExpanded = true;
      });
    }
    _startIdleTimer();
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _scrollController.dispose();
    _mascotController?.dispose();
    super.dispose();
  }

  void _scrollToCurrentLevel() {
    if (!_scrollController.hasClients) return;
    final currentLevel = levels.firstWhere(
      (l) => l.isCurrent,
      orElse: () => levels.last,
    );

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final mapHeight = math.max(screenWidth * mapAspectRatio, screenHeight);

    final targetY = currentLevel.yPercent * mapHeight;
    final targetScroll = targetY - (screenHeight / 2);

    _scrollController.animateTo(
      targetScroll
          .clamp(0.0, _scrollController.position.maxScrollExtent)
          .toDouble(),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7BCF53),
      body: Stack(
        children: [
          // --- CARTE + DÉTECTION DU SCROLL ---
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              // 👇 Uniquement les drags (pas les taps) déclenchent l'expansion
              if (notification is ScrollStartNotification ||
                  notification is ScrollUpdateNotification) {
                _onUserInteraction();
              }
              return false;
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;

                final mapHeight = math.max(
                  screenWidth * mapAspectRatio,
                  screenHeight,
                );

                return SingleChildScrollView(
                  controller: _scrollController,
                  physics: const ClampingScrollPhysics(),
                  child: SizedBox(
                    width: screenWidth,
                    height: mapHeight,
                    child: Stack(
                      children: [
                        // 👇 FOND : tap ici expand la card
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: _onUserInteraction,
                            behavior: HitTestBehavior.opaque,
                            child: Image.asset(
                              'assets/images/map_background.png',
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        // Niveaux
                        ...levels
                            .map(
                              (level) => _buildLevelNode(
                                level,
                                screenWidth,
                                mapHeight,
                              ),
                            )
                            .toList(),
                        // Mascotte (absorbe les taps)
                        _buildAnimatedMascot(screenWidth, mapHeight),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- BOUTON RETOUR (n'expand PAS la card) ---
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: _Custom3DBackButton(
              onTap: () => Navigator.pop(context),
            ),
          ),

          // --- CARD DE PROGRESSION (tap pour expand si repliée) ---
          Positioned(
            top: MediaQuery.of(context).padding.top + 65,
            left: 10,
            right: 10,
            child: GestureDetector(
              onTap: _onUserInteraction,
              behavior: HitTestBehavior.opaque,
              child: _buildWorldProgressCard(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedMascot(double screenWidth, double mapHeight) {
    if (levels.isEmpty) return const SizedBox.shrink();

    // 👇 Absorbe les taps pour que la mascotte ne déclenche rien
    Widget absorbTaps(Widget child) {
      return GestureDetector(
        onTap: () {}, // Ne fait rien mais consomme le tap
        behavior: HitTestBehavior.opaque,
        child: child,
      );
    }

    final currentLevel = levels.firstWhere(
      (l) => l.isCurrent,
      orElse: () => levels.first,
    );

    if (_animatedFromLevelId == null ||
        _animatedFromLevelId == currentLevel.id ||
        _mascotController == null) {
      return Positioned(
        left: (currentLevel.xPercent * screenWidth) - 27.5,
        top: (currentLevel.yPercent * mapHeight) - 70,
        child: absorbTaps(
          Image.asset('assets/images/mascot.png', width: 55, height: 55),
        ),
      );
    }

    final prevLevel = levels.firstWhere(
      (l) => l.id == _animatedFromLevelId,
      orElse: () => currentLevel,
    );

    return AnimatedBuilder(
      animation: _mascotController!,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_mascotController!.value);

        final xPercent = lerpDouble(
          prevLevel.xPercent,
          currentLevel.xPercent,
          t,
        )!;

        final bounce = math.sin(t * math.pi) * 0.08;
        final yPercent =
            lerpDouble(prevLevel.yPercent, currentLevel.yPercent, t)! - bounce;

        return Positioned(
          left: (xPercent * screenWidth) - 27.5,
          top: (yPercent * mapHeight) - 70,
          child: absorbTaps(
            Image.asset('assets/images/mascot.png', width: 55, height: 55),
          ),
        );
      },
    );
  }

  Widget _buildWorldProgressCard() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: _isCardExpanded ? _buildExpandedCard() : _buildCollapsedBar(),
    );
  }

  Widget _buildExpandedCard() {
    final currentWorld = allWorlds[_currentWorldIndex];
    final profile = UserRepository.getProfile();

    final int currentLevel = (profile.currentWorldId == currentWorld.id)
        ? profile.currentLevelId
        : (profile.currentWorldId > currentWorld.id
              ? currentWorld.totalLevels
              : 1);

    final int totalLevels = currentWorld.totalLevels;
    final double progress = (currentLevel / totalLevels).clamp(0.0, 1.0);

    return Row(
      key: const ValueKey('expanded'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildNavigationArrow(
          isLeft: true,
          isEnabled: _currentWorldIndex > 0,
          onTap: () {
            setState(() {
              _currentWorldIndex--;
              _animatedFromLevelId = null;
              levels = _generateLevels(allWorlds[_currentWorldIndex].id);
              _mascotController?.value = 1.0;
            });
            _onUserInteraction();
          },
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.9),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/location_icon.png',
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentWorld.name.replaceAll('\n', ' '),
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary.withOpacity(0.6),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Niveau $currentLevel / $totalLevels',
                            style: AppTextStyles.title.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: AppTextStyles.title.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 10),

        _buildNavigationArrow(
          isLeft: false,
          isEnabled: _currentWorldIndex < allWorlds.length - 1,
          onTap: () async {
            if (_currentWorldIndex < allWorlds.length - 1) {
              final nextWorldIndex = _currentWorldIndex + 1;
              final nextWorld = allWorlds[nextWorldIndex];

              final box = Hive.box('app_settings');
              final hasSeenIntro = box.get(
                'world_${nextWorld.id}_intro_seen',
                defaultValue: false,
              );

              if (!hasSeenIntro) {
                await box.put('world_${nextWorld.id}_intro_seen', true);

                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorldIntroScreen(
                        chapterNumber: nextWorld.id,
                        worldName: nextWorld.name,
                        description: nextWorld.description,
                        illustrationPath: nextWorld.illustrationPath,
                        backgroundImagePath: nextWorld.backgroundImagePath,
                        onStart: () {
                          Navigator.pop(context);
                          setState(() {
                            _currentWorldIndex = nextWorldIndex;
                            _animatedFromLevelId = null;
                            levels = _generateLevels(nextWorld.id);
                            _mascotController?.value = 1.0;
                          });
                        },
                      ),
                    ),
                  );
                }
              } else {
                setState(() {
                  _currentWorldIndex = nextWorldIndex;
                  _animatedFromLevelId = null;
                  levels = _generateLevels(nextWorld.id);
                  _mascotController?.value = 1.0;
                });
              }
            }
            _onUserInteraction();
          },
        ),
      ],
    );
  }

  Widget _buildCollapsedBar() {
    final currentWorld = allWorlds[_currentWorldIndex];
    final profile = UserRepository.getProfile();

    final int currentLevel = (profile.currentWorldId == currentWorld.id)
        ? profile.currentLevelId
        : (profile.currentWorldId > currentWorld.id
              ? currentWorld.totalLevels
              : 1);

    final int totalLevels = currentWorld.totalLevels;
    final double progress = (currentLevel / totalLevels).clamp(0.0, 1.0);

    return Container(
      key: const ValueKey('collapsed'),
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
        ),
      ),
    );
  }

  Widget _buildNavigationArrow({
    required bool isLeft,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isEnabled ? 1.0 : 0.4,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              isLeft
                  ? 'assets/images/left-arrow.png'
                  : 'assets/images/right-arrow.png',
              width: 18,
              height: 18,
              color: AppColors.primary,
              errorBuilder: (context, error, stackTrace) => Icon(
                isLeft
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelNode(MapLevel level, double screenWidth, double mapHeight) {
    final double size = level.isCurrent ? 65.0 : 50.0;

    final left = (level.xPercent * screenWidth) - (size / 2);
    final top = (level.yPercent * mapHeight) - (size / 2);

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: level.isUnlocked
            ? () async {
                // 👇 ON NE TOUCHE PAS À _onUserInteraction ICI
                // Le clic sur un niveau ne doit PAS expandre la card

                final shouldPlay = await showLevelInfoModal(
                  context,
                  worldId: allWorlds[_currentWorldIndex].id,
                  levelId: level.id,
                  starsEarned: level.stars,
                  isCurrentLevel: level.isCurrent,
                );

                if (shouldPlay && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameScreen(
                        worldId: allWorlds[_currentWorldIndex].id,
                        levelId: level.id,
                        fromMap: true,
                      ),
                    ),
                  ).then((result) {
                    if (!mounted) return;
                    setState(() {
                      _animatedFromLevelId = result is int ? result : null;
                      levels = _generateLevels(
                        allWorlds[_currentWorldIndex].id,
                      );
                    });

                    if (result is int) {
                      _mascotController?.forward(from: 0);
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _scrollToCurrentLevel(),
                      );
                    }
                  });
                }
              }
            : null,
        child: SizedBox(
          width: size,
          height: size + 35,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: level.isUnlocked
                      ? const Color(0xFFE53935)
                      : Colors.grey.shade500,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: level.isCurrent ? AppColors.secondary : Colors.white,
                    width: level.isCurrent ? 4 : 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: level.isCurrent
                          ? AppColors.secondary.withOpacity(0.6)
                          : Colors.black.withOpacity(0.3),
                      offset: const Offset(0, 5),
                      blurRadius: level.isCurrent ? 15 : 5,
                      spreadRadius: level.isCurrent ? 2 : 0,
                    ),
                  ],
                ),
                child: Center(
                  child: level.isUnlocked
                      ? Text(
                          '${level.id}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.lock, color: Colors.white, size: 30),
                ),
              ),

              if (level.isUnlocked && level.stars > 0)
                Positioned(
                  top: 0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      return Icon(
                        Icons.star_rounded,
                        size: 24,
                        color: index < level.stars
                            ? AppColors.secondary
                            : Colors.grey.shade400,
                        shadows: const [
                          Shadow(
                            color: Colors.black45,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ),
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