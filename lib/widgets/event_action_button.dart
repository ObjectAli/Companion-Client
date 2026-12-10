import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../models/event_subscription_model.dart';

class EventActionButton extends StatelessWidget {
  final String eventId;
  final bool isOrganizer;
  final bool isSubscribed;
  final double price;
  final VoidCallback onActionComplete; // Колбэк, чтобы обновить состояние на экране

  const EventActionButton({
    super.key,
    required this.eventId,
    required this.isOrganizer,
    required this.isSubscribed,
    required this.price,
    required this.onActionComplete,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EventSubscriptionModel(),
      child: Consumer<EventSubscriptionModel>(
        builder: (context, model, child) {
          // 1. ЛОГИКА ВЫБОРА ТЕКСТА И ЦВЕТА
          String buttonText;
          Color buttonColor;
          VoidCallback? onPressed;

          if (isOrganizer) {
            // Если я организатор -> Удалить
            buttonText = 'Удалить мероприятие';
            buttonColor = Colors.blueGrey;
            onPressed = () async {
              // TODO: Вызов метода удаления (DELETE /events/{id})
              // Пока просто покажем SnackBar для теста
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Логика удаления в разработке')),
              );
            };
          } else if (isSubscribed) {
            // Если подписан -> Отменить участие (графитовый)
            buttonText = 'Отменить участие';
            buttonColor = AppColors.grey; // Или Colors.blueGrey для "графитового"
            onPressed = () async {
              final success = await model.toggleSubscription(eventId, true);
              if (success && context.mounted) onActionComplete();
            };
          } else {
            // Если не подписан -> Записаться / Оплатить
            buttonText = price == 0 ? 'Записаться бесплатно' : 'Оплатить участие';
            buttonColor = AppColors.primaryBlue;
            onPressed = () async {
              final success = await model.toggleSubscription(eventId, false);
              if (success && context.mounted) onActionComplete();
            };
          }

          // 2. ОТРИСОВКА КНОПКИ
          return SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: model.isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: model.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}