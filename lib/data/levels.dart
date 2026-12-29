class Level {
  const Level(
    this.leftEdge,
    this.rightEdge,
    this.henGround, {
    this.rocks = const [],
    this.hurdles = const [],
    this.water = false,
  });

  final double leftEdge;
  final double rightEdge;
  final double henGround; // smaller value = higher ground
  final List<double> rocks; // x positions of falling rocks
  final List<double> hurdles; // x positions the chick jumps over
  final bool water;
}

const levels = [
  Level(-1.5, 1.5, 1.5),
  Level(-2, 2, 1.5),
  Level(-3, 3, 1.5),
  Level(-2, 2, 0.5),
  Level(-2, 2.5, -0.3),
  Level(-1, 1, 1.5, rocks: [-3]),
  Level(-1.5, 1.5, 1.5, rocks: [-3, 3]),
  Level(-2, 2, 1.5, water: true, hurdles: [-3.2]),
  Level(-2, 1.5, 1.5, water: true, hurdles: [3]),
  Level(-1.5, 1.5, 0.8, water: true, rocks: [-3], hurdles: [2.8]),
];
