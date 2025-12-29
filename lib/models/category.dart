const String tableCategories = 'categories';

class CategoryFields {
  static const String id = '_id';
  static const String name = 'name';
}

class Category {
  final int? id;
  final String name;

  Category({this.id, required this.name});

  Category copyWith({int? id, String? name}) {
    return Category(id: id ?? this.id, name: name ?? this.name);
  }

  Map<String, dynamic> toMap() {
    return {CategoryFields.id: id, CategoryFields.name: name};
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map[CategoryFields.id] as int?, name: map[CategoryFields.name] as String);
  }
}