import '../domain/character.dart';
import '../domain/habit_profile.dart';
import '../domain/voice_profile.dart';

/// C2 timbre resolution port.
abstract interface class TimbrePort {
  Future<TimbreProfile> resolve(String characterId);

  List<TimbreProfile> get availableTimbres;
}

/// C5 tone resolution port (independent from timbre).
abstract interface class TonePort {
  Future<ToneProfile> resolve(String characterId);

  List<ToneProfile> get availableTones;
}

/// C4 character card CRUD port.
abstract interface class CharacterPort {
  Future<CharacterCard> upsert(CharacterCard card);

  Future<CharacterCard?> getById(String id);

  Future<List<CharacterCard>> listAll();

  Future<void> delete(String id);
}

/// C6 habit resolution and persistence port.
abstract interface class HabitPort {
  Future<HabitProfile> resolve(String characterId);

  Future<void> save(HabitProfile profile);
}
