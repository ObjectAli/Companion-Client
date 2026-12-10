//Модель для управления состоянием подпиской на мероприятие


// import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../config/auth_storage.dart';

class EventSubscriptionModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<bool> toggleSubscription(String eventId, bool isSubscribed) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      // Выбираем метод: POST (подписаться) или DELETE (отписаться)
      final url = Uri.parse('${AppConfig.eventsUrl}/$eventId/subscribe');
      
      final response = isSubscribed
          ? await http.delete(url, headers: {
              if (token != null) 'Authorization': 'Bearer $token',
            })
          : await http.post(url, headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            });

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true; // Успех
      } else {
        _error = 'Ошибка: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _error = 'Ошибка сети';
      debugPrint('Subscription error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}