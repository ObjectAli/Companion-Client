import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../config/auth_storage.dart';
import 'schedule_event_model.dart';

class ScheduleModel extends ChangeNotifier {
  bool _isLoadingOrganize = false;
  bool _isLoadingAttend = false;
  String? _error;

  List<EventScheduleItem> _organizeEvents = [];
  List<EventScheduleItem> _attendEvents = [];

  bool get isLoadingOrganize => _isLoadingOrganize;
  bool get isLoadingAttend => _isLoadingAttend;
  String? get error => _error;
  List<EventScheduleItem> get organizeEvents => _organizeEvents;
  List<EventScheduleItem> get attendEvents => _attendEvents;

  Future<void> fetchOrganizeEvents() async {
    _isLoadingOrganize = true;
    _error = null;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      final response = await http.get(
        Uri.parse('${AppConfig.eventsUrl}/schedule/organize'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        final dynamic dataWrapper = decoded['data'];

        // Универсальный поиск списка внутри data
        List<dynamic> dataList = _extractList(dataWrapper);

        _organizeEvents = dataList
            .map((json) => EventScheduleItem.fromJson(json))
            .toList();
      } else {
        _error = 'Ошибка загрузки: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Ошибка сети или формата данных.';
    } finally {
      _isLoadingOrganize = false;
      notifyListeners();
    }
  }

  Future<void> fetchAttendEvents() async {
    _isLoadingAttend = true;
    _error = null;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      final response = await http.get(
        Uri.parse('${AppConfig.eventsUrl}/schedule/attend'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        final dynamic dataWrapper = decoded['data'];

        List<dynamic> dataList = _extractList(dataWrapper);

        _attendEvents = dataList
            .map((json) => EventScheduleItem.fromJson(json))
            .toList();
      } else {
        _error = 'Ошибка загрузки: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Ошибка сети или формата данных.';
    } finally {
      _isLoadingAttend = false;
      notifyListeners();
    }
  }

  /// Универсальный метод для извлечения списка из любой структуры
  List<dynamic> _extractList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data; // Если это уже список

    if (data is Map<String, dynamic>) {
      // Добавили 'dto' в начало списка, так как знаем, что бэк его использует
      final keysToTry = ['dto', 'content', 'records', 'items', 'list'];

      for (final key in keysToTry) {
        if (data.containsKey(key) && data[key] is List) {
          return data[key];
        }
      }

      // Если ни один ключ не подошел, выводим ключи в консоль для отладки
      debugPrint(
        'Не найдено поле со списком. Доступные ключи: ${data.keys.toList()}',
      );
    }

    return [];
  }
}
