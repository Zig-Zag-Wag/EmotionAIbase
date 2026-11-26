// Shared JSON helpers for local adapters (no external serialization package).

Map<String, Object?>? readParams(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is Map<Object?, Object?>) {
    return Map<String, Object?>.from(raw);
  }
  return null;
}

List<Map<String, Object?>> readRows(Object? raw) {
  if (raw is! List<Object?>) {
    return const <Map<String, Object?>>[];
  }
  return raw
      .whereType<Map<Object?, Object?>>()
      .map((row) => Map<String, Object?>.from(row))
      .toList(growable: false);
}

String newId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}';
