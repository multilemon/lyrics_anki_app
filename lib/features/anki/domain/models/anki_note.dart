class AnkiNote {
  const AnkiNote({
    required this.front,
    required this.back,
    required this.categoryTag,
    required this.tags,
  });

  final String front;
  final String back;
  final String categoryTag;
  final List<String> tags;
}
