import 'package:flutter/material.dart';
import 'package:plan_app/controller/app_provider.dart';
import 'package:plan_app/controller/event_provider.dart';
import 'package:plan_app/controller/task_provider.dart';
import 'package:plan_app/core/constants/functions.dart';
import 'package:plan_app/model/event_model.dart';
import 'package:plan_app/view/add_event_screen/add_event_screen.dart';
import 'package:plan_app/widgets/event_widget.dart';
import 'package:plan_app/widgets/task_widget.dart';
import 'package:provider/provider.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  @override
  void initState() {
    context.read<TaskProvider>().getTasks();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        context.read<AppProvider>().changeTabIndexActivity(
          index: 0,
          context: context,
        );
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          centerTitle: true,
          title: Text(
            'ACTIVITIES',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: 1.2,
              color: Color.fromRGBO(78, 79, 202, 1),
            ),
          ),
          leading: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Icon(Icons.arrow_back_ios),
            ),
          ),
        ),
        body: SafeArea(
          child: Consumer<AppProvider>(
            builder: (context, provider, child) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6FA),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                provider.changeTabIndexActivity(
                                  index: 0,
                                  context: context,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: provider.tabIndexActivity == 0
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    provider.tabIndexActivity == 0 ? 20 : 0,
                                  ),
                                  boxShadow: provider.tabIndexActivity == 0
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.04,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'TASKS',
                                  style: TextStyle(
                                    color: provider.tabIndexActivity == 0
                                        ? Color.fromRGBO(78, 79, 202, 1)
                                        : Color(0xFF626677),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                provider.changeTabIndexActivity(
                                  index: 1,
                                  context: context,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: provider.tabIndexActivity == 1
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    provider.tabIndexActivity == 1 ? 20 : 0,
                                  ),
                                  boxShadow: provider.tabIndexActivity == 1
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.04,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'EVENTS',
                                  style: TextStyle(
                                    color: provider.tabIndexActivity == 1
                                        ? Color.fromRGBO(78, 79, 202, 1)
                                        : Color(0xFF626677),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  provider.tabIndexActivity == 0
                      ? Expanded(
                          child: Consumer<TaskProvider>(
                            builder: (context, provider, child) {
                              return (provider.tasks.isEmpty ||
                                      provider.tasks
                                          .where(
                                            (element) =>
                                                element.isCompleted == true,
                                          )
                                          .isEmpty)
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 40,
                                        ),
                                        child: Text(
                                          'No task added or Completed tasks',
                                          style: TextStyle(
                                            color: Color(0xFF626677),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: provider.tasks
                                          .where(
                                            (element) =>
                                                element.isCompleted == true,
                                          )
                                          .length,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, index) {
                                        final task = provider.tasks
                                            .where(
                                              (element) =>
                                                  element.isCompleted == true,
                                            )
                                            .toList()[index];
                                        Color statusColor = const Color(
                                          0xFF5A5A6D,
                                        );
                                        Color statusBgColor = const Color(
                                          0xFFF2F2F7,
                                        );
                                        if (task.priority == 'High') {
                                          statusColor = const Color(0xFFBA2244);
                                          statusBgColor = const Color(
                                            0xFFFBECEE,
                                          );
                                        } else if (task.priority == 'Medium') {
                                          statusColor = const Color(0xFF4A4ADE);
                                          statusBgColor = const Color(
                                            0xFFEDECFB,
                                          );
                                        }
                                        return TaskWidget(
                                          status: task.priority.toUpperCase(),
                                          statusColor: statusColor,
                                          statusBgColor: statusBgColor,
                                          category: task.category,
                                          title: task.title,
                                          isCompleted: task.isCompleted,
                                          isActive:
                                              index == 0 && !task.isCompleted,
                                          onToggle: () => provider
                                              .toggleTaskCompletion(task.id),
                                          onDelete: () =>
                                              provider.deleteTask(task.id),
                                          task: task,
                                        );
                                      },
                                    );
                            },
                          ),
                        )
                      : Expanded(
                          child: Consumer<EventProvider>(
                            builder: (context, eventProvider, child) {
                              return (eventProvider.events.isEmpty ||
                                      eventProvider.events
                                          .where(
                                            (element) =>
                                                element.isCompleted == true,
                                          )
                                          .isEmpty)
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 40,
                                        ),
                                        child: Text(
                                          'No event added or no attended events',
                                          style: TextStyle(
                                            color: Color(0xFF626677),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      physics: NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(height: 12),
                                      itemCount: eventProvider.events
                                          .where(
                                            (element) =>
                                                element.isCompleted == true,
                                          )
                                          .length,
                                      itemBuilder: (context, index) {
                                        final EventModel event = eventProvider
                                            .events
                                            .where(
                                              (element) =>
                                                  element.isCompleted == true,
                                            )
                                            .toList()[index];
                                        return EventWidget(
                                          title: event.title,
                                          date: event.date,
                                          time: event.time,
                                          location: event.location,
                                          color: getRandomLightColor(),
                                          isCompleted: event.isCompleted,
                                          onToggle: () => eventProvider
                                              .toggleEventCompletion(
                                                event
                                                    .createAt
                                                    .millisecondsSinceEpoch
                                                    .toString(),
                                              ),
                                          onEdit: () {},
                                          onDelete: () =>
                                              eventProvider.deleteEvent(
                                                event
                                                    .createAt
                                                    .millisecondsSinceEpoch
                                                    .toString(),
                                                event.id,
                                              ),
                                        );
                                      },
                                    );
                            },
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
