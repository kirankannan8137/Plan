import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plan_app/controller/event_provider.dart';
import 'package:plan_app/core/constants/functions.dart';
import 'package:plan_app/model/event_model.dart';
import 'package:provider/provider.dart';

class AddEventScreen extends StatefulWidget {
  final EventModel? event;
  final bool isUpdate;

  const AddEventScreen({super.key, this.event, this.isUpdate = false});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  late TextEditingController eventTitleController;
  late TextEditingController eventLocationController;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool alert30Min = true;
  bool emailReminder = false;

  @override
  void initState() {
    super.initState();
    eventTitleController = TextEditingController(
      text: widget.isUpdate
          ? (widget.event != null ? widget.event!.title : '')
          : '',
    );
    eventLocationController = TextEditingController(
      text: widget.isUpdate
          ? (widget.event != null ? widget.event!.location : '')
          : '',
    );

    // Note: Date and time are managed by the provider,
    // but ideally we should initialize provider state here if it's an update.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isUpdate && widget.event != null) {
        context.read<EventProvider>().updateDateTime(
          widget.event!.date == 'Today'
              ? DateTime.now()
              : convertStringToDate(widget.event!.date),
        );
        if (widget.event!.time != "none" || widget.event!.time != '') {
          context.read<EventProvider>().updateTime(
            convertStringToTime(widget.event!.time),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        context.read<EventProvider>().clearData();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9FC),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF635AFF)),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(
            widget.isUpdate ? 'Update Event' : 'New Event',
            style: const TextStyle(
              color: Color(0xFF635AFF),
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 8.0,
            ),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isUpdate ? 'Update Event' : 'New Event',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2E2C34),
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Craft your next meaningful moment.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF8A8895),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('EVENT DETAILS'),
                  const SizedBox(height: 12),

                  _buildContainer(
                    child: TextFormField(
                      controller: eventTitleController,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'e.g., Team Sync or Dentist Appoin',
                        hintStyle: TextStyle(
                          color: Color(0xFFB0B0B8),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter event title';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Consumer<EventProvider>(
                    builder: (context, value, child) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDateTimeField(
                          Icons.calendar_today_outlined,
                          'DATE',
                          formatDate(value.selectedDate),

                          () async {
                            DateTime? selectedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );
                            value.updateDateTime(
                              selectedDate ?? DateTime.now(),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildDateTimeField(
                          Icons.access_time_filled,
                          'TIME',
                          formatTime(value.selectedTime),
                          () async {
                            TimeOfDay? selectedTime = await showTimePicker(
                              context: context,
                              initialTime: widget.isUpdate
                                  ? convertStringToTime(widget.event!.time)
                                  : TimeOfDay.now(),
                            );
                            if (selectedTime != null) {
                              value.updateTime(selectedTime);
                            }
                          },
                        ),
                        if (value.selectedTime != null)
                          Text(
                            isTimeBefore(value.selectedTime!)
                                ? 'This time has passed'
                                : '',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.start,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('LOCATION'),
                  const SizedBox(height: 12),

                  _buildContainer(
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Color(0xFFB0B0B8),
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: eventLocationController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'e.g., Meeting Room B or 123 Main',
                              hintStyle: TextStyle(
                                color: Color(0xFFB0B0B8),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter event location';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // _buildSectionTitle('ALERTS & NOTIFICATIONS'),
                  // const SizedBox(height: 12),

                  // Container(
                  //   decoration: BoxDecoration(
                  //     color: const Color(0xFFF5F5FA),
                  //     borderRadius: BorderRadius.circular(12),
                  //   ),
                  //   child: Column(
                  //     children: [
                  //       _buildAlertRow(
                  //         icon: Icons.notifications,
                  //         title: '30 Minutes Before',
                  //         subtitle: 'Default System Alert',
                  //         isEnabled: alert30Min,
                  //         onChanged: (val) {
                  //           setState(() {
                  //             alert30Min = val;
                  //           });
                  //         },
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  // Consumer<EventProvider>(
                  //   builder: (context, value, child) => GestureDetector(
                  //     behavior: HitTestBehavior.opaque,
                  //     onTap: () {
                  //       if (!value.showImageOptions) {
                  //         value.toggleShowImageOptions();
                  //       }
                  //     },
                  //     child: Container(
                  //       height: 180,
                  //       width: double.infinity,
                  //       decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(16),
                  //         color: Colors.grey.shade200,
                  //         border: Border.all(color: Colors.grey.shade300),
                  //       ),
                  //       child: value.showImageOptions
                  //           ? Stack(
                  //               children: [
                  //                 // Cards Row first
                  //                 Row(
                  //                   children: [
                  //                     Expanded(
                  //                       child: Container(
                  //                         margin: const EdgeInsets.all(16),
                  //                         decoration: BoxDecoration(
                  //                           color: Colors.white,
                  //                           borderRadius: BorderRadius.circular(
                  //                             12,
                  //                           ),
                  //                           boxShadow: [
                  //                             BoxShadow(
                  //                               color: Colors.black.withOpacity(
                  //                                 0.05,
                  //                               ),
                  //                               blurRadius: 8,
                  //                               offset: const Offset(0, 4),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                         child: InkWell(
                  //                           onTap: () {
                  //                             pickImage(
                  //                               context: context,
                  //                               imageSource: ImageSource.camera,
                  //                             );
                  //                           },
                  //                           borderRadius: BorderRadius.circular(
                  //                             12,
                  //                           ),
                  //                           child: Column(
                  //                             mainAxisAlignment:
                  //                                 MainAxisAlignment.center,
                  //                             children: [
                  //                               Container(
                  //                                 padding: const EdgeInsets.all(
                  //                                   10,
                  //                                 ),
                  //                                 decoration: BoxDecoration(
                  //                                   color: const Color(
                  //                                     0xFF635AFF,
                  //                                   ).withOpacity(0.1),
                  //                                   shape: BoxShape.circle,
                  //                                 ),
                  //                                 child: const Icon(
                  //                                   Icons.camera_alt_rounded,
                  //                                   color: Color(0xFF635AFF),
                  //                                   size: 22,
                  //                                 ),
                  //                               ),
                  //                               const SizedBox(height: 8),
                  //                               const Text(
                  //                                 "Camera",
                  //                                 style: TextStyle(
                  //                                   fontSize: 14,
                  //                                   fontWeight: FontWeight.w600,
                  //                                   color: Color(0xFF2E2C34),
                  //                                 ),
                  //                               ),
                  //                             ],
                  //                           ),
                  //                         ),
                  //                       ),
                  //                     ),
                  //                     Expanded(
                  //                       child: Container(
                  //                         margin: const EdgeInsets.all(16),
                  //                         decoration: BoxDecoration(
                  //                           color: Colors.white,
                  //                           borderRadius: BorderRadius.circular(
                  //                             12,
                  //                           ),
                  //                           boxShadow: [
                  //                             BoxShadow(
                  //                               color: Colors.black.withOpacity(
                  //                                 0.05,
                  //                               ),
                  //                               blurRadius: 8,
                  //                               offset: const Offset(0, 4),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                         child: InkWell(
                  //                           onTap: () {
                  //                             pickImage(
                  //                               context: context,
                  //                               imageSource: ImageSource.gallery,
                  //                             );
                  //                           },
                  //                           borderRadius: BorderRadius.circular(
                  //                             12,
                  //                           ),
                  //                           child: Column(
                  //                             mainAxisAlignment:
                  //                                 MainAxisAlignment.center,
                  //                             children: [
                  //                               Container(
                  //                                 padding: const EdgeInsets.all(
                  //                                   10,
                  //                                 ),
                  //                                 decoration: BoxDecoration(
                  //                                   color: const Color(
                  //                                     0xFF635AFF,
                  //                                   ).withOpacity(0.1),
                  //                                   shape: BoxShape.circle,
                  //                                 ),
                  //                                 child: const Icon(
                  //                                   Icons.photo_library_rounded,
                  //                                   color: Color(0xFF635AFF),
                  //                                   size: 22,
                  //                                 ),
                  //                               ),
                  //                               const SizedBox(height: 8),
                  //                               const Text(
                  //                                 "Gallery",
                  //                                 style: TextStyle(
                  //                                   fontSize: 14,
                  //                                   fontWeight: FontWeight.w600,
                  //                                   color: Color(0xFF2E2C34),
                  //                                 ),
                  //                               ),
                  //                             ],
                  //                           ),
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 // Close button LAST to be on top
                  //                 Align(
                  //                   alignment: AlignmentDirectional.topEnd,
                  //                   child: GestureDetector(
                  //                     onTap: () => value.toggleShowImageOptions(),
                  //                     child: const Padding(
                  //                       padding: EdgeInsets.all(12.0),
                  //                       child: Icon(
                  //                         Icons.close_rounded,
                  //                         size: 20,
                  //                         color: Colors.grey,
                  //                       ),
                  //                     ),
                  //                   ),
                  //                 ),
                  //               ],
                  //             )
                  //           : Column(
                  //               mainAxisAlignment: MainAxisAlignment.center,
                  //               children: const [
                  //                 Icon(
                  //                   Icons.add_a_photo,
                  //                   color: Colors.grey,
                  //                   size: 30,
                  //                 ),
                  //                 SizedBox(height: 8),
                  //                 Text(
                  //                   "Add Cover Image",
                  //                   style: TextStyle(color: Colors.grey),
                  //                 ),
                  //               ],
                  //             ),
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Consumer<EventProvider>(
            builder: (context, value, child) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: InkWell(
                onTap: () {
                  if (formKey.currentState!.validate()) {
                    if (value.selectedTime != null) {
                      if (isTimeBefore(value.selectedTime!)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 1),
                            content: Text('This time has passed'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                    }

                    if (widget.isUpdate && widget.event != null) {
                      context.read<EventProvider>().addEvent(
                        widget.event!.copyWith(
                          title: eventTitleController.text,
                          date: formatDateToSave(value.selectedDate),
                          time: formatTime(value.selectedTime),
                          location: eventLocationController.text,
                        ),
                      );
                    } else {
                      final eventId = DateTime.now().millisecondsSinceEpoch
                          .remainder(100000);
                      context.read<EventProvider>().addEvent(
                        EventModel(
                          id: eventId,
                          title: eventTitleController.text,
                          date: formatDateToSave(value.selectedDate),
                          time: formatTime(value.selectedTime) == 'none'
                              ? ""
                              : formatTime(value.selectedTime),
                          location: eventLocationController.text,
                          createAt: DateTime.now(),
                        ),
                      );
                    }
                    value.clearData();
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
                borderRadius: BorderRadius.circular(28),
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
                        padding: const EdgeInsets.all(2), // smaller plus
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFF635AFF),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.isUpdate ? 'Update Event' : 'Save Event',
                        style: const TextStyle(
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
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF8A8895),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildContainer({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _buildDateTimeField(
    IconData icon,
    String label,
    String value,

    Function() onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFF635AFF)),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8A8895),
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E2C34),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isEnabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4C4776), size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E2C34),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8A8895),
                  ),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: isEnabled,
            onChanged: onChanged,
            activeColor: const Color(0xFF635AFF),
            trackColor: const Color(0xFFE5E5EA),
          ),
        ],
      ),
    );
  }
}
