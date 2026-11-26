import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class VictoryModal extends StatelessWidget {
  final int starsEarned;
  final String word;
  final List<String> indices;
  final int coinsEarned;
  final VoidCallback onNext;

  // --- "Saut" du mot depuis la zone d'écriture ---
  // Positions (écran) des lettres dans la zone d'écriture. Si null : pas de saut,
  // le mot est simplement affiché.
  final List<Rect>? wordStartRects;
  // Taille de police des lettres au moment du décollage
  final double wordStartFontSize;
  // Appelé quand les lettres décollent (pour cacher celles de la zone d'écriture)
  final VoidCallback? onWordLiftOff;

  const VictoryModal({
    super.key,
    required this.starsEarned,
    required this.word,
    required this.indices,
    this.coinsEarned = 20,
    required this.onNext,
    this.wordStartRects,
    this.wordStartFontSize = 34,
    this.onWordLiftOff,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('assets/images/victory_background.png'),
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),
        child: Stack(
          children: [
            // 🌟 1. LES PAILLETTES EN ARRIÈRE-PLAN
            const Positioned.fill(
              child: SparkleBackground(),
            ),

            // CONTENU PRINCIPAL
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- 2. LES ÉTOILES ANIMÉES EN ARC DE CERCLE ---
                  SizedBox(
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 60,
                          bottom: 0,
                          child: _AnimatedStar(
                            isEarned: starsEarned >= 1,
                            angle: -0.2,
                            delay: 200,
                          ),
                        ),
                        Positioned(
                          bottom: 15,
                          child: _AnimatedStar(
                            isEarned: starsEarned >= 2,
                            scale: 1.2,
                            delay: 0,
                          ),
                        ),
                        Positioned(
                          right: 60,
                          bottom: 0,
                          child: _AnimatedStar(
                            isEarned: starsEarned >= 3,
                            angle: 0.2,
                            delay: 400,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // --- 3. TITRE ---
                  Text(
                    'Niveau 12',
                    style: AppTextStyles.title.copyWith(
                      fontSize: 32,
                      color: AppColors.primary,
                      shadows: [
                        Shadow(
                          color: Colors.white.withOpacity(0.8),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // --- 4. LA MASCOTTE + HALO MAGIQUE + BULLE ---
                  SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        // Halo magique pulsant
                        Positioned(
                          left: 30,
                          bottom: -10,
                          child: _PulsingGlow(
                            color: const Color(0xFF81C784), // Vert clair
                            size: 140,
                          ),
                        ),
                        // Mascotte
                        Positioned(
                          left: 50,
                          bottom: 0,
                          child: Image.asset(
                            'assets/images/mascot.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Bulle de dialogue
                        Positioned(
                          right: 85,
                          top: -20,
                          child: _buildSpeechBubble(_messageForStars(starsEarned)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- 5. LE MOT TROUVÉ (il "saute" depuis la zone d'écriture) ---
                  _FlyingWordRow(
                    word: word,
                    startRects: wordStartRects,
                    startFontSize: wordStartFontSize,
                    onLiftOff: onWordLiftOff,
                  ),

                  const SizedBox(height: 25),

                  // --- 6. RÉCOMPENSE (PIÈCES) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/coin_icon.png',
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+$coinsEarned pièces',
                        style: AppTextStyles.subtitle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          shadows: [
                            Shadow(
                              color: Colors.white.withOpacity(0.9),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // --- 7. BOUTON SUIVANT (AVEC EFFET SHINE SUBTIL) ---
                  _ShinyButton(
                    onTap: onNext,
                    text: 'SUIVANT',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _messageForStars(int stars) {
    switch (stars) {
      case 3:
        return 'Parfait !';
      case 2:
        return 'Bien joué !';
      default:
        return 'Tu as réussi !';
    }
  }

  Widget _buildSpeechBubble(String message) {
    const double size = 115;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/speech_bubble.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              size * 0.17,
              size * 0.20,
              size * 0.17,
              size * 0.30,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                message,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 15,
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
}

// =====================================================================
// 🌟 WIDGET : PAILLETTES (Sparkles)
// =====================================================================
class SparkleBackground extends StatefulWidget {
  const SparkleBackground({super.key});

  @override
  State<SparkleBackground> createState() => _SparkleBackgroundState();
}

class _SparkleBackgroundState extends State<SparkleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<SparkleParticle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Générer les particules
    for (int i = 0; i < 20; i++) {
      _particles.add(SparkleParticle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 4 + 2,
        speed: _random.nextDouble() * 0.5 + 0.2,
        angle: _random.nextDouble() * math.pi,
      ));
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
        return CustomPaint(
          painter: SparklePainter(_particles, _controller.value),
        );
      },
    );
  }
}

class SparkleParticle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double angle;
  SparkleParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.angle,
  });
}

class SparklePainter extends CustomPainter {
  final List<SparkleParticle> particles;
  final double time;

  SparklePainter(this.particles, this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.8);

    for (var p in particles) {
      // Calcul de la position avec un effet de "flottement"
      final currentY = (p.y + time * p.speed) % 1.0;
      final currentX = p.x + math.sin(time * math.pi * 2 + p.angle) * 0.02;

      // Opacité clignotante (scintillement)
      final opacity = (math.sin(time * math.pi * 4 + p.angle) + 1) / 2;
      paint.color = Colors.white.withOpacity(opacity * 0.9);

      // Dessine une petite étoile à 4 branches
      final path = Path();
      final cx = currentX * size.width;
      final cy = currentY * size.height;
      final r = p.size;

      path.moveTo(cx, cy - r);
      path.quadraticBezierTo(cx, cy, cx + r, cy);
      path.quadraticBezierTo(cx, cy, cx, cy + r);
      path.quadraticBezierTo(cx, cy, cx - r, cy);
      path.quadraticBezierTo(cx, cy, cx, cy - r);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SparklePainter oldDelegate) => true;
}

// =====================================================================
// 🌟 WIDGET : ÉTOILE ANIMÉE (Pop)
// =====================================================================
class _AnimatedStar extends StatelessWidget {
  final bool isEarned;
  final double angle;
  final double scale;
  final int delay;

  const _AnimatedStar({
    required this.isEarned,
    this.angle = 0.0,
    this.scale = 1.0,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.elasticOut, // Effet rebond
      builder: (context, value, child) {
        return Transform.scale(
          scale: value * scale,
          child: Transform.rotate(
            angle: angle,
            child: child,
          ),
        );
      },
      child: ColorFiltered(
        colorFilter: isEarned
            ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
            : const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
        child: Opacity(
          opacity: isEarned ? 1.0 : 0.3,
          child: Image.asset(
            'assets/images/star_icon.png',
            width: 65,
            height: 65,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// 🌟 WIDGET : HALO LUMINEUX PULSANT
// =====================================================================
class _PulsingGlow extends StatefulWidget {
  final Color color;
  final double size;

  const _PulsingGlow({required this.color, required this.size});

  @override
  State<_PulsingGlow> createState() => _PulsingGlowState();
}

class _PulsingGlowState extends State<_PulsingGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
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
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withOpacity(0.3 + (_controller.value * 0.2)),
                widget.color.withOpacity(0.0),
              ],
              stops: const [0.3, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// 🌟 WIDGET : BOUTON BRILLANT (Effet Shine Subtil)
// =====================================================================
class _ShinyButton extends StatefulWidget {
  final VoidCallback onTap;
  final String text;

  const _ShinyButton({required this.onTap, required this.text});

  @override
  State<_ShinyButton> createState() => _ShinyButtonState();
}

class _ShinyButtonState extends State<_ShinyButton>
    with SingleTickerProviderStateMixin {
  static const int _sweepMs = 900;  // durée de la traversée (rapide)
  static const int _pauseMs = 2100; // pause entre deux traversées

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // Durée d'un cycle complet = traversée + pause
      duration: const Duration(milliseconds: _sweepMs + _pauseMs),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        height: 64,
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Center(
                child: Text(
                  widget.text,
                  style: AppTextStyles.buttonText.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              // Effet de brillance subtil : un fin reflet en continu, sans pause
              LayoutBuilder(
                builder: (context, constraints) {
                  const double bandWidth = 46;
                  // Le reflet part juste en dehors à gauche et finit juste en dehors
                  // à droite : la boucle est invisible, sans temps mort.
                  final double startX = -(bandWidth + 15);
                  final double endX = constraints.maxWidth + 15;

                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      // Traversée à vitesse constante pendant _sweepMs, puis le reflet
                      // reste hors du bouton (progress = 1) jusqu'à la fin de la pause
                      final progress = ((_controller.value * (_sweepMs + _pauseMs)) / _sweepMs)
                          .clamp(0.0, 1.0);
                      final dx = startX + progress * (endX - startX);
                      return Transform.translate(
                        offset: Offset(dx, -18), // -18 : centre la bande verticalement
                        child: Transform.rotate(
                          angle: -0.3,
                          child: Container(
                            width: bandWidth,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(0.14),
                                  Colors.white.withOpacity(0.0),
                                ],
                                // Dégradé horizontal : bords doux, centre plus clair
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// 🔤 STYLE COMMUN DES LETTRES DU MOT (zone d'écriture -> modale)
// =====================================================================
TextStyle _wordLetterStyle({
  required Color color,
  required double fontSize,
  required FontWeight weight,
}) {
  // Même base que les lettres de la zone d'écriture : pas de changement de
  // police pendant le saut, donc aucune différence visible à l'atterrissage.
  return AppTextStyles.slotLetter.copyWith(
    color: color,
    fontSize: fontSize,
    fontWeight: weight,
    letterSpacing: 0,
    shadows: const <Shadow>[],
    decoration: TextDecoration.none,
  );
}

// =====================================================================
// 🔤 WIDGET : LE MOT QUI SAUTE DE LA ZONE D'ÉCRITURE VERS LA MODALE
// ---------------------------------------------------------------------
// Les vraies lettres de la modale restent invisibles tant que leur "double"
// vole dans l'overlay (au-dessus de tout). Chaque lettre atterrit à sa place,
// puis la vraie lettre prend le relais : même position, même style.
// =====================================================================
class _FlyingWordRow extends StatefulWidget {
  final String word;
  final List<Rect>? startRects;
  final double startFontSize;
  final VoidCallback? onLiftOff;

  const _FlyingWordRow({
    required this.word,
    required this.startRects,
    required this.startFontSize,
    this.onLiftOff,
  });

  @override
  State<_FlyingWordRow> createState() => _FlyingWordRowState();
}

class _FlyingWordRowState extends State<_FlyingWordRow>
    with SingleTickerProviderStateMixin {
  static const int _flightMs = 650; // durée du vol d'une lettre
  static const int _staggerMs = 45; // décalage entre deux lettres
  static const double _arcHeight = 46; // hauteur du "saut" (px)
  static const double _endFontSize = 20;

  late final AnimationController _controller;
  late final List<GlobalKey> _keys;
  OverlayEntry? _entry;
  List<Rect> _targetRects = const [];

  int get _count => widget.word.length;

  bool get _canFly =>
      widget.startRects != null && widget.startRects!.length == _count && _count > 0;

  double get _totalMs =>
      (_flightMs + _staggerMs * (_count > 0 ? _count - 1 : 0)).toDouble();

  @override
  void initState() {
    super.initState();
    _keys = List.generate(_count, (_) => GlobalKey());
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs.round()),
    );

    if (_canFly) {
      // Après le 1er affichage : on mesure où atterrir, puis on décolle
      WidgetsBinding.instance.addPostFrameCallback((_) => _startFlight());
    } else {
      _controller.value = 1.0; // pas de saut : lettres visibles directement
    }
  }

  void _startFlight() {
    if (!mounted) return;

    final targets = <Rect>[];
    for (final key in _keys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) {
        _controller.value = 1.0; // impossible de mesurer : on affiche le mot
        return;
      }
      targets.add(box.localToGlobal(Offset.zero) & box.size);
    }
    _targetRects = targets;

    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject() as RenderBox;
    final origin = overlayBox.localToGlobal(Offset.zero);

    _entry = OverlayEntry(builder: (_) => _buildFlight(origin));
    overlay.insert(_entry!);

    // Les lettres décollent : on cache celles de la zone d'écriture
    // (même image : l'overlay et ce callback sont appliqués ensemble)
    widget.onLiftOff?.call();

    _controller.forward().whenComplete(_removeEntry);
  }

  void _removeEntry() {
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }

  @override
  void dispose() {
    _removeEntry();
    _controller.dispose();
    super.dispose();
  }

  // Avancement (0 -> 1) du vol de la lettre i
  double _progress(int i, double elapsedMs) =>
      ((elapsedMs - i * _staggerMs) / _flightMs).clamp(0.0, 1.0);

  // --- Les vraies lettres de la modale (invisibles jusqu'à l'atterrissage) ---
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final elapsed = _controller.value * _totalMs;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_count, (i) {
            final landed = _progress(i, elapsed) >= 1.0;
            return Opacity(
              opacity: landed ? 1.0 : 0.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  key: _keys[i], // mesure de la case (sans la marge)
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.word[i],
                    style: _wordLetterStyle(
                      color: Colors.white,
                      fontSize: _endFontSize,
                      weight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // --- Les lettres en vol (dans l'overlay, au-dessus de la modale) ---
  Widget _buildFlight(Offset origin) {
    return Material(
      type: MaterialType.transparency,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final elapsed = _controller.value * _totalMs;
            final letters = <Widget>[];
            for (int i = 0; i < _count; i++) {
              final t = _progress(i, elapsed);
              if (t >= 1.0) continue; // atterrie : la vraie lettre est visible
              letters.add(_flyingLetter(i, t, origin));
            }
            return Stack(clipBehavior: Clip.none, children: letters);
          },
        ),
      ),
    );
  }

  Widget _flyingLetter(int i, double t, Offset origin) {
    final start = widget.startRects![i].shift(-origin);
    final end = _targetRects[i].shift(-origin);

    final e = Curves.easeInOutCubic.transform(t);

    // Trajectoire : ligne droite + arc vers le haut (le "saut")
    final center = Offset.lerp(start.center, end.center, e)! +
        Offset(0, -math.sin(math.pi * e) * _arcHeight);
    final size = Size.lerp(start.size, end.size, e)!;

    // Transformation visuelle : texte sombre sur la zone -> texte blanc sur case colorée
    final boxT = Curves.easeIn.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0));
    final startColor = AppTextStyles.slotLetter.color ?? AppColors.primary;
    final textColor = Color.lerp(startColor, Colors.white, boxT)!;
    final fontSize = widget.startFontSize + (_endFontSize - widget.startFontSize) * e;
    final weight = FontWeight.lerp(FontWeight.w900, FontWeight.bold, e)!;

    // Petite rotation ludique pendant le vol, alternée d'une lettre à l'autre
    final angle = math.sin(math.pi * t) * (i.isEven ? 0.15 : -0.15);

    return Positioned(
      left: center.dx - size.width / 2,
      top: center.dy - size.height / 2,
      width: size.width,
      height: size.height,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(boxT),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2 * boxT),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            widget.word[i],
            softWrap: false,
            style: _wordLetterStyle(
              color: textColor,
              fontSize: fontSize,
              weight: weight,
            ),
          ),
        ),
      ),
    );
  }
}