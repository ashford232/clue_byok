import 'dart:convert';

class ClueModel {
  final String id;
  final String title;
  final String? description;
  final String image;
  final String output;
  final String? model;
  final DateTime createdAt;

  new({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.output,
    required this.createdAt, this.model,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'model': model,
      'output': output,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ClueModel.fromMap(Map<String, dynamic> map) {
    return ClueModel(
      id: map['id'] ?? "",
      title: map['title'] ?? "",
      description: map['description'],
      image: map['image'] ?? "",
      model: map['model'] ?? "",
      output: map['output'] ?? "",
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  String toJson() => json.encode(toMap());

  factory ClueModel.fromJson(String source) =>
      ClueModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(covariant ClueModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.description == description &&
        other.image == image &&
        other.model == model &&
        other.output == output &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        model.hashCode ^
        description.hashCode ^
        image.hashCode ^
        output.hashCode ^
        createdAt.hashCode;
  }

  ClueModel copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    String? model,
    String? output,
    DateTime? createdAt,
  }) {
    return ClueModel(
      id: id ?? this.id,
      title: title ?? this.title,
      model: model ?? this.model,
      description: description ?? this.description,
      image: image ?? this.image,
      output: output ?? this.output,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
