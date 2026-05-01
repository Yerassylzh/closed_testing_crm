class Developer {
  final int? id;
  final String name;
  final String chatLink;
  final String? notes;

  Developer({
    this.id,
    required this.name,
    required this.chatLink,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'chat_link': chatLink,
      'notes': notes,
    };
  }

  factory Developer.fromMap(Map<String, dynamic> map) {
    return Developer(
      id: map['id'],
      name: map['name'],
      chatLink: map['chat_link'],
      notes: map['notes'],
    );
  }

  Developer copyWith({
    int? id,
    String? name,
    String? chatLink,
    String? notes,
  }) {
    return Developer(
      id: id ?? this.id,
      name: name ?? this.name,
      chatLink: chatLink ?? this.chatLink,
      notes: notes ?? this.notes,
    );
  }
}
