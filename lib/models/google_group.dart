class GoogleGroup {
  final int? id;
  final String name;
  final String link;

  GoogleGroup({
    this.id,
    required this.name,
    required this.link,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'link': link,
    };
  }

  factory GoogleGroup.fromMap(Map<String, dynamic> map) {
    return GoogleGroup(
      id: map['id'],
      name: map['name'],
      link: map['link'],
    );
  }

  GoogleGroup copyWith({
    int? id,
    String? name,
    String? link,
  }) {
    return GoogleGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      link: link ?? this.link,
    );
  }
}
