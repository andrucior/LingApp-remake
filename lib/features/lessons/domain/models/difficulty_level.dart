/// The proficiency level a [Lesson] targets.
enum DifficultyLevel {
  beginner,
  intermediate,
  advanced;

  /// Parses a level from its JSON name, falling back to [DifficultyLevel.beginner].
  static DifficultyLevel fromJson(String? value) =>
      DifficultyLevel.values.asNameMap()[value] ?? DifficultyLevel.beginner;

  /// Serializes this level to its JSON name.
  String toJson() => name;
}
