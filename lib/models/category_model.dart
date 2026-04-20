// category_model.dart
class Category {
  final String label;
  final String value;
  final String icon;
  final int color;

  Category({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'value': value,
      'icon': icon,
      'color': color,
    };
  }

  // Create from Map
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      label: map['label'],
      value: map['value'],
      icon: map['icon'],
      color: map['color'],
    );
  }
}