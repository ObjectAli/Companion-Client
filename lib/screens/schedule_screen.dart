import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_colors.dart';
import '../config/app_config.dart';
import '../models/schedule_model.dart';
import '../models/schedule_event_model.dart';
import '../widgets/header.dart';
import '../widgets/event_item.dart';
import 'event_card.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Загружаем данные при первом открытии экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final model = context.read<ScheduleModel>();
      // Если данные еще не загружены - грузим
      if (model.organizeEvents.isEmpty) model.fetchOrganizeEvents();
      if (model.attendEvents.isEmpty) model.fetchAttendEvents();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // --- ЗАГОЛОВОК И ВКЛАДКИ ---
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppConfig.maxWidth),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      const Header(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                        ), // <--- Отступы 20px слева и справа
                        child: TabBar(
                          controller: _tabController,
                          labelColor: AppColors.primaryBlue,
                          unselectedLabelColor: AppColors.grey,
                          indicatorColor: AppColors
                              .primaryBlackSea, // Цвет линии под вкладкой
                          indicatorSize: TabBarIndicatorSize
                              .tab, // Линия на всю ширину вкладки
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 15,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 15,
                          ),
                          tabs: const [
                            Tab(text: 'Я организую'),
                            Tab(text: 'Я иду'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // --- КОНТЕНТ ВКЛАДОК ---
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppConfig.maxWidth,
                  ),
                  child: Consumer<ScheduleModel>(
                    builder: (context, model, child) {
                      if (model.error != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 50,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  model.error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: () {
                                    model.fetchOrganizeEvents();
                                    model.fetchAttendEvents();
                                  },
                                  child: const Text('Повторить'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTabContent(
                            isLoading: model.isLoadingOrganize,
                            events: model.organizeEvents,
                            isOrganizer: true,
                          ),
                          _buildTabContent(
                            isLoading: model.isLoadingAttend,
                            events: model.attendEvents,
                            isOrganizer: false,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent({
    required bool isLoading,
    required List<EventScheduleItem> events,
    required bool isOrganizer,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (events.isEmpty) {
      return _buildEmptyState(isOrganizer);
    }
    return _buildEventList(events, isOrganizer: isOrganizer);
  }

  // --- СПИСОК МЕРОПРИЯТИЙ ---
  Widget _buildEventList(List<EventScheduleItem> events, {required bool isOrganizer}) {
  if (events.isEmpty) {
    return _buildEmptyState(isOrganizer);
  }

  return ListView.separated(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
    itemCount: events.length,
    separatorBuilder: (_, _) => const SizedBox(height: 20),
    itemBuilder: (context, index) {
      final event = events[index];

      return EventScheduleCard(
        event: event,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EventDetailsScreen(eventId: event.id),
            ),
          );
        },
      );
    },
  );
}

  // --- ПУСТОЕ СОСТОЯНИЕ ---
  Widget _buildEmptyState(bool isOrganizer) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOrganizer ? Icons.event_note : Icons.explore_off,
              size: 80,
              color: AppColors.grey.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              isOrganizer
                  ? 'Вы еще не создали ни одного мероприятия'
                  : 'Вы пока никуда не записались',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
