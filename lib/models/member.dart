class Member {
  final String id;
  final String name;
  final String iconKey;
  List<String> assignedChores;

  Member({
    required this.id,
    required this.name,
    required this.iconKey,
    this.assignedChores = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconKey': iconKey,
      'assignedChores': assignedChores,
    };
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      name: json['name'],
      iconKey: json['iconKey'],
      assignedChores: List<String>.from(json['assignedChores'] ?? []),
    );
  }
}