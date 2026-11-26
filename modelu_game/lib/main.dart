import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/user_repository.dart';
import 'services/quest_repository.dart'; // 👈 NOUVEAU

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Hive
  await Hive.initFlutter();
  await Hive.openBox('app_settings');
  await Hive.openBox('quests'); // 👈 NOUVEAU : ouvre la box des quêtes

  // Profil joueur (existant)
  UserRepository.getProfile();

  // 👇 NOUVEAU : Initialisation des quêtes (reset quotidien/hebdo + sync)
  await QuestRepository.init();

  runApp(const ModeluGameApp());
}

class ModeluGameApp extends StatelessWidget {
  const ModeluGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modelu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}