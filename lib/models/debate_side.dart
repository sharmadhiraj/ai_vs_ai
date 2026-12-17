enum DebateSide {
  a("Side A"),
  b("Side B");

  const DebateSide(this.label);

  final String label;

  DebateSide get opponent => this == a ? b : a;
}
