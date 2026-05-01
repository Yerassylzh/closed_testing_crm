class DeveloperApp {
  final int? id;
  final int developerId;
  final String name;
  final String link;

  DeveloperApp({
    this.id,
    required this.developerId,
    required this.name,
    required this.link,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'developer_id': developerId,
      'name': name,
      'link': link,
    };
  }

  factory DeveloperApp.fromMap(Map<String, dynamic> map) {
    return DeveloperApp(
      id: map['id'],
      developerId: map['developer_id'],
      name: map['name'],
      link: map['link'],
    );
  }

  DeveloperApp copyWith({
    int? id,
    int? developerId,
    String? name,
    String? link,
  }) {
    return DeveloperApp(
      id: id ?? this.id,
      developerId: developerId ?? this.developerId,
      name: name ?? this.name,
      link: link ?? this.link,
    );
  }
}
