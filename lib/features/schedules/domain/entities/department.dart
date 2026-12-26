/// Immutable school department metadata.
class Department {
  const Department({
    required this.id,
    required this.icon,
    required this.name,
    required this.shortName,
    required this.bgColorHex,
    required this.borderColorHex,
    required this.accentColorHex,
  });

  final String id;
  final String icon;
  final String name;
  final String shortName;
  final String bgColorHex;
  final String borderColorHex;
  final String accentColorHex;

  String get displayLabel => '$icon $name';
}
