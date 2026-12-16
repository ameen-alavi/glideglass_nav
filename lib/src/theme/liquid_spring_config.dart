/// Configures the spring simulation physics used for settling animations in [LiquidGlassNavBar].
class LiquidSpringConfig {
  /// The virtual mass of the glass indicator lens.
  ///
  /// Higher values result in greater inertia and momentum. Must be strictly positive.
  final double mass;

  /// The tension/stiffness coefficient of the spring.
  ///
  /// Higher values pull the lens faster towards the target tab. Must be strictly positive.
  final double stiffness;

  /// The friction/damping coefficient of the spring.
  ///
  /// Controls how quickly oscillations decay. Must be strictly positive.
  final double damping;

  const LiquidSpringConfig({
    this.mass = 1.0,
    this.stiffness = 240.0,
    this.damping = 22.0,
  })  : assert(mass > 0.0, 'mass must be strictly positive.'),
        assert(stiffness > 0.0, 'stiffness must be strictly positive.'),
        assert(damping > 0.0, 'damping must be strictly positive.');

  /// Critically damped Apple-style fluid spring (default).
  static const LiquidSpringConfig standard = LiquidSpringConfig(
    mass: 1.0,
    stiffness: 240.0,
    damping: 22.0,
  );

  /// Playful, elastic settling physics with subtle dynamic bounce.
  static const LiquidSpringConfig bouncy = LiquidSpringConfig(
    mass: 1.0,
    stiffness: 280.0,
    damping: 17.0,
  );

  /// Rapid, snappy settling with immediate resting stabilization.
  static const LiquidSpringConfig firm = LiquidSpringConfig(
    mass: 1.0,
    stiffness: 320.0,
    damping: 28.0,
  );

  /// Creates a copy of this configuration with the given fields replaced.
  LiquidSpringConfig copyWith({
    double? mass,
    double? stiffness,
    double? damping,
  }) {
    return LiquidSpringConfig(
      mass: mass ?? this.mass,
      stiffness: stiffness ?? this.stiffness,
      damping: damping ?? this.damping,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LiquidSpringConfig &&
        other.mass == mass &&
        other.stiffness == stiffness &&
        other.damping == damping;
  }

  @override
  int get hashCode => Object.hash(mass, stiffness, damping);
}
