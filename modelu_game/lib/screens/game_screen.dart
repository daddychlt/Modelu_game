import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../blocs/game_bloc.dart' hide GameEvent; // 👈 hide GameEvent
import '../theme/app_theme.dart';
import '../widgets/victory_modal.dart';
import '../widgets/tutorial_overlay.dart';
import '../services/user_repository.dart';
import '../services/quest_repository.dart';
import '../models/user_profile_model.dart';
import '../models/game_event_model.dart'; // 👈 importe le GameEvent (celui qu'on veut)
import 'map_screen.dart';
import '../widgets/help_confirmation_modal.dart';

// =====================================================================
// CHRONOLOGIE DE LA VICTOIRE
// =====================================================================
class _WinTimeline {
  static const int confettiAt = 1000;
  static const int modalAt = 2800;
}

class GameScreen extends StatefulWidget {
  final int worldId;
  final int levelId;
  final bool fromMap;

  const GameScreen({
    super.key,
    required this.worldId,
    required this.levelId,
    this.fromMap = false,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final List<GlobalKey> _imageKeys = [];

  bool _showConfetti = false;
  bool _hideInputLetters = false;
  List<Offset> _confettiOrigins = [];

  final List<GlobalKey> _letterKeys = [];
  final List<Timer> _winTimers = [];
  bool _winStarted = false;

  int _earnedCoins = 0;

  // 👇 NOUVEAU : Tracking pour les quêtes
  DateTime? _levelStartTime;
  int _helpsUsedThisLevel = 0;
  final Set<int> _clickedIndicators = {};

  final GlobalKey _tutorialImagesKey = GlobalKey();
  final GlobalKey _tutorialSlotsKey = GlobalKey();
  final GlobalKey _tutorialKeyboardKey = GlobalKey();
  int _tutorialStep = 0;
  bool _hasStartedTutorial = false;

  @override
  void initState() {
    super.initState();
    // 👇 On démarre le chrono du niveau
    _levelStartTime = DateTime.now();
  }

  void _cancelWinTimers() {
    for (final t in _winTimers) {
      t.cancel();
    }
    _winTimers.clear();
  }

  @override
  void dispose() {
    _cancelWinTimers();
    super.dispose();
  }

  bool _isKeyDisabled(GameState state, int index) {
    try {
      final list = state.disabledKeys;
      if (index >= 0 && index < list.length) {
        return list[index];
      }
    } catch (_) {}
    return false;
  }

  bool _isKeyUsed(GameState state, int index) {
    try {
      final list = state.usedKeyboardKeys;
      if (index >= 0 && index < list.length) {
        return list[index];
      }
    } catch (_) {}
    return false;
  }

  void _triggerConfetti() {
    final origins = <Offset>[];
    for (var key in _imageKeys) {
      final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final position = renderBox.localToGlobal(Offset.zero);
        origins.add(position + Offset(renderBox.size.width / 2, renderBox.size.height / 2));
      }
    }

    if (origins.isNotEmpty) {
      setState(() {
        _confettiOrigins = origins;
        _showConfetti = true;
      });
    }
  }

  void _startTutorialIfNeeded() {
    if (_hasStartedTutorial) return;
    _hasStartedTutorial = true;

    final box = Hive.box('app_settings');
    final hasCompletedTutorial = box.get('tutorialCompleted', defaultValue: false);

    if (!hasCompletedTutorial) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _tutorialStep = 1);
      });
    }
  }

  void _nextTutorialStep() {
    if (_tutorialStep < 3) {
      setState(() => _tutorialStep++);
    } else {
      _finishTutorial();
    }
  }

  void _finishTutorial() {
    Hive.box('app_settings').put('tutorialCompleted', true);
    setState(() => _tutorialStep = 0);
  }

  Future<void> _handleHelpTap(BuildContext context, HelpType type) async {
    final confirmed = await showHelpConfirmationDialog(context, type: type);
    if (confirmed && context.mounted) {
      // 👇 On récupère le coût de l'aide depuis le catalogue
      final cost = helpConfigs[type]?.cost ?? 0;

      context.read<GameBloc>().add(UseHelp(type));

      // 👇 Tracking : incrément local + envoi à QuestRepository
      _helpsUsedThisLevel++;
      QuestRepository.trackEvent(
        GameEvent.helpUsed(helpType: type.name, cost: cost),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeAnimation =
        ModalRoute.of(context)?.animation ?? const AlwaysStoppedAnimation(1.0);

    return BlocProvider(
      create: (context) => GameBloc(worldId: widget.worldId)..add(LoadLevel(widget.levelId)),
      child: BlocListener<GameBloc, GameState>(
        listener: (context, state) {
          if (state.status == GameStatus.playing) {
            if (_imageKeys.length != state.currentLevel!.imageNames.length) {
              _imageKeys.clear();
              for (int i = 0; i < state.currentLevel!.imageNames.length; i++) {
                _imageKeys.add(GlobalKey());
              }
            }
            _startTutorialIfNeeded();
          }

          if (state.status == GameStatus.won) {
            if (_winStarted) return;
            _winStarted = true;

            // 👇 Calcul de la durée du niveau
            final durationSeconds = _levelStartTime != null
                ? DateTime.now().difference(_levelStartTime!).inSeconds
                : 0;

              UserRepository.completeLevel(
                widget.worldId, 
                widget.levelId, 
                state.starsEarned, 
                helpsUsed: _helpsUsedThisLevel, // 👈 AJOUT
              ).then((coins) {
              if (mounted) setState(() => _earnedCoins = coins);

              // 👇 ENVOI DES ÉVÉNEMENTS DE QUÊTES (fire-and-forget)
              QuestRepository.trackEvent(GameEvent.levelCompleted(
                worldId: widget.worldId,
                levelId: widget.levelId,
                stars: state.starsEarned,
                mistakes: state.faultPoints,
                helpsUsed: _helpsUsedThisLevel,
                durationSeconds: durationSeconds,
                isReplay: state.isReplay,
              ));

              // 👇 Si des pièces ont été gagnées, on le notifie aussi
              if (coins > 0) {
                QuestRepository.trackEvent(GameEvent.coinsChanged(
                  amount: coins,
                  reason: 'level_completion',
                ));
              }
            });

            _winTimers.add(Timer(
              const Duration(milliseconds: _WinTimeline.confettiAt),
              () {
                if (mounted) _triggerConfetti();
              },
            ));
            _winTimers.add(Timer(
              const Duration(milliseconds: _WinTimeline.modalAt),
              () {
                if (mounted) _showVictoryModal(context, state);
              },
            ));
          } else {
            _winStarted = false;
            _cancelWinTimers();
            if (_showConfetti) {
              setState(() => _showConfetti = false);
            }
            if (_hideInputLetters) {
              setState(() => _hideInputLetters = false);
            }
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: routeAnimation,
                  builder: (context, child) {
                    final blurValue = routeAnimation.value * 2.5;
                    return ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                        sigmaX: blurValue,
                        sigmaY: blurValue,
                      ),
                      child: Image.asset(
                        'assets/images/home_background.png',
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),

              Column(
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: BlocBuilder<GameBloc, GameState>(
                        builder: (context, state) {
                          if (state.status == GameStatus.loading) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (state.status == GameStatus.error) {
                            return Center(child: Text('Erreur: ${state.errorMessage}'));
                          }

                          final isInputFull = state.currentInput.every(
                            (l) => l != null && l.isNotEmpty,
                          );
                          final activeError = isInputFull ? state.errorMessage : '';
                          final isWon = state.status == GameStatus.won;

                          while (_letterKeys.length < state.currentInput.length) {
                            _letterKeys.add(GlobalKey());
                          }

                          return Column(
                            children: [
                              Expanded(
                                child: KeyedSubtree(
                                  key: _tutorialImagesKey,
                                  child: Stack(
                                    children: [
                                      _buildDynamicImages(state),
                                      Positioned(
                                        left: 15,
                                        top: 40,
                                        child: Column(
                                          children: [
                                            _buildHelpButton(
                                              imagePath: 'assets/images/icon_reveler_lettre.png',
                                              onTap: () => _handleHelpTap(context, HelpType.revealLetter),
                                            ),
                                            const SizedBox(height: 25),
                                            _buildHelpButton(
                                              imagePath: 'assets/images/icon_supprimer_lettres_inutiles.png',
                                              onTap: () => _handleHelpTap(context, HelpType.removeUnused),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        right: 15,
                                        top: 40,
                                        child: Column(
                                          children: [
                                            _buildHelpButton(
                                              imagePath: 'assets/images/icon_nommer_image.png',
                                              onTap: () => _handleHelpTap(context, HelpType.nameImage),
                                            ),
                                            const SizedBox(height: 25),
                                            _buildHelpButton(
                                              imagePath: 'assets/images/icon_reveler_mot.png',
                                              onTap: () => _handleHelpTap(context, HelpType.revealWord),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 10,
                                        child: AnimatedErrorMessage(errorMessage: activeError),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              KeyedSubtree(
                                key: _tutorialSlotsKey,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  child: AnimatedResultSlot(
                                    errorMessage: activeError,
                                    isSuccess: isWon,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: BackdropFilter(
                                        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(0.6),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: AnimatedErrorShake(
                                            errorMessage: activeError,
                                            builder: (context, shakeT) => Wrap(
                                              alignment: WrapAlignment.center,
                                              runSpacing: 10,
                                              children: List.generate(state.currentInput.length, (index) {
                                                final isSpace = state.currentLevel!.word[index] == ' ';

                                                // 👇 Gestion de l'espace : juste un écart visuel
                                                if (isSpace) {
                                                  return SizedBox(
                                                    key: _letterKeys[index],
                                                    width: 12,
                                                    height: 40,
                                                  );
                                                }

                                                return GestureDetector(
                                                  onTap: () => context.read<GameBloc>().add(ClearLetterTapped(index)),
                                                  child: Container(
                                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                                    width: 32,
                                                    height: 40,
                                                    alignment: Alignment.center,
                                                    decoration: const BoxDecoration(
                                                      border: Border(
                                                        bottom: BorderSide(color: AppColors.primary, width: 4),
                                                      ),
                                                    ),
                                                    child: Transform.translate(
                                                      key: _letterKeys[index],
                                                      offset: Offset(_shakeDx(shakeT), 0),
                                                      child: Opacity(
                                                        opacity: _hideInputLetters ? 0.0 : 1.0,
                                                        child: AnimatedSuccessText(
                                                          text: state.currentInput[index] ?? '',
                                                          isSuccess: isWon,
                                                          index: index,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 15),

                              KeyedSubtree(
                                key: _tutorialKeyboardKey,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 15),
                                  child: AnimatedErrorKeyboard(
                                    errorMessage: activeError,
                                    builder: (context, errorT) => ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: BackdropFilter(
                                        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Color.lerp(
                                              Colors.white.withOpacity(0.1),
                                              Colors.red.withOpacity(0.1),
                                              errorT,
                                            )!,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 12,
                                            alignment: WrapAlignment.center,
                                            children: List.generate(state.currentLevel!.availableLetters.length, (index) {
                                              final letter = state.currentLevel!.availableLetters[index];
                                              final isUsed = _isKeyUsed(state, index);
                                              final isDisabled = _isKeyDisabled(state, index);
                                              final isSpace = letter == ' ';

                                              return GestureDetector(
                                                onTap: (isUsed || isDisabled)
                                                    ? null
                                                    : () => context.read<GameBloc>().add(LetterTapped(letter, index)),
                                                child: Container(
                                                  width: isSpace ? 120 : 48,
                                                  height: 48,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: isUsed || isDisabled
                                                        ? Colors.black12
                                                        : Color.lerp(
                                                            Colors.white.withOpacity(0.4),
                                                            Colors.red.withOpacity(0.3),
                                                            errorT,
                                                          )!,
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(
                                                      color: Color.lerp(
                                                        Colors.white.withOpacity(isUsed ? 0.1 : 0.6),
                                                        Colors.redAccent.withOpacity(0.5),
                                                        errorT,
                                                      )!,
                                                      width: 1,
                                                    ),
                                                    boxShadow: isUsed ? [] : [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.05),
                                                        offset: const Offset(0, 3),
                                                        blurRadius: 4,
                                                      ),
                                                    ],
                                                  ),
                                                  child: isSpace
                                                      ? Icon(
                                                          Icons.space_bar,
                                                          size: 24,
                                                          color: isUsed
                                                              ? AppColors.keyboardTextUsed
                                                              : AppColors.primary,
                                                        )
                                                      : Text(
                                                          letter,
                                                          style: AppTextStyles.keyboardLetter.copyWith(
                                                            color: isUsed || isDisabled
                                                                ? AppColors.keyboardTextUsed
                                                                : Color.lerp(
                                                                    AppColors.primary,
                                                                    Colors.red.shade900,
                                                                    errorT,
                                                                  )!,
                                                          ),
                                                        ),
                                                ),
                                              );
                                            }),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),

              if (_showConfetti)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ConfettiExplosion(
                      origins: _confettiOrigins,
                      onCompleted: () {},
                    ),
                  ),
                ),

              if (_tutorialStep == 1)
                TutorialOverlay(
                  targetKey: _tutorialImagesKey,
                  title: 'Étape 1/3',
                  text: 'Regarde les indices. Ils te donnent la clé pour deviner le mot caché !',
                  step: 1,
                  totalSteps: 3,
                  onNext: _nextTutorialStep,
                  onSkip: _finishTutorial,
                ),
              if (_tutorialStep == 2)
                TutorialOverlay(
                  targetKey: _tutorialSlotsKey,
                  title: 'Étape 2/3',
                  text: 'Le mot à trouver possède un certain nombre de lettres. Les cases vides se remplissent.',
                  step: 2,
                  totalSteps: 3,
                  onNext: _nextTutorialStep,
                  onSkip: _finishTutorial,
                ),
              if (_tutorialStep == 3)
                TutorialOverlay(
                  targetKey: _tutorialKeyboardKey,
                  title: 'Étape 3/3',
                  text: 'Appuie sur les lettres pour former le mot. Attention, une erreur est vite arrivée !',
                  step: 3,
                  totalSteps: 3,
                  onNext: _nextTutorialStep,
                  onSkip: _finishTutorial,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicImages(GameState state) {
    final imageNames = state.currentLevel!.imageNames;
    final count = imageNames.length;

    while (_imageKeys.length < count) {
      _imageKeys.add(GlobalKey());
    }

    if (count == 2) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: AnimatedOpacity(
                  opacity: _showConfetti ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: _buildImageWithBadge(
                    key: _imageKeys[0],
                    context: context,
                    label: 'Indice 1',
                    imageName: imageNames[0],
                    size: 150,
                    indicatorIndex: 0, // 👈
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: AnimatedOpacity(
                  opacity: _showConfetti ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: _buildImageWithBadge(
                    key: _imageKeys[1],
                    context: context,
                    label: 'Indice 2',
                    imageName: imageNames[1],
                    size: 150,
                    indicatorIndex: 1, // 👈
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (count == 3) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            opacity: _showConfetti ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: _buildImageWithBadge(
              key: _imageKeys[0],
              context: context,
              label: 'Indice 1',
              imageName: imageNames[0],
              size: 160,
              indicatorIndex: 0, // 👈
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[1],
                  context: context,
                  label: 'Indice 2',
                  imageName: imageNames[1],
                  size: 150,
                  indicatorIndex: 1, // 👈
                ),
              ),
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[2],
                  context: context,
                  label: 'Indice 3',
                  imageName: imageNames[2],
                  size: 150,
                  indicatorIndex: 2, // 👈
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (count >= 4) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[0],
                  context: context,
                  label: 'Indice 1',
                  imageName: imageNames[0],
                  size: 130,
                  indicatorIndex: 0, // 👈
                ),
              ),
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[1],
                  context: context,
                  label: 'Indice 2',
                  imageName: imageNames[1],
                  size: 130,
                  indicatorIndex: 1, // 👈
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[2],
                  context: context,
                  label: 'Indice 3',
                  imageName: imageNames[2],
                  size: 130,
                  indicatorIndex: 2, // 👈
                ),
              ),
              AnimatedOpacity(
                opacity: _showConfetti ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: _buildImageWithBadge(
                  key: _imageKeys[3],
                  context: context,
                  label: 'Indice 4',
                  imageName: imageNames[3],
                  size: 130,
                  indicatorIndex: 3, // 👈
                ),
              ),
            ],
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  static double _shakeDx(double shakeT) {
    final damping = 1.0 - shakeT;
    return math.sin(shakeT * math.pi * 6) * 5.0 * damping;
  }

  Widget _buildHelpButton({required String imagePath, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(imagePath, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ValueListenableBuilder(
      valueListenable: UserRepository.listenToProfile(),
      builder: (context, Box box, _) {
        final UserProfile profile = UserRepository.getProfile();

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
              // 1. PIÈCES (Gauche)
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
                    '${profile.coins}',
                    style: AppTextStyles.subtitle.copyWith(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              // 2. TITRE (Centre)
              Expanded(
                child: Center(
                  child: Text(
                    'Quel mot se cache ?',
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              // 3. BOUTON FERMER (Droite) - Quitte directement
              GestureDetector(
                onTap: () => Navigator.pop(context), // 👈 Modification ici
                child: Image.asset(
                  'assets/images/icon_close_button.png', // 👈 Vérifie bien le nom et le chemin de ton image !
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 👇 Ajout de indicatorIndex pour tracker les clics
  Widget _buildImageWithBadge({
    Key? key,
    required BuildContext context,
    required String label,
    required String imageName,
    required double size,
    int? indicatorIndex,
  }) {
    return GestureDetector(
      key: key,
      onTap: () {
        // 👇 Tracking de l'indice cliqué (une seule fois par index)
        if (indicatorIndex != null && !_clickedIndicators.contains(indicatorIndex)) {
          _clickedIndicators.add(indicatorIndex);
          QuestRepository.trackEvent(
            GameEvent(type: GameEventType.indicatorClicked),
          );
        }
        _showImageDialog(context, imageName);
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EDF5).withOpacity(0.8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  spreadRadius: 2,
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/$imageName.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      'Image\nintrouvable',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EDF5),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context, String imageName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.6,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Image.asset(
                      'assets/images/$imageName.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Rect>? _collectLetterRects(int count) {
    if (_letterKeys.length < count) return null;
    final rects = <Rect>[];
    for (int i = 0; i < count; i++) {
      final box = _letterKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) return null;
      final position = box.localToGlobal(Offset.zero);
      rects.add(position & box.size);
    }
    return rects;
  }

  void _showVictoryModal(BuildContext context, GameState state) {
    final word = state.currentLevel!.word;
    final startRects = _collectLetterRects(word.length);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Victoire',
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, animation, secondaryAnimation, child) => child,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final t = Curves.easeOut.transform(animation.value.clamp(0.0, 1.0));
            return BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 10 * t, sigmaY: 10 * t),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Material(
            type: MaterialType.transparency,
            child: VictoryModal(
              levelId: widget.levelId, // 👈 AJOUT ICI
              starsEarned: state.starsEarned,
              word: word,
              indices: state.currentLevel!.indices,
              coinsEarned: _earnedCoins,
              wordStartRects: startRects,
              wordStartFontSize:
                  AnimatedSuccessText.baseFontSize * AnimatedSuccessText.successScale,
              onWordLiftOff: () {
                if (mounted) setState(() => _hideInputLetters = true);
              },
              onNext: () {
                Navigator.of(dialogContext).pop();
                if (widget.fromMap) {
                  Navigator.of(context).pop(widget.levelId);
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MapScreen(
                        worldId: widget.worldId,
                        previousLevelId: widget.levelId,
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// WIDGET : ANIMATION DE SUCCÈS SUR LES LETTRES
// =====================================================================
class AnimatedSuccessText extends StatefulWidget {
  final String text;
  final bool isSuccess;
  final int index;

  static const double baseFontSize = 26;
  static const double successScale = 1.3;

  const AnimatedSuccessText({
    super.key,
    required this.text,
    required this.isSuccess,
    this.index = 0,
  });

  @override
  State<AnimatedSuccessText> createState() => _AnimatedSuccessTextState();
}

class _AnimatedSuccessTextState extends State<AnimatedSuccessText>
    with SingleTickerProviderStateMixin {
  static const int _startDelayMs = 300;
  static const int _staggerMs = 35;
  static const int _popMs = 450;

  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _bold;

  @override
  void initState() {
    super.initState();
    final delayMs = _startDelayMs + widget.index * _staggerMs;
    final totalMs = delayMs + _popMs;
    final start = delayMs / totalMs;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _scale = Tween<double>(begin: 1.0, end: AnimatedSuccessText.successScale).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(start, 1.0, curve: Curves.elasticOut),
      ),
    );
    _bold = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, start + (1.0 - start) * 0.4, curve: Curves.easeOut),
    );
    if (widget.isSuccess) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(AnimatedSuccessText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSuccess && !oldWidget.isSuccess) {
      _controller.forward(from: 0);
    } else if (!widget.isSuccess && oldWidget.isSuccess) {
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: Text(
            widget.text,
            style: AppTextStyles.slotLetter.copyWith(
              fontSize: AnimatedSuccessText.baseFontSize,
              fontWeight: FontWeight.lerp(
                FontWeight.bold,
                FontWeight.w900,
                _bold.value,
              )!,
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// WIDGET : GÈRE L'ANIMATION D'ERREUR SUR LA ZONE D'ÉCRITURE
// =====================================================================
class AnimatedResultSlot extends StatefulWidget {
  final Widget child;
  final String errorMessage;
  final bool isSuccess;

  static const int successDurationMs = 1200;
  static const int errorDurationMs = 800;

  const AnimatedResultSlot({
    super.key,
    required this.child,
    required this.errorMessage,
    required this.isSuccess,
  });

  @override
  State<AnimatedResultSlot> createState() => _AnimatedResultSlotState();
}

class _AnimatedResultSlotState extends State<AnimatedResultSlot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void didUpdateWidget(AnimatedResultSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final becameError = widget.errorMessage.isNotEmpty && oldWidget.errorMessage.isEmpty;
    final becameSuccess = widget.isSuccess && !oldWidget.isSuccess;

    if (becameError || becameSuccess) {
      _controller.duration = Duration(
        milliseconds: becameSuccess
            ? AnimatedResultSlot.successDurationMs
            : AnimatedResultSlot.errorDurationMs,
      );
      _controller.forward(from: 0);
    } else if (!widget.isSuccess && widget.errorMessage.isEmpty &&
               (oldWidget.isSuccess || oldWidget.errorMessage.isNotEmpty)) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _clampedT(double t) => t.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final val = _controller.value;

        double pathProgress = 0.0;
        double bgOpacity = 0.0;
        Color effectColor = Colors.transparent;

        if (widget.isSuccess) {
          effectColor = Colors.green;

          const trace = 0.02;
          const rise = 0.30;
          const pulseEnd = 0.80;

          if (val <= trace) {
            pathProgress = Curves.easeOutCubic.transform(_clampedT(val / trace));
          } else if (val <= rise) {
            pathProgress = 1.0;
            bgOpacity = Curves.easeInOut.transform(_clampedT((val - trace) / (rise - trace)));
          } else if (val <= pulseEnd) {
            pathProgress = 1.0;
            final x = _clampedT((val - rise) / (pulseEnd - rise));
            bgOpacity = 0.7 + 0.3 * math.cos(x * math.pi * 4);
          } else {
            pathProgress = 1.0;
            bgOpacity = 1.0 - Curves.easeInOut.transform(_clampedT((val - pulseEnd) / (1.0 - pulseEnd)));
          }
        } else {
          effectColor = const Color(0xFFE57373);

          if (val <= 0.05) {
            pathProgress = Curves.easeOutCubic.transform(_clampedT(val / 0.05));
          } else if (val <= 0.6) {
            pathProgress = 1.0;
            bgOpacity = Curves.easeInOut.transform(_clampedT((val - 0.05) / 0.55));
          } else if (val <= 1.0) {
            pathProgress = 1.0;
            bgOpacity = 1.0 - Curves.easeInOut.transform(_clampedT((val - 0.6) / 0.4));
          }
        }

        bgOpacity = bgOpacity.clamp(0.0, 1.0);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: effectColor.withOpacity(bgOpacity * (widget.isSuccess ? 0.25 : 0.2)),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: widget.isSuccess
                        ? [
                            BoxShadow(
                              color: effectColor.withOpacity(bgOpacity * 0.5),
                              blurRadius: 22,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ResultBorderPainter(pathProgress, effectColor),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _ResultBorderPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ResultBorderPainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));
    final path = Path()..addRRect(rrect);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      final extractPath = metric.extractPath(0.0, metric.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(extractPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ResultBorderPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

// =====================================================================
// WIDGET : EXPLOSION DE CONFETTIS (EFFET PIÑATA)
// =====================================================================
const List<Rect> _confettiPieces = [
  Rect.fromLTRB(464, 6, 512, 57),
  Rect.fromLTRB(326, 8, 380, 44),
  Rect.fromLTRB(59, 18, 145, 103),
  Rect.fromLTRB(337, 63, 449, 171),
  Rect.fromLTRB(178, 67, 247, 279),
  Rect.fromLTRB(72, 139, 117, 188),
  Rect.fromLTRB(0, 183, 48, 234),
  Rect.fromLTRB(282, 228, 340, 253),
  Rect.fromLTRB(393, 229, 444, 280),
  Rect.fromLTRB(13, 278, 101, 350),
  Rect.fromLTRB(304, 294, 373, 506),
  Rect.fromLTRB(207, 330, 258, 381),
  Rect.fromLTRB(420, 351, 512, 415),
  Rect.fromLTRB(74, 379, 186, 487),
  Rect.fromLTRB(386, 454, 440, 489),
  Rect.fromLTRB(7, 464, 58, 504),
];
const double _confettiSheetSize = 512.0;

class ConfettiExplosion extends StatefulWidget {
  final List<Offset> origins;
  final VoidCallback? onCompleted;

  const ConfettiExplosion({
    super.key,
    required this.origins,
    this.onCompleted,
  });

  @override
  State<ConfettiExplosion> createState() => _ConfettiExplosionState();
}

class _ConfettiExplosionState extends State<ConfettiExplosion>
    with SingleTickerProviderStateMixin {
  static const int _durationMs = 2200;
  static const int _particlesPerOrigin = 128;

  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  ui.Image? _confettiImage;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _durationMs),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onCompleted?.call();
        }
      });

    _loadImage();
    _generateParticles();
    _controller.forward();
  }

  Future<void> _loadImage() async {
    final ByteData data = await rootBundle.load('assets/images/confetti.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    if (mounted) {
      setState(() {
        _confettiImage = frame.image;
      });
    }
  }

  void _generateParticles() {
    _particles = [];
    final random = math.Random();
    const twoPi = math.pi * 2;

    for (final origin in widget.origins) {
      final pieceOrder = List<int>.generate(_confettiPieces.length, (i) => i)
        ..shuffle(random);

      for (int i = 0; i < _particlesPerOrigin; i++) {
        final angle = random.nextDouble() * twoPi;
        final speed = 250 + random.nextDouble() * 650;

        _particles.add(_ConfettiParticle(
          origin: origin,
          pieceIndex: pieceOrder[i % pieceOrder.length],
          velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
          drag: 2.2 + random.nextDouble() * 1.2,
          fallSpeed: 90 + random.nextDouble() * 90,
          targetSize: 16 + random.nextDouble() * 14,
          rotation: random.nextDouble() * twoPi,
          rotationSpeed: (random.nextDouble() - 0.5) * 14,
          flipPhase: random.nextDouble() * twoPi,
          flipSpeed: 6 + random.nextDouble() * 8,
          swayAmp: 6 + random.nextDouble() * 14,
          swayFreq: 3 + random.nextDouble() * 3,
          swayPhase: random.nextDouble() * twoPi,
          delay: random.nextDouble() * 0.06,
        ));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
            durationSec: _durationMs / 1000.0,
            image: _confettiImage,
          ),
        );
      },
    );
  }
}

class _ConfettiParticle {
  final Offset origin;
  final int pieceIndex;
  final Offset velocity;
  final double drag;
  final double fallSpeed;
  final double targetSize;
  final double rotation;
  final double rotationSpeed;
  final double flipPhase;
  final double flipSpeed;
  final double swayAmp;
  final double swayFreq;
  final double swayPhase;
  final double delay;

  const _ConfettiParticle({
    required this.origin,
    required this.pieceIndex,
    required this.velocity,
    required this.drag,
    required this.fallSpeed,
    required this.targetSize,
    required this.rotation,
    required this.rotationSpeed,
    required this.flipPhase,
    required this.flipSpeed,
    required this.swayAmp,
    required this.swayFreq,
    required this.swayPhase,
    required this.delay,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;
  final double durationSec;
  final ui.Image? image;

  _ConfettiPainter({
    required this.particles,
    required this.progress,
    required this.durationSec,
    this.image,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;

    final sheetScale = img.width / _confettiSheetSize;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final timeSec = progress * durationSec;

    const fadeStart = 0.75;
    final opacity = progress > fadeStart
        ? 1.0 - (progress - fadeStart) / (1.0 - fadeStart)
        : 1.0;
    paint.color = Color.fromRGBO(255, 255, 255, opacity.clamp(0.0, 1.0));

    for (final p in particles) {
      final t = timeSec - p.delay;
      if (t <= 0) continue;

      final f = (1 - math.exp(-p.drag * t)) / p.drag;
      final sway = math.sin(t * p.swayFreq + p.swayPhase) *
          p.swayAmp *
          math.min(1.0, t * 1.5);
      final dx = p.origin.dx + p.velocity.dx * f + sway;
      final dy = p.origin.dy + p.velocity.dy * f + p.fallSpeed * (t - f);

      final pop = Curves.easeOutBack.transform((t / 0.12).clamp(0.0, 1.0));
      final flip = math.cos(p.flipPhase + p.flipSpeed * t);

      final r = _confettiPieces[p.pieceIndex];
      final srcRect = Rect.fromLTRB(
        r.left * sheetScale,
        r.top * sheetScale,
        r.right * sheetScale,
        r.bottom * sheetScale,
      );
      final w = srcRect.width;
      final h = srcRect.height;
      final scale = p.targetSize / math.max(w, h);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotation + p.rotationSpeed * t);
      canvas.scale(pop * scale, pop * scale * flip);
      canvas.drawImageRect(
        img,
        srcRect,
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.image != image;
  }
}

// =====================================================================
// WIDGET : TEINTE ROUGE DU CLAVIER
// =====================================================================
class AnimatedErrorKeyboard extends StatefulWidget {
  final String errorMessage;
  final Widget Function(BuildContext context, double errorT) builder;

  const AnimatedErrorKeyboard({
    super.key,
    required this.errorMessage,
    required this.builder,
  });

  @override
  State<AnimatedErrorKeyboard> createState() => _AnimatedErrorKeyboardState();
}

class _AnimatedErrorKeyboardState extends State<AnimatedErrorKeyboard>
    with SingleTickerProviderStateMixin {
  static const int _delayMs = 40;
  static const int _fadeMs = 350;

  late final AnimationController _controller;
  late final Animation<double> _errorT;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _delayMs + _fadeMs),
    );
    _errorT = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        _delayMs / (_delayMs + _fadeMs),
        1.0,
        curve: Curves.easeOut,
      ),
    );
    if (widget.errorMessage.isNotEmpty) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(AnimatedErrorKeyboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorMessage.isNotEmpty && oldWidget.errorMessage.isEmpty) {
      _controller.forward(from: 0);
    } else if (widget.errorMessage.isEmpty && oldWidget.errorMessage.isNotEmpty) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _errorT,
      builder: (context, _) => widget.builder(context, _errorT.value),
    );
  }
}

// =====================================================================
// WIDGET : TREMBLEMENT DES LETTRES
// =====================================================================
class AnimatedErrorShake extends StatefulWidget {
  final String errorMessage;
  final Widget Function(BuildContext context, double shakeT) builder;

  const AnimatedErrorShake({
    super.key,
    required this.errorMessage,
    required this.builder,
  });

  @override
  State<AnimatedErrorShake> createState() => _AnimatedErrorShakeState();
}

class _AnimatedErrorShakeState extends State<AnimatedErrorShake>
    with SingleTickerProviderStateMixin {
  static const int _delayMs = 40;
  static const int _shakeMs = 500;

  late final AnimationController _controller;
  late final Animation<double> _shakeT;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _delayMs + _shakeMs),
    );
    _shakeT = CurvedAnimation(
      parent: _controller,
      curve: const Interval(_delayMs / (_delayMs + _shakeMs), 1.0),
    );
    if (widget.errorMessage.isNotEmpty) _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(AnimatedErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorMessage.isNotEmpty && oldWidget.errorMessage.isEmpty) {
      _controller.forward(from: 0);
    } else if (widget.errorMessage.isEmpty && oldWidget.errorMessage.isNotEmpty) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeT,
      builder: (context, _) => widget.builder(context, _shakeT.value),
    );
  }
}

// =====================================================================
// WIDGET : MESSAGE D'ÉCHEC
// =====================================================================
class AnimatedErrorMessage extends StatefulWidget {
  final String errorMessage;

  const AnimatedErrorMessage({super.key, required this.errorMessage});

  @override
  State<AnimatedErrorMessage> createState() => _AnimatedErrorMessageState();
}

class _AnimatedErrorMessageState extends State<AnimatedErrorMessage>
    with SingleTickerProviderStateMixin {
  static const List<String> _messages = [
    'Raté !',
    'Essaie encore !',
    'Oups !',
    'Pas tout à fait…',
    'Réessaie !',
    "Ce n'est pas ça",
    'Courage, tu y es presque !',
    'Perdu !',
  ];

  static const int _delayMs = 40;
  static const int _popMs = 350;
  static const int _holdMs = 1200;
  static const int _fadeMs = 400;
  static const int _totalMs = _delayMs + _popMs + _holdMs + _fadeMs;

  final math.Random _random = math.Random();
  late final AnimationController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );
    _index = _random.nextInt(_messages.length);
    if (widget.errorMessage.isNotEmpty) _controller.value = 1.0;
  }

  void _pickNewMessage() {
    int next;
    do {
      next = _random.nextInt(_messages.length);
    } while (_messages.length > 1 && next == _index);
    _index = next;
  }

  @override
  void didUpdateWidget(AnimatedErrorMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorMessage.isNotEmpty && oldWidget.errorMessage.isEmpty) {
      _pickNewMessage();
      _controller.forward(from: 0);
    } else if (widget.errorMessage.isEmpty && oldWidget.errorMessage.isNotEmpty) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value * _totalMs;
          double opacity;
          double scale;

          if (t < _delayMs) {
            opacity = 0.0;
            scale = 0.6;
          } else if (t < _delayMs + _popMs) {
            final p = (t - _delayMs) / _popMs;
            opacity = Curves.easeOut.transform(p.clamp(0.0, 1.0));
            scale = 0.6 + 0.4 * Curves.easeOutBack.transform(p.clamp(0.0, 1.0));
          } else if (t < _delayMs + _popMs + _holdMs) {
            opacity = 1.0;
            scale = 1.0;
          } else {
            final p = (t - _delayMs - _popMs - _holdMs) / _fadeMs;
            opacity = 1.0 - Curves.easeIn.transform(p.clamp(0.0, 1.0));
            scale = 1.0;
          }

          return Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: Text(
                _messages[_index],
                textAlign: TextAlign.center,
                style: AppTextStyles.slotLetter.copyWith(
                  fontSize: 24,
                  color: const Color(0xFFD32F2F),
                  shadows: [
                    Shadow(
                      color: Colors.white.withOpacity(0.9),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}