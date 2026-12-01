class Area {
  Area({
    required this.country,
    required this.type,
    required this.id,
    required this.name,
    required this.path,
    required this.selectable,
    required this.children,
    this.ids = const {},
    this.warningAreas = const {},
  });
  final String country, type, id, name;
  final List<String> path;
  final Map<String, String> ids;
  final Map<String, String> warningAreas;
  final bool selectable;
  final List<Area> children;
  String get key => '$country/$type/$id';
  String get breadcrumb => path.join(' › ');
}
