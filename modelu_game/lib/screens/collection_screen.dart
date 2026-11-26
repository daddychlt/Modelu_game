import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// =====================================================================
// MODÈLES DE DONNÉES (Mockés pour l'instant)
// =====================================================================
class PhotoItem {
  final String imagePath;
  final String title;
  PhotoItem({required this.imagePath, required this.title});
}

class MascotItem {
  final String id; // identifiant UNIQUE (plusieurs mascottes peuvent partager la même image)
  final String imagePath;
  final String name;
  final bool isUnlocked;
  MascotItem({required this.id, required this.imagePath, required this.name, required this.isUnlocked});
}

class DecorItem {
  final String id; // identifiant UNIQUE
  final String imagePath;
  final String name;
  final bool isUnlocked;
  DecorItem({required this.id, required this.imagePath, required this.name, required this.isUnlocked});
}

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _bgController;
  late TabController _tabController;

  // --- ÉTATS DES ÉQUIPEMENTS ---
  // On compare des identifiants (et non des chemins d'image : toutes les mascottes
  // utilisent la même image pour l'instant, elles apparaissaient donc toutes "ÉQUIPÉ")
  String _equippedMascotId = 'plante';
  String _equippedDecorId = 'foret';

  // Filtre niveaux de gris QUI CONSERVE la transparence du PNG.
  // (BlendMode.saturation avec une couleur opaque remplissait de gris tout le
  // fond transparent de l'image : c'est ce qui donnait ce grand bloc gris.)
  static const ColorFilter _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  // --- DONNÉES MOCKÉES ---
  final List<PhotoItem> _photos = [
    PhotoItem(imagePath: 'assets/images/home_background.png', title: 'La Forêt Magique'),
    PhotoItem(imagePath: 'assets/images/victory_background.png', title: 'Victoire'),
    PhotoItem(imagePath: 'assets/images/confetti.png', title: 'Confettis'),
    PhotoItem(imagePath: 'assets/images/mascot.png', title: 'La Mascotte'),
  ];

  final List<MascotItem> _mascots = [
    MascotItem(id: 'plante', imagePath: 'assets/images/mascot.png', name: 'Plante Verte', isUnlocked: true),
    MascotItem(id: 'flamme', imagePath: 'assets/images/mascot.png', name: 'Flamme', isUnlocked: true),
    MascotItem(id: 'eau', imagePath: 'assets/images/mascot.png', name: 'Goutte d\'Eau', isUnlocked: false),
    MascotItem(id: 'etoile', imagePath: 'assets/images/mascot.png', name: 'Étoile', isUnlocked: false),
  ];

  final List<DecorItem> _decors = [
    DecorItem(id: 'foret', imagePath: 'assets/images/home_background.png', name: 'Forêt Mystique', isUnlocked: true),
    DecorItem(id: 'aurore', imagePath: 'assets/images/home_background.png', name: 'Aurore Boréale', isUnlocked: true),
    DecorItem(id: 'dunes', imagePath: 'assets/images/home_background.png', name: 'Dunes Dorées', isUnlocked: false),
    DecorItem(id: 'galaxie', imagePath: 'assets/images/home_background.png', name: 'Galaxie', isUnlocked: false),
  ];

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

    _tabController = TabController(length: 3, vsync: this);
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

  // Image avec repli propre si l'asset est introuvable (au lieu d'un écran d'erreur rouge)
  Widget _image(String path, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.primary.withOpacity(0.08),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.primary.withOpacity(0.4),
        ),
      ),
    );
  }

  // Affiche un message en remplaçant le précédent (évite l'empilement de snackbars)
  void _showMessage(ScaffoldMessengerState messenger, String text) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Fond par défaut si l'image échoue
      body: Stack(
        children: [
          // --- FOND FLOUTÉ ANIMÉ ---
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              // Construit UNE seule fois (seul le zoom change à chaque image)
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Image.asset(
                  'assets/images/victory_background.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.primary.withOpacity(0.1),
                  ),
                ),
              ),
              builder: (context, child) {
                final scale = 1.0 + (Curves.easeInOut.transform(_bgController.value) * 0.1);
                return Transform.scale(scale: scale, child: child);
              },
            ),
          ),

          // --- CONTENU ---
          Column(
            children: [
              // --- BARRE DU HAUT ---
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
                    Tab(text: 'Album'),
                    Tab(text: 'Mascottes'),
                    Tab(text: 'Décors'),
                  ],
                ),
              ),

              // --- CONTENU DES ONGLETS ---
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAlbumTab(),
                    _buildMascotsTab(),
                    _buildDecorsTab(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // ONGLET 1 : ALBUM PHOTO
  // =====================================================================
  Widget _buildAlbumTab() {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 10 + MediaQuery.of(context).padding.bottom),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.9,
      ),
      itemCount: _photos.length,
      itemBuilder: (context, index) {
        final photo = _photos[index];
        final start = 0.1 + (index * 0.1);
        
        return _buildAnimatedItem(
          start: start.clamp(0.0, 1.0),
          end: (start + 0.3).clamp(0.0, 1.0),
          child: GestureDetector(
            onTap: () => _showPhotoPreview(context, photo),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.75),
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
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: _image(photo.imagePath, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      photo.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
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

  // =====================================================================
  // ONGLET 2 : MASCOTTES
  // =====================================================================
  Widget _buildMascotsTab() {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        const hPadding = 20.0;
        const spacing = 15.0;
        // Largeur d'une carte pour 2 colonnes. floor() évite qu'un arrondi
        // flottant fasse passer la 2e carte à la ligne.
        final itemWidth =
            ((constraints.maxWidth - hPadding * 2 - spacing) / 2).floorToDouble();

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(hPadding, 10, hPadding, 10 + bottomInset),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            alignment: WrapAlignment.center,
            children: [
              for (int index = 0; index < _mascots.length; index++)
                _buildMascotCard(index, itemWidth),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMascotCard(int index, double itemWidth) {
    final mascot = _mascots[index];
    final isEquipped = _equippedMascotId == mascot.id;
    final start = 0.1 + (index * 0.1);

    // Image : les mascottes verrouillées sont grisées (transparence conservée)
    final image = _image(mascot.imagePath, height: 100, fit: BoxFit.contain);

    return _buildAnimatedItem(
      start: start.clamp(0.0, 1.0),
      end: (start + 0.3).clamp(0.0, 1.0),
      child: SizedBox(
        width: itemWidth,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isEquipped ? AppColors.secondary : Colors.white.withOpacity(0.9),
              width: isEquipped ? 3 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isEquipped
                    ? AppColors.secondary.withOpacity(0.3)
                    : Colors.black.withOpacity(0.05),
                blurRadius: isEquipped ? 15 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: mascot.isUnlocked
                    ? image
                    : Opacity(
                        opacity: 0.5,
                        child: ColorFiltered(colorFilter: _grayscale, child: image),
                      ),
              ),

              // Nom
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  mascot.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Bouton Équiper / Équipé, ou cadenas si verrouillée
              if (mascot.isUnlocked)
                _buildEquipButton(
                  isEquipped: isEquipped,
                  onTap: () {
                    setState(() => _equippedMascotId = mascot.id);
                    _showMessage(ScaffoldMessenger.of(context), '${mascot.name} équipé(e) !');
                  },
                )
              else
                const Icon(Icons.lock_outline, color: Colors.grey, size: 20),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // Bouton ÉQUIPER / ÉQUIPÉ (partagé par les mascottes et les décors)
  Widget _buildEquipButton({required bool isEquipped, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: isEquipped ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isEquipped ? Colors.grey.shade300 : AppColors.secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isEquipped ? 'ÉQUIPÉ' : 'ÉQUIPER',
          style: AppTextStyles.subtitle.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: isEquipped ? Colors.grey.shade600 : AppColors.primary,
          ),
        ),
      ),
    );
  }

  // =====================================================================
  // ONGLET 3 : DÉCORS
  // =====================================================================
  Widget _buildDecorsTab() {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 10 + MediaQuery.of(context).padding.bottom),
      itemCount: _decors.length,
      itemBuilder: (context, index) {
        final decor = _decors[index];
        final isEquipped = _equippedDecorId == decor.id;
        final start = 0.1 + (index * 0.1);

        final preview = _image(
          decor.imagePath,
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
        );

        return _buildAnimatedItem(
          start: start.clamp(0.0, 1.0),
          end: (start + 0.3).clamp(0.0, 1.0),
          child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isEquipped ? AppColors.secondary : Colors.white.withOpacity(0.9),
                width: isEquipped ? 3 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isEquipped
                      ? AppColors.secondary.withOpacity(0.3)
                      : Colors.black.withOpacity(0.05),
                  blurRadius: isEquipped ? 15 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Aperçu du décor
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                  child: Stack(
                    children: [
                      decor.isUnlocked
                          ? preview
                          : ColorFiltered(colorFilter: _grayscale, child: preview),
                      if (!decor.isUnlocked)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withOpacity(0.3),
                            child: const Center(
                              child: Icon(Icons.lock, color: Colors.white, size: 40),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Infos et bouton
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          decor.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (decor.isUnlocked)
                        _buildEquipButton(
                          isEquipped: isEquipped,
                          onTap: () {
                            setState(() => _equippedDecorId = decor.id);
                            _showMessage(ScaffoldMessenger.of(context), '${decor.name} équipé !');
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================================
  // DIALOG : APERÇU PHOTO (Télécharger / Fond d'écran)
  // =====================================================================
  void _showPhotoPreview(BuildContext context, PhotoItem photo) {
    // On récupère le messenger AVANT d'ouvrir le dialog : après Navigator.pop,
    // le contexte du dialog n'existe plus et ScaffoldMessenger.of(...) plante.
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image en grand (Flexible : une image haute ne déborde plus de l'écran)
              Flexible(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _image(photo.imagePath, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Boutons d'action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.download_rounded,
                    label: 'Télécharger',
                    onTap: () {
                      Navigator.pop(dialogContext);
                      _showMessage(messenger, 'Image enregistrée dans la galerie !');
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.wallpaper_rounded,
                    label: 'Fond d\'écran',
                    onTap: () {
                      Navigator.pop(dialogContext);
                      _showMessage(messenger, 'Définie comme fond d\'écran !');
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.subtitle.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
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
      child: Row(
        children: [
          _Custom3DBackButton(
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Collection',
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
// WIDGET : BOUTON RETOUR 3D IMMERSIF AVEC REBOND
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