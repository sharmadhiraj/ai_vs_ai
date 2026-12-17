import 'dart:convert';

import 'package:ai_vs_ai/data/sse_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("yields data payloads across arbitrary chunk boundaries", () async {
    final List<int> bytes = utf8.encode(
      "data: {\"a\":1}\n\n: keep-alive\ndata: {\"a\":2}\n\ndata: [DONE]\n\ndata: {\"a\":3}\n",
    );
    final Stream<List<int>> chunks = Stream.fromIterable([
      bytes.sublist(0, 9),
      bytes.sublist(9, 30),
      bytes.sublist(30),
    ]);

    expect(await parseSseData(chunks).toList(), ["{\"a\":1}", "{\"a\":2}"]);
  });

  test("keeps multibyte characters split across chunks intact", () async {
    final List<int> bytes = utf8.encode("data: café\n");
    final Stream<List<int>> chunks = Stream.fromIterable([
      bytes.sublist(0, 10),
      bytes.sublist(10),
    ]);

    expect(await parseSseData(chunks).toList(), ["café"]);
  });
}
