import 'dart:convert';

Stream<String> parseSseData(Stream<List<int>> bytes) async* {
  final Stream<String> lines = bytes
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in lines) {
    if (!line.startsWith("data:")) continue;
    final String data = line.substring(5).trim();
    if (data == "[DONE]") return;
    if (data.isNotEmpty) yield data;
  }
}
