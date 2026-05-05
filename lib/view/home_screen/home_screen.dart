import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:plan_app/controller/app_provider.dart';
import 'package:plan_app/controller/event_provider.dart';
import 'package:plan_app/controller/task_provider.dart';
import 'package:plan_app/core/constants/functions.dart';
import 'package:plan_app/data/event.dart';
import 'package:plan_app/data/task.dart';
import 'package:plan_app/model/event_model.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:plan_app/view/activities_screen/activities_screen.dart';
import 'package:plan_app/view/add_event_screen/add_event_screen.dart';
import 'package:plan_app/view/add_task_screen/add_task_screen.dart';
import 'package:provider/provider.dart';
import 'package:plan_app/widgets/task_widget.dart';
import 'package:plan_app/widgets/event_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(
        context,
        listen: false,
      ).changeTabIndex(context: context);
      Provider.of<TaskProvider>(context, listen: false).getTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFD),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Consumer<AppProvider>(
            builder: (context, provider, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Greeting & Date
                  // RichText(
                  //   text: TextSpan(
                  //     children: [
                  //       // TextSpan(
                  //       //   text: getGreeting(),
                  //       //   style: TextStyle(
                  //       //     fontSize: 32,
                  //       //     fontWeight: FontWeight.w700,
                  //       //     color: Color(0xFF6A65D8),
                  //       //     letterSpacing: -0.5,
                  //       //   ),
                  //       // ),

                  //     ],
                  //   ),
                  // ),
                  SizedBox(
                    child: DefaultTextStyle(
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6A65D8),
                        letterSpacing: -0.5,
                      ),
                      child: AnimatedTextKit(
                        totalRepeatCount: 1,
                        animatedTexts: [
                          TyperAnimatedText(
                            speed: Duration(milliseconds: 300),
                            getGreeting(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Transform.rotate(
                    angle: -0.2,
                    child: const Text('👋', style: TextStyle(fontSize: 40)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    getCurrentDateAndDay(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF626677),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Toggle tabs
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
                                provider.changeTabIndex(
                                  index: 0,
                                  context: context,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: provider.tabIndex == 0
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    provider.tabIndex == 0 ? 20 : 0,
                                  ),
                                  boxShadow: provider.tabIndex == 0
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
                                    color: provider.tabIndex == 0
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
                                provider.changeTabIndex(
                                  index: 1,
                                  context: context,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: provider.tabIndex == 1
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    provider.tabIndex == 1 ? 20 : 0,
                                  ),
                                  boxShadow: provider.tabIndex == 1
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
                                    color: provider.tabIndex == 1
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
                  const SizedBox(height: 40),

                  // Daily Focus Header
                  provider.tabIndex == 0
                      ? Consumer<TaskProvider>(
                          builder: (context, taskProvider, child) {
                            final totalTasks = taskProvider.tasks.length;
                            final completedTasks = taskProvider.tasks
                                .where((t) => t.isCompleted)
                                .length;
                            final percentage = totalTasks == 0
                                ? 0
                                : (completedTasks / totalTasks * 100).toInt();

                            return Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Daily Focus',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF1F2232),
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Task Cards
                                if (taskProvider.tasks.isEmpty ||
                                    taskProvider.tasks.every(
                                      (element) => element.isCompleted,
                                    ))
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 40,
                                      ),
                                      child: Text(
                                        'No task added',
                                        style: TextStyle(
                                          color: Color(0xFF626677),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: taskProvider.tasks
                                        .where((e) => !e.isCompleted)
                                        .length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final task = taskProvider.tasks
                                          .where((e) => !e.isCompleted)
                                          .toList()[index];

                                      Color statusColor = const Color(
                                        0xFF5A5A6D,
                                      );
                                      Color statusBgColor = const Color(
                                        0xFFF2F2F7,
                                      );

                                      if (task.priority == 'High') {
                                        statusColor = const Color(0xFFBA2244);
                                        statusBgColor = const Color(0xFFFBECEE);
                                      } else if (task.priority == 'Medium') {
                                        statusColor = const Color(0xFF4A4ADE);
                                        statusBgColor = const Color(0xFFEDECFB);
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
                                        onToggle: () => taskProvider
                                            .toggleTaskCompletion(task.id),
                                        onDelete: () =>
                                            taskProvider.deleteTask(task.id),
                                        task: task,
                                      );
                                    },
                                  ),
                                const SizedBox(height: 24),
                              ],
                            );
                          },
                        )
                      : Consumer<EventProvider>(
                          builder: (context, eventProvider, child) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Upcoming Events',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1F2232),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 16),

                              if (eventProvider.events.isEmpty ||
                                  eventProvider.events.every(
                                    (element) => element.isCompleted,
                                  ))
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 40),
                                    child: Text(
                                      'No events added',
                                      style: TextStyle(
                                        color: Color(0xFF626677),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ListView.separated(
                                  physics: NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemCount: eventProvider.events
                                      .where((e) => !e.isCompleted)
                                      .length,
                                  itemBuilder: (context, index) {
                                    final EventModel event = eventProvider
                                        .events
                                        .where((e) => !e.isCompleted)
                                        .toList()[index];
                                    return EventWidget(
                                      title: event.title,
                                      date: event.date,
                                      time: event.time,
                                      location: event.location,
                                      color: getRandomLightColor(),
                                      isCompleted: event.isCompleted,
                                      onToggle: () =>
                                          eventProvider.toggleEventCompletion(
                                            event
                                                .createAt
                                                .millisecondsSinceEpoch
                                                .toString(),
                                          ),
                                      onEdit: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AddEventScreen(
                                                  event: event,
                                                  isUpdate: true,
                                                ),
                                          ),
                                        );
                                      },
                                      onDelete: () => eventProvider.deleteEvent(
                                        event.createAt.millisecondsSinceEpoch
                                            .toString(),
                                        event.id,
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => appProvider.tabIndex == 0
                        ? AddTaskScreen()
                        : AddEventScreen(),
                  ),
                );
              },
              backgroundColor: const Color(0xFF6A65D8),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(Icons.add, size: 32, color: Colors.white),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(Icons.paste_outlined, 'TASKS', true, () {}),
              _buildNavItem(
                Icons.timeline_outlined,
                'Activities',
                false,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ActivitiesScreen()),
                ),
              ),
              // _buildNavItem(Icons.timer_outlined, 'FOCUS', false),
              // _buildNavItem(
              //   Icons.settings_outlined,
              //   'Settings',
              //   false,
              //   () {},
              //   // Navigator.push(
              //   //   context,
              //   //   MaterialPageRoute(builder: (context) => SettingsScreen()),
              //   // ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isSelected,
    Function()? onTap,
  ) {
    final color = isSelected
        ? const Color(0xFF6A65D8)
        : const Color(0xFFAAAAAC);
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFF4F3FF)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
