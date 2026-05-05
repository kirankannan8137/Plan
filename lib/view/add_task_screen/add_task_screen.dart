import 'package:flutter/material.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:provider/provider.dart';
import 'package:plan_app/controller/task_provider.dart';
import 'package:plan_app/core/constants/functions.dart';

class AddTaskScreen extends StatefulWidget {
  final bool isUpdate;
  final TaskModel? task;
  const AddTaskScreen({super.key, this.isUpdate = false, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late TextEditingController _taskTitleController;

  @override
  void initState() {
    _taskTitleController = TextEditingController(
      text: widget.isUpdate
          ? (widget.task != null ? widget.task!.title : '')
          : '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isUpdate && widget.task != null) {
        context.read<TaskProvider>().updateDateTime(
          widget.task!.date == 'Today'
              ? DateTime.now()
              : convertStringToDate(widget.task!.date),
        );
        if (widget.task!.time != "none" || widget.task!.time != '') {
          context.read<TaskProvider>().updateTime(
            convertStringToTime(widget.task!.time),
          );
        }
        int priorityIndex = 0;
        if (widget.task!.priority == 'High') {
          priorityIndex = 2;
        } else if (widget.task!.priority == "Medium") {
          priorityIndex = 1;
        } else {
          priorityIndex = 0;
        }
        context.read<TaskProvider>().updatePriority(priorityIndex);
        if (widget.task!.category.isNotEmpty) {
          int categoryIndex = 0;
          if (widget.task!.category == 'Work') {
            categoryIndex = 0;
          } else if (widget.task!.category == "Personal") {
            categoryIndex = 1;
          } else if (widget.task!.category == "Health") {
            categoryIndex = 2;
          } else {
            categoryIndex = 3;
          }
          context.read<TaskProvider>().updateCategoryBoolList(categoryIndex);
          context.read<TaskProvider>().updateCategory(widget.task!.category);
        } else {
          context.read<TaskProvider>().updateCategory('');
        }
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _taskTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        context.read<TaskProvider>().clearData();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFAFF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF8B8B9B)),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
          title: const Text(
            'Create Task',
            style: TextStyle(
              color: Color(0xFF1E1E2C),
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: (widget.isUpdate && widget.task == null)
            ? Center(child: Text('Something went wrong'))
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('TASK TITLE'),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7FA),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextFormField(
                              controller: _taskTitleController,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'What needs to be done?',
                                hintStyle: TextStyle(
                                  color: Color(0xFFD0D0E0),
                                  fontSize: 18,
                                ),
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7FA),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Consumer<TaskProvider>(
                              builder: (context, value, child) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle('SCHEDULE'),
                                  const SizedBox(height: 16),
                                  GestureDetector(
                                    onTap: () async {
                                      DateTime? selectedDate =
                                          await showDatePicker(
                                            context: context,
                                            initialDate: widget.isUpdate
                                                ? convertStringToDate(
                                                    widget.task!.date,
                                                  )
                                                : DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                      value.updateDateTime(
                                        selectedDate ?? DateTime.now(),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_outlined,
                                            color: Color(0xFF4C4CE0),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          const Expanded(
                                            child: Text(
                                              'Select Date',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            formatDate(value.selectedDate),
                                            style: TextStyle(
                                              color: Colors.grey[500],
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GestureDetector(
                                    onTap: () async {
                                      TimeOfDay? selectedTime =
                                          await showTimePicker(
                                            context: context,
                                            initialTime: widget.isUpdate
                                                ? convertStringToTime(
                                                    widget.task!.time,
                                                  )
                                                : TimeOfDay.now(),
                                          );
                                      if (selectedTime != null) {
                                        value.updateTime(selectedTime);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time_filled,
                                            color: Color(0xFF4C4CE0),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          const Expanded(
                                            child: Text(
                                              'Set Time',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            formatTime(value.selectedTime),
                                            style: TextStyle(
                                              color: Colors.grey[500],
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7FA),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Consumer<TaskProvider>(
                              builder: (context, taskProvider, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('PRIORITY LEVEL'),
                                    const SizedBox(height: 16),
                                    _buildPriorityButton(
                                      'Low',
                                      const Color(0xFFF2F2F7),
                                      const Color(0xFF5A5A6D),
                                      taskProvider.selectedPriority[0],
                                      () => taskProvider.updatePriority(0),
                                    ),
                                    const SizedBox(height: 10),
                                    _buildPriorityButton(
                                      'Medium',
                                      const Color(0xFFEDECFB),
                                      const Color(0xFF4A4ADE),
                                      taskProvider.selectedPriority[1],
                                      () => taskProvider.updatePriority(1),
                                    ),
                                    const SizedBox(height: 10),
                                    _buildPriorityButton(
                                      'High',
                                      const Color(0xFFFBECEE),
                                      const Color(0xFFBA2244),
                                      taskProvider.selectedPriority[2],
                                      () => taskProvider.updatePriority(2),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildSectionTitle('CATEGORY'),
                          const SizedBox(height: 12),
                          Consumer<TaskProvider>(
                            builder: (context, value, child) => Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _buildCategoryChip(
                                  'Work',
                                  value.categoriesBoolList[0] ? true : false,
                                  value.categoriesBoolList[0]
                                      ? const Color(0xFF4A4ADE)
                                      : const Color(0xFF4A4A60),
                                  () {
                                    value.updateCategoryBoolList(0);
                                    value.updateCategory('Work');
                                  },
                                ),
                                _buildCategoryChip(
                                  'Personal',
                                  value.categoriesBoolList[1] ? true : false,
                                  value.categoriesBoolList[1]
                                      ? const Color(0xFF4A4ADE)
                                      : const Color(0xFF4A4A60),
                                  () {
                                    value.updateCategoryBoolList(1);
                                    value.updateCategory('Personal');
                                  },
                                ),
                                _buildCategoryChip(
                                  'Health',
                                  value.categoriesBoolList[2] ? true : false,
                                  value.categoriesBoolList[2]
                                      ? const Color(0xFF4A4ADE)
                                      : const Color(0xFF4A4A60),
                                  () {
                                    value.updateCategoryBoolList(2);
                                    value.updateCategory('Health');
                                  },
                                ),
                                _buildCategoryChip(
                                  'Finance',
                                  value.categoriesBoolList[3] ? true : false,
                                  value.categoriesBoolList[3]
                                      ? const Color(0xFF4A4ADE)
                                      : const Color(0xFF4A4A60),
                                  () {
                                    value.updateCategoryBoolList(3);
                                    value.updateCategory('Finance');
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) => Padding(
                      padding: EdgeInsets.all(16),
                      child: GestureDetector(
                        onTap: () async {
                          if (_taskTitleController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                showCloseIcon: true,
                                content: const Text(
                                  'Please enter a task title',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: const EdgeInsets.all(16),
                              ),
                            );
                            return;
                          }

                          final taskId = DateTime.now().millisecondsSinceEpoch
                              .remainder(100000);
                          final createdTask = widget.isUpdate
                              ? widget.task!.copyWith(
                                  title: _taskTitleController.text,
                                  date: formatDateToSave(
                                    taskProvider.selectedDate,
                                  ),
                                  time: formatTime(taskProvider.selectedTime),
                                  priority:
                                      taskProvider.selectedPriority.indexOf(
                                            true,
                                          ) ==
                                          0
                                      ? 'Low'
                                      : taskProvider.selectedPriority.indexOf(
                                              true,
                                            ) ==
                                            1
                                      ? 'Medium'
                                      : 'High',
                                  category: taskProvider.selectedCategory,
                                )
                              : TaskModel(
                                  id: taskId,
                                  title: _taskTitleController.text,
                                  date: formatDateToSave(
                                    taskProvider.selectedDate,
                                  ),
                                  time:
                                      formatTime(taskProvider.selectedTime) ==
                                          'none'
                                      ? ""
                                      : formatTime(taskProvider.selectedTime),
                                  priority:
                                      taskProvider.selectedPriority.indexOf(
                                            true,
                                          ) ==
                                          0
                                      ? 'Low'
                                      : taskProvider.selectedPriority.indexOf(
                                              true,
                                            ) ==
                                            1
                                      ? 'Medium'
                                      : 'High',
                                  category: taskProvider.selectedCategory ?? '',
                                  createAt: DateTime.now(),
                                );
                          await taskProvider.addTask(createdTask);
                          taskProvider.clearData();
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF635AFF),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(
                                  2,
                                ), // smaller plus
                                child: const Icon(
                                  Icons.add,
                                  color: Color(0xFF635AFF),
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Save Event',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Color(0xFF7A7A8A),
      ),
    );
  }

  Widget _buildPriorityButton(
    String text,
    Color bgColor,
    Color textColor,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFEEEEF2),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? textColor : const Color(0xFF8B8B9B),
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    String label,
    bool isSelected,
    Color textColor,
    Function()? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE6E5FF) : const Color(0xFFEBEBF5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
