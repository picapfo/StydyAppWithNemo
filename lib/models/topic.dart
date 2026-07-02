import 'package:flutter/material.dart';

class Topic {
  final String id;
  final String title;
  final String icon;
  final String colorHex;
  final int lessonsCount;
  final String description;
  int onlineCount;
  double progress;

  Topic({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorHex,
    required this.lessonsCount,
    required this.description,
    this.onlineCount = 0,
    this.progress = 0.0,
  });

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String,
      colorHex: json['color'] as String,
      lessonsCount: json['lessons_count'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      onlineCount: json['online_count'] as int? ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'color': colorHex,
      'lessons_count': lessonsCount,
      'description': description,
    };
  }
}
