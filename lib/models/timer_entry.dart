// lib/models/timer_entry.dart

class TimerEntry {
  final String id;
  int minutes;
  int seconds;
  String label;

  TimerEntry({
    required this.id,
    this.minutes = 0,
    this.seconds = 30,
    this.label = '',
  });

  int get totalSeconds => minutes * 60 + seconds;

  TimerEntry copyWith({int? minutes, int? seconds, String? label}) {
    return TimerEntry(
      id: id,
      minutes: minutes ?? this.minutes,
      seconds: seconds ?? this.seconds,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'minutes': minutes,
        'seconds': seconds,
        'label': label,
      };

  factory TimerEntry.fromJson(Map<String, dynamic> json) => TimerEntry(
        id: json['id'] as String,
        minutes: json['minutes'] as int,
        seconds: json['seconds'] as int,
        label: json['label'] as String? ?? '',
      );
}
