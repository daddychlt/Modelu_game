# MODELÜ

### Écoute les sons, devine le mot !

**Modelü** est un jeu mobile de réflexion et de vocabulaire. Observe les indices, écoute les sons et retrouve le mot caché lettre par lettre. Chaque réponse correcte te fait avancer dans un univers coloré, gagner des pièces et compléter ta collection.

<p align="center">
  <img src="./Capture%20d%27%C3%A9cran%202026-12-02%20171918.png" width="220" alt="Écran d'accueil de Modelü, avec la progression et le bouton Jouer">
</p>

## Au programme

- **Des énigmes à résoudre** à partir d’images, d’indices et de sons.
- **Une carte d’aventure** pour progresser de niveau en niveau à travers différents mondes.
- **Des aides en jeu** pour débloquer une lettre ou révéler le mot si tu es coincé.
- **Des récompenses** : pièces, étoiles et succès à gagner au fil des parties.
- **Des quêtes et défis** pour varier les objectifs.
- **Un profil joueur** pour retrouver ta progression et tes statistiques.
- **Une boutique et une collection** pour prolonger l’aventure.

## Aperçu du jeu

<table>
  <tr>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-10-27%20013639.png" width="200" alt="Écran de jeu : indices visuels et lettres à choisir">
      <br><strong>Résous les énigmes</strong>
    </td>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-11-05%20110024.png" width="200" alt="Écran de victoire après la réussite d'un niveau">
      <br><strong>Célèbre tes victoires</strong>
    </td>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-11-12%20174537.png" width="200" alt="Carte de progression avec les niveaux de l'aventure">
      <br><strong>Explore la carte</strong>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-11-12%20134743.png" width="200" alt="Profil joueur avec statistiques et succès récents">
      <br><strong>Suis ta progression</strong>
    </td>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-11-13%20100930.png" width="200" alt="Tutoriel qui explique comment jouer">
      <br><strong>Apprends à jouer</strong>
    </td>
    <td align="center">
      <img src="./Capture%20d%27%C3%A9cran%202026-11-20%20234800.png" width="200" alt="Écran de chargement Modelü">
      <br><strong>Entre dans l'univers Modelü</strong>
    </td>
  </tr>
</table>

## Technologies

- **Flutter et Dart** pour l’application.
- **Firebase Authentication et Cloud Firestore** pour les services et les données en ligne.
- **Hive** pour le stockage local.
- **BLoC** pour la gestion des états.

## Lancer le projet

Le projet Flutter se trouve dans le dossier [`modelu_game/`](./modelu_game/).

```bash
cd modelu_game
flutter pub get
flutter run
```

Le projet utilise Firebase. Pour exécuter l’application avec votre propre projet Firebase, configurez les applications Android et iOS avec vos fichiers de configuration Firebase avant de la lancer.

## Structure du projet

```text
modelu_game/
├── assets/       # Images, illustrations et données des niveaux
├── lib/
│   ├── blocs/    # Gestion des états
│   ├── models/   # Modèles du jeu, des niveaux et des quêtes
│   ├── screens/  # Écrans de l’application
│   ├── services/ # Données utilisateur et quêtes
│   └── widgets/  # Composants d’interface réutilisables
└── test/         # Tests
```

---

<p align="center"><em>Un indice, un mot, une nouvelle aventure.</em></p>