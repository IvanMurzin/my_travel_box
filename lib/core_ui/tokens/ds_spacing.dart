class DSSpacing {
  const DSSpacing({
    required this.xs,
    required this.s,
    required this.m,
    required this.l,
    required this.xl,
    required this.x2l,
    required this.x3l,
  });

  final double xs;
  final double s;
  final double m;
  final double l;
  final double xl;
  final double x2l;
  final double x3l;

  static const DSSpacing base = DSSpacing(
    xs: 4,
    s: 8,
    m: 12,
    l: 16,
    xl: 24,
    x2l: 32,
    x3l: 40,
  );
}
