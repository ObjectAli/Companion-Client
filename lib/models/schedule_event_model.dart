class EventScheduleItem {
  final String id;
  final String title;
  final String category;
  final DateTime eventTime;
  final String locationName;
  final int maxParticipants;
  final int currentParticipants;
  final String imageUrl;
  final bool isSubscribed;
  final bool isOrganizer;

  const EventScheduleItem({
    required this.id,
    required this.title,
    required this.category,
    required this.eventTime,
    required this.locationName,
    required this.maxParticipants,
    required this.currentParticipants,
    required this.imageUrl,
    required this.isSubscribed,
    required this.isOrganizer
  });

  // Безопасный парсинг из JSON (DTO с бэка)
  factory EventScheduleItem.fromJson(Map<String, dynamic> json) {
    return EventScheduleItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Без названия',
      category: json['category']?.toString() ?? 'Другое',
      eventTime:
          DateTime.tryParse(json['eventTime']?.toString() ?? '') ??
          DateTime.now(),
      locationName: json['locationName']?.toString() ?? 'Место не указано',
      maxParticipants: _parseInt(json['maxParticipants']),
      currentParticipants: _parseInt(json['currentParticipants']),
      imageUrl: json['imageUrl'].toString(),
      isSubscribed: json['isSubscribed'] == true,
      isOrganizer: json['isOrganizer'] == true
    );
  }

  // Хелперы для безопасного парсинга чисел
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // Геттеры для удобного отображения (аналогично EventModel)
  String get formattedDate {
    const months = [
      'ЯНВ',
      'ФЕВ',
      'МАР',
      'АПР',
      'МАЙ',
      'ИЮН',
      'ИЮЛ',
      'АВГ',
      'СЕН',
      'ОКТ',
      'НОЯ',
      'ДЕК',
    ];
    return '${eventTime.day} ${months[eventTime.month - 1]}';
  }

  String get formattedTime {
    final hours = eventTime.hour.toString().padLeft(2, '0');
    final minutes = eventTime.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }
}
