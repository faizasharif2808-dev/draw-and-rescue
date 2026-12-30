class Level {
  const Level(
    this.leftEdge,
    this.rightEdge,
    this.henGround, {
    this.rocks = const [],
    this.hurdles = const [],
    this.water = false,
    this.spikes = const [],
    this.wind = 0,
    this.ice = false,
    this.ink = 1,
  });

  final double leftEdge;
  final double rightEdge;
  final double henGround; // smaller value = higher ground
  final List<double> rocks; // x positions of falling rocks
  final List<double> hurdles; // x positions the chick jumps over
  final bool water;
  final List<double> spikes; // cover these with a line
  final double wind; // pushes falling rocks sideways
  final bool ice; // chick slides faster
  final double ink; // share of the normal ink

  // Spoken and shown when the level starts.
  String get tip {
    if (spikes.isNotEmpty) return 'Cover the spikes!';
    if (wind != 0) return 'Windy! Move your roof.';
    if (ice) return 'Ice! The chick is fast.';
    if (ink < 1) return 'Little ink. Draw short!';
    if (rocks.isNotEmpty) return 'Draw a bridge and a roof!';
    return 'Draw a bridge!';
  }
}

const levels = [
  Level(-1, 1, 1.5),
  Level(-1.5, 1.5, 1.5),
  Level(-2, 2, 1.5),
  Level(-2.5, 2.5, 1.5, ink: 0.8),
  Level(-3, 3, 1.5),
  Level(-1.5, 1.5, 1),
  Level(-2, 2, 0.5, spikes: [-3.2]),
  Level(-2, 2.5, -0.3),
  Level(-1, 1, 1.5, rocks: [-3]),
  Level(-2, 2, 0.5, rocks: [-3]),
  Level(-1.5, 1.5, 1.5, rocks: [3]),
  Level(-1.5, 1.5, 1.5, rocks: [-3, 3]),
  Level(-2, 2, 1.5, water: true, hurdles: [-3.2], ice: true),
  Level(-2, 1.5, 1.5, water: true, hurdles: [3], spikes: [-3.2]),
  Level(-2.5, 2, 1, rocks: [-3]),
  Level(-2, 2, 0.2, water: true, hurdles: [-3.2], ice: true),
  Level(-2, 1.5, 0.8, water: true, hurdles: [2.8]),
  Level(-2, 2, 1.5, rocks: [-3, 3]),
  Level(-3, 3, 1, water: true, ink: 0.8),
  Level(-2, 1.5, 0.8, water: true, rocks: [-3], hurdles: [2.8]),
  Level(-2.5, 2.5, 0.5, water: true, spikes: [3.3]),
  Level(-2, 2, -0.3, water: true),
  Level(-2, 1.5, 1.5, rocks: [-3], hurdles: [3], wind: -0.7),
  Level(-2, 2, 1.5, water: true, rocks: [3], hurdles: [-3.2]),
  Level(-3, 2, 1.5, rocks: [3]),
  Level(-2, 2, 0.2, rocks: [-3, 3], wind: -0.7),
  Level(-1.5, 1.5, 1.5, water: true, hurdles: [-3.2, 3]),
  Level(-2, 2, 0.5, water: true, rocks: [-3, 3]),
  Level(-2, 1.5, 0.2, water: true, rocks: [-3], hurdles: [2.8]),
  Level(-2, 2, 0.8, water: true, rocks: [3], hurdles: [-3.2]),
];
