import 'package:flutter/material.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:plan_app/view/add_task_screen/add_task_screen.dart';

class TaskWidget extends StatelessWidget {
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final String category;
  final String title;
  final bool isCompleted;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool isActive;
  final TaskModel task;

  const TaskWidget({
    Key? key,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    required this.category,
    required this.title,
    required this.isCompleted,
    required this.onToggle,
    required this.onDelete,
    this.isActive = false,
    required this.task,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFF8F8FC) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            width: 2,
            color: isActive ? Color(0xFF5B54CC) : Colors.transparent,
          ),
        ),
        boxShadow: isCompleted
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: IntrinsicHeight(
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  // if (isActive)
                  //   Container(width: 4, color: const Color(0xFF5B54CC)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Checkbox
                          GestureDetector(
                            onTap: onToggle,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? const Color(0xFF908CE1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isCompleted
                                      ? Colors.transparent
                                      : const Color(
                                          0xFF5B54CC,
                                        ).withOpacity(0.5),
                                  width: 1.5,
                                ),
                              ),
                              child: isCompleted
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 18,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusBgColor,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: statusColor,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    if (category.isNotEmpty &&
                                        category != '') ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        category,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF8A8D9F),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? const Color(0xFF9194A3)
                                        : const Color(0xFF1F2232),
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                            ),
                          ),
                          // Delete button
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              children: [
                                if (!isCompleted)
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AddTaskScreen(
                                            task: task,
                                            isUpdate: true,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color(0xFF6A65D8),
                                      size: 20,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                IconButton(
                                  onPressed: onDelete,
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFBA2244),
                                    size: 20,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: Color(0xFF8A8D9F),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.date,
                        style: TextStyle(
                          fontSize: 11,
                          color: isCompleted
                              ? const Color(0xFF9194A3)
                              : Color(0xFF5B54CC),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 12,
                        color: Color(0xFF8A8D9F),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: isCompleted
                              ? const Color(0xFF9194A3)
                              : Color(0xFF5B54CC),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
