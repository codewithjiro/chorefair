import 'package:intl/intl.dart';

class Chore {
  final String id;
  final String title;
  final int difficultyPoints;
  final DateTime? dueDate;
  final String assignedToMemberId;
  final String category;
  bool done;

  Chore({
    required this.id,
    required this.title,
    required this.difficultyPoints,
    this.dueDate,
    required this.assignedToMemberId,
    required this.category,
    this.done = false,
  });

  String get formattedDueDate {
    if (dueDate == null) return 'No due date';
    return DateFormat('MMM d, yyyy').format(dueDate!);
  }

  bool get isOverdue {
    if (dueDate == null || done) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'difficultyPoints': difficultyPoints,
      'dueDate': dueDate?.toIso8601String(),
      'assignedToMemberId': assignedToMemberId,
      'category': category,
      'done': done,
    };
  }

  factory Chore.fromJson(Map<String, dynamic> json) {
    return Chore(
      id: json['id'],
      title: json['title'],
      difficultyPoints: json['difficultyPoints'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      assignedToMemberId: json['assignedToMemberId'],
      category: json['category'],
      done: json['done'] ?? false,
    );
  }

  Chore copyWith({
    String? id,
    String? title,
    int? difficultyPoints,
    DateTime? dueDate,
    String? assignedToMemberId,
    String? category,
    bool? done,
  }) {
    return Chore(
      id: id ?? this.id,
      title: title ?? this.title,
      difficultyPoints: difficultyPoints ?? this.difficultyPoints,
      dueDate: dueDate ?? this.dueDate,
      assignedToMemberId: assignedToMemberId ?? this.assignedToMemberId,
      category: category ?? this.category,
      done: done ?? this.done,
    );
  }
}