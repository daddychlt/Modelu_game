import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/level_model.dart';
import '../services/user_repository.dart';

// --- EVENTS ---
abstract class GameEvent {}
class LoadLevel extends GameEvent {
  final int levelId;
  LoadLevel(this.levelId);
}
class LetterTapped extends GameEvent {
  final String letter;
  final int index;
  LetterTapped(this.letter, this.index);
}
class ClearLetterTapped extends GameEvent {
  final int index;
  ClearLetterTapped(this.index);
}
class UseHelp extends GameEvent {
  final HelpType type;
  UseHelp(this.type);
}
enum HelpType { revealLetter, removeUnused, revealWord, nameImage }

// --- STATES ---
enum GameStatus { loading, playing, won, error }

class GameState {
  final GameStatus status;
  final Level? currentLevel;
  final List<String?> currentInput;
  final List<int?> currentInputKeyIndex;
  final List<bool> usedKeyboardKeys;
  final List<bool> disabledKeys;
  final String errorMessage;
  final int starsEarned;
  final int faultPoints;
  final int coinsEarned;
  final bool isReplay;

  GameState({
    this.status = GameStatus.loading,
    this.currentLevel,
    this.currentInput = const [],
    this.currentInputKeyIndex = const [],
    this.usedKeyboardKeys = const [],
    this.disabledKeys = const [],
    this.errorMessage = '',
    this.starsEarned = 0,
    this.faultPoints = 0,
    this.coinsEarned = 0,
    this.isReplay = false,
  });

  GameState copyWith({
    GameStatus? status,
    Level? currentLevel,
    List<String?>? currentInput,
    List<int?>? currentInputKeyIndex,
    List<bool>? usedKeyboardKeys,
    List<bool>? disabledKeys,
    String? errorMessage,
    int? starsEarned,
    int? faultPoints,
    int? coinsEarned,
    bool? isReplay,
  }) {
    return GameState(
      status: status ?? this.status,
      currentLevel: currentLevel ?? this.currentLevel,
      currentInput: currentInput ?? this.currentInput,
      currentInputKeyIndex: currentInputKeyIndex ?? this.currentInputKeyIndex,
      usedKeyboardKeys: usedKeyboardKeys ?? this.usedKeyboardKeys,
      disabledKeys: disabledKeys ?? this.disabledKeys,
      errorMessage: errorMessage ?? this.errorMessage,
      starsEarned: starsEarned ?? this.starsEarned,
      faultPoints: faultPoints ?? this.faultPoints,
      coinsEarned: coinsEarned ?? this.coinsEarned,
      isReplay: isReplay ?? this.isReplay,
    );
  }
}

// --- BLOC ---
class GameBloc extends Bloc<GameEvent, GameState> {
  final int worldId;

  GameBloc({required this.worldId}) : super(GameState()) {
    on<LoadLevel>(_onLoadLevel);
    on<LetterTapped>(_onLetterTapped);
    on<ClearLetterTapped>(_onClearLetterTapped);
    on<UseHelp>(_onUseHelp);
  }

  Future<void> _onLoadLevel(LoadLevel event, Emitter<GameState> emit) async {
    emit(state.copyWith(status: GameStatus.loading));
    try {
      final String response = await rootBundle.loadString('assets/levels/world_$worldId.json');
      final List<dynamic> data = json.decode(response);
      
      final levelJson = data.firstWhere(
        (json) => json['id'] == event.levelId,
        orElse: () => data[0],
      );
      
      final level = Level.fromJson(levelJson);
      final isReplay = UserRepository.isLevelCompleted(worldId, event.levelId);

      // 👇 MODIFICATION ICI : On pré-remplit les espaces
      final initialInput = List<String?>.generate(
        level.word.length,
        (i) => level.word[i] == ' ' ? ' ' : null,
      );

      emit(state.copyWith(
        status: GameStatus.playing,
        currentLevel: level,
        currentInput: initialInput, // 👈 Utilisation de initialInput
        currentInputKeyIndex: List<int?>.filled(level.word.length, null), 
        usedKeyboardKeys: List<bool>.filled(level.availableLetters.length, false),
        disabledKeys: List<bool>.filled(level.availableLetters.length, false),
        faultPoints: 0,
        isReplay: isReplay,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: GameStatus.error, 
        errorMessage: "Impossible de charger le monde $worldId : $e",
      ));
    }
  }

  void _onLetterTapped(LetterTapped event, Emitter<GameState> emit) {
    if (state.status != GameStatus.playing) return;

    final currentInput = List<String?>.from(state.currentInput);
    final currentInputKeyIndex = List<int?>.from(state.currentInputKeyIndex); 
    final usedKeys = List<bool>.from(state.usedKeyboardKeys);

    int emptyIndex = currentInput.indexOf(null);

    if (emptyIndex != -1) {
      currentInput[emptyIndex] = event.letter;
      currentInputKeyIndex[emptyIndex] = event.index; 
      usedKeys[event.index] = true;

      if (!currentInput.contains(null)) {
        final guessedWord = currentInput.join();
        if (guessedWord == state.currentLevel!.word) {
          int calculatedStars = 3;
          if (state.faultPoints >= 3) calculatedStars = 1;
          else if (state.faultPoints >= 1) calculatedStars = 2;

          emit(state.copyWith(
            currentInput: currentInput,
            currentInputKeyIndex: currentInputKeyIndex,
            usedKeyboardKeys: usedKeys,
            status: GameStatus.won,
            starsEarned: calculatedStars,
          ));
          return;
        } else {
          emit(state.copyWith(
            currentInput: currentInput,
            currentInputKeyIndex: currentInputKeyIndex,
            usedKeyboardKeys: usedKeys,
            errorMessage: "Ce n'est pas ça, réessaie !",
            faultPoints: state.faultPoints + 1,
          ));
          return;
        }
      }

      emit(state.copyWith(
        currentInput: currentInput,
        currentInputKeyIndex: currentInputKeyIndex,
        usedKeyboardKeys: usedKeys,
        errorMessage: '',
      ));
    }
  }

  void _onClearLetterTapped(ClearLetterTapped event, Emitter<GameState> emit) {
    if (state.status != GameStatus.playing) return;
    
    // 👇 MODIFICATION ICI : On ne peut pas effacer un espace
    if (state.currentLevel!.word[event.index] == ' ') return;

    if (state.currentInput[event.index] != null) {
      final currentInput = List<String?>.from(state.currentInput);
      final currentInputKeyIndex = List<int?>.from(state.currentInputKeyIndex);
      final usedKeys = List<bool>.from(state.usedKeyboardKeys);
      
      int? keyIndex = currentInputKeyIndex[event.index]; 
      
      currentInput[event.index] = null;
      currentInputKeyIndex[event.index] = null;
      
      if (keyIndex != null) usedKeys[keyIndex] = false;

      emit(state.copyWith(
        currentInput: currentInput,
        currentInputKeyIndex: currentInputKeyIndex,
        usedKeyboardKeys: usedKeys,
        errorMessage: '', 
      ));
    }
  }

  Future<void> _onUseHelp(UseHelp event, Emitter<GameState> emit) async {
    if (state.status != GameStatus.playing) return;

    int cost = 0;
    switch (event.type) {
      case HelpType.nameImage: cost = 30; break;
      case HelpType.revealLetter: cost = 50; break;
      case HelpType.removeUnused: cost = 80; break;
      case HelpType.revealWord: cost = 150; break;
    }

    final success = await UserRepository.spendCoins(cost);
    if (!success) {
      emit(state.copyWith(errorMessage: "Pas assez de pièces !"));
      return;
    }

    final currentInput = List<String?>.from(state.currentInput);
    final currentInputKeyIndex = List<int?>.from(state.currentInputKeyIndex);
    final usedKeys = List<bool>.from(state.usedKeyboardKeys);
    final disabledKeys = List<bool>.from(state.disabledKeys);
    final word = state.currentLevel!.word;

    int addedFaults = 0;

    switch (event.type) {
      case HelpType.revealLetter:
        int emptyIndex = currentInput.indexOf(null);
        if (emptyIndex != -1) {
          String correctLetter = word[emptyIndex];
          currentInput[emptyIndex] = correctLetter;
          int keyIndex = state.currentLevel!.availableLetters.indexWhere(
            (l) => l == correctLetter && !usedKeys[state.currentLevel!.availableLetters.indexOf(l)]
          );
          if (keyIndex != -1) usedKeys[keyIndex] = true;
          addedFaults = 1;
        }
        break;

      case HelpType.revealWord:
        for (int i = 0; i < word.length; i++) {
          currentInput[i] = word[i];
        }
        for (int i = 0; i < usedKeys.length; i++) {
          usedKeys[i] = true;
        }
        addedFaults = 3;
        break;

      case HelpType.removeUnused:
        for (int i = 0; i < state.currentLevel!.availableLetters.length; i++) {
          if (!word.contains(state.currentLevel!.availableLetters[i])) {
            disabledKeys[i] = true;
          }
        }
        addedFaults = 2;
        break;

      case HelpType.nameImage:
        emit(state.copyWith(errorMessage: "Indice : ${state.currentLevel!.indices.first}"));
        addedFaults = 1;
        break;
    }

    bool won = !currentInput.contains(null) && currentInput.join() == word;

    emit(state.copyWith(
      currentInput: currentInput,
      currentInputKeyIndex: currentInputKeyIndex,
      usedKeyboardKeys: usedKeys,
      disabledKeys: disabledKeys,
      faultPoints: state.faultPoints + addedFaults,
      status: won ? GameStatus.won : state.status,
      starsEarned: won ? (state.faultPoints + addedFaults >= 3 ? 1 : 2) : state.starsEarned,
      errorMessage: event.type == HelpType.nameImage ? state.errorMessage : '',
    ));
  }
}