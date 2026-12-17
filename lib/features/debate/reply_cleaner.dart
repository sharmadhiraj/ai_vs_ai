class ReplyCleaner {
  const ReplyCleaner._();

  static final _markdown = RegExp("[*_#`>~]");
  static final _spaces = RegExp(r"\s+");
  static final _sideLabel = RegExp(
    r"^side\s*[ab]\s*[:\-]\s*",
    caseSensitive: false,
  );
  static final _sentence = RegExp("[^.!?]+[.!?]+");

  static String strip(String raw) {
    return raw
        .replaceAll(_markdown, "")
        .replaceAll(_spaces, " ")
        .trim()
        .replaceFirst(_sideLabel, "");
  }

  static String finish(String raw, {int maxSentences = 2}) {
    final String text = strip(raw);
    final List<String> sentences = _sentence
        .allMatches(text)
        .map((match) => match.group(0)!.trim())
        .toList();
    if (sentences.length <= maxSentences) return text;
    return sentences.take(maxSentences).join(" ");
  }
}
