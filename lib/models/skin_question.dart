class SkinQuestion {
  final String question;
  final List<SkinAnswer> answers;

  const SkinQuestion({
    required this.question,
    required this.answers,
  });
}

class SkinAnswer {
  final String text;
  final String category;
  final int score;

  const SkinAnswer({
    required this.text,
    required this.category,
    required this.score,
  });
}
