// lib/screens/add_class_booking_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gym/models/class_booking.dart';
import 'package:gym/models/customer.dart';
import 'package:gym/providers/class_booking_provider.dart';
import 'package:gym/providers/class_provider.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/providers/trainer_package_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class AddClassBookingScreen extends StatefulWidget {
  final ClassBooking? booking;

  const AddClassBookingScreen({super.key, this.booking});

  @override
  State<AddClassBookingScreen> createState() => _AddClassBookingScreenState();
}

class _AddClassBookingScreenState extends State<AddClassBookingScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDate;

  String? _selectedClassId;
  String? _selectedTrainerId;

  Map<String, dynamic> _initialValues = {};

  static const int MAX_CAPACITY = 10;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    Provider.of<MembershipProvider>(context, listen: false).fetchMemberships();
    Provider.of<TrainerPackageProvider>(context, listen: false).fetchPackages();

    if (widget.booking != null) {
      try {
        final detailed = classProvider.classes
            .firstWhere((dc) => dc.gymClass.classId == widget.booking!.classId);

        final dt = detailed.gymClass.scheduleTime;

        _selectedDate = DateTime(dt.year, dt.month, dt.day);
        _selectedClassId = detailed.gymClass.classId;
        _selectedTrainerId = detailed.gymClass.trainerId;
        _focusedDay = _selectedDate!;
      } catch (_) {}

      _initialValues = {
        "customer_id": widget.booking!.customerId,
        "class_id": widget.booking!.classId,
        "booking_date": widget.booking!.bookingDate,
        "status": widget.booking!.status,
      };

      classProvider.filterClasses(
        date: _selectedDate,
        trainerId: _selectedTrainerId,
      );
    } else {
      _selectedDate = DateTime.now();
      classProvider.filterClasses(date: _selectedDate);

      _initialValues = {
        "booking_date": DateTime.now(),
        "status": "Confirmed",
      };
    }

    if (mounted) setState(() {});
  }

  InputDecoration _fieldDecoration(String label, GymIconName icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Padding(
        padding: const EdgeInsets.all(13),
        child: GymIcon(icon, size: 18, color: AppColors.slate),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }

  List<Customer> _activeMembers(BuildContext context) {
    final customers =
        Provider.of<CustomerProvider>(context, listen: false).customers;
    final memberships =
        Provider.of<MembershipProvider>(context, listen: false).memberships;

    final activeIds = memberships
        .where((m) => m.membership.status.toLowerCase() == "active")
        .map((m) => m.membership.customerId)
        .toSet();

    final list =
        customers.where((c) => activeIds.contains(c.customerId)).toList();

    if (widget.booking != null &&
        !list.any((c) => c.customerId == widget.booking!.customerId)) {
      list.add(
        customers.firstWhere((c) => c.customerId == widget.booking!.customerId),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = Provider.of<ClassProvider>(context);
    final trainerProvider = Provider.of<TrainerProvider>(context);
    final bookingProvider = Provider.of<ClassBookingProvider>(context);

    final customers = _activeMembers(context);
    final classDays = classProvider.allClassDates.toList();

    final Map<DateTime, int> capacityMap = {};
    for (var b in bookingProvider.allBookings) {
      final d = b.classScheduleTime;
      final day = DateTime(d.year, d.month, d.day);
      capacityMap[day] = (capacityMap[day] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.booking == null ? "New Class Booking" : "Edit Booking",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: FormBuilder(
          key: _formKey,
          initialValue: _initialValues,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GymFormSection(
                title: "Select Member",
                children: [
                  FormBuilderDropdown<String>(
                    name: "customer_id",
                    decoration: _fieldDecoration(
                      "Active Members",
                      GymIconName.members,
                    ),
                    validator: (v) => v == null ? "Required" : null,
                    items: customers
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.customerId,
                            child: Text("${c.firstName} ${c.lastName}"),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Choose Date",
                children: [
                  TableCalendar(
                    focusedDay: _focusedDay,
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2030),
                    calendarFormat: CalendarFormat.month,
                    availableCalendarFormats: const {
                      CalendarFormat.month: "Month",
                    },
                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      titleTextStyle: AppTheme.displayStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.obsidian,
                      ),
                      leftChevronIcon: const Icon(
                        Icons.chevron_left,
                        color: AppColors.obsidian,
                      ),
                      rightChevronIcon: const Icon(
                        Icons.chevron_right,
                        color: AppColors.obsidian,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.obsidian,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: AppTheme.bodyStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      todayDecoration: const BoxDecoration(
                        color: AppColors.accentSoft,
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: AppTheme.bodyStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                      outsideTextStyle: AppTheme.bodyStyle(
                        fontSize: 13,
                        color: AppColors.slateLight,
                      ),
                    ),
                    selectedDayPredicate: (day) =>
                        isSameDay(day, _selectedDate),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDate = DateTime(
                          selected.year,
                          selected.month,
                          selected.day,
                        );
                        _focusedDay = focused;
                        _selectedClassId = null;
                      });

                      Provider.of<ClassProvider>(context, listen: false)
                          .filterClasses(date: _selectedDate);

                      _formKey.currentState?.fields["class_id"]?.didChange(null);
                    },
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, _) {
                        final d = DateTime(day.year, day.month, day.day);
                        final hasClass = classDays.contains(d);
                        final count = capacityMap[d] ?? 0;

                        Color bg = Colors.transparent;
                        Color txt = AppColors.obsidian;

                        if (hasClass) {
                          if (count >= MAX_CAPACITY) {
                            bg = AppColors.dangerSoft;
                            txt = AppColors.danger;
                          } else if (count >= 6) {
                            bg = AppColors.warningSoft;
                            txt = AppColors.warning;
                          } else {
                            bg = AppColors.positiveSoft;
                            txt = AppColors.positive;
                          }
                        }

                        return Container(
                          margin: const EdgeInsets.all(4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            "${day.day}",
                            style: AppTheme.bodyStyle(
                              fontSize: 13.5,
                              color: txt,
                              fontWeight: hasClass
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              tabular: true,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  _legendRow(),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Available Classes",
                children: [
                  FormBuilderDropdown<String?>(
                    name: "trainer_filter",
                    decoration: _fieldDecoration(
                      "Filter by Trainer (optional)",
                      GymIconName.filter,
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text("All")),
                      ...trainerProvider.trainers.map(
                        (t) => DropdownMenuItem(
                          value: t.trainerId,
                          child: Text("${t.firstName} ${t.lastName}"),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      _selectedTrainerId = val;
                      _selectedClassId = null;

                      Provider.of<ClassProvider>(context, listen: false)
                          .filterClasses(date: _selectedDate, trainerId: val);

                      _formKey.currentState?.fields["class_id"]?.didChange(null);
                    },
                  ),
                  const SizedBox(height: 14),
                  _availableClassesList(classProvider),
                  FormBuilderField<String>(
                    name: "class_id",
                    validator: (v) =>
                        v == null ? "Please select a class" : null,
                    builder: (state) {
                      return state.hasError
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                state.errorText ?? '',
                                style: AppTheme.bodyStyle(
                                  fontSize: 12,
                                  color: AppColors.danger,
                                ),
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Booking Details",
                children: [
                  FormBuilderDateTimePicker(
                    name: "booking_date",
                    decoration: _fieldDecoration(
                      "Booking Created On",
                      GymIconName.calendar,
                    ),
                    inputType: InputType.date,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDropdown<String>(
                    name: "status",
                    decoration: _fieldDecoration("Status", GymIconName.layers),
                    items: const [
                      DropdownMenuItem(
                        value: "Confirmed",
                        child: Text("Confirmed"),
                      ),
                      DropdownMenuItem(
                        value: "Cancelled",
                        child: Text("Cancelled"),
                      ),
                      DropdownMenuItem(
                        value: "Attended",
                        child: Text("Attended"),
                      ),
                      DropdownMenuItem(
                        value: "No Show",
                        child: Text("No Show"),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _save(context),
              child: Text(
                widget.booking == null ? "Confirm Booking" : "Save Changes",
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendDot(AppColors.positive, "Available"),
        const SizedBox(width: 16),
        _legendDot(AppColors.warning, "Few Spots"),
        const SizedBox(width: 16),
        _legendDot(AppColors.danger, "Full"),
      ],
    );
  }

  Widget _legendDot(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: AppTheme.bodyStyle(fontSize: 12, color: AppColors.slate),
        ),
      ],
    );
  }

  Widget _availableClassesList(ClassProvider classProvider) {
    if (classProvider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    if (classProvider.classes.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Center(
          child: Text(
            "No classes available on this date",
            style: AppTheme.bodyStyle(fontSize: 13.5, color: AppColors.slate),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < classProvider.classes.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Builder(
            builder: (_) {
              final dc = classProvider.classes[i];
              final g = dc.gymClass;
              final selected = _selectedClassId == g.classId;

              return GymCard(
                radius: AppRadius.md,
                color: selected ? AppColors.accentSoft : AppColors.canvas,
                borderColor:
                    selected ? AppColors.accent : AppColors.borderSubtle,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () {
                  setState(() => _selectedClassId = g.classId);
                  _formKey.currentState?.fields["class_id"]
                      ?.didChange(g.classId);
                },
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Column(
                        children: [
                          Text(
                            DateFormat("h:mm").format(g.scheduleTime),
                            style: AppTheme.displayStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.obsidian,
                              tabular: true,
                            ),
                          ),
                          Text(
                            DateFormat("a").format(g.scheduleTime),
                            style: AppTheme.bodyStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 1,
                      height: 36,
                      color: selected
                          ? AppColors.accent.withValues(alpha: 0.25)
                          : AppColors.border,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.className,
                            style: AppTheme.bodyStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.obsidian,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Trainer: ${dc.trainerFullName}",
                            style: AppTheme.bodyStyle(
                              fontSize: 12.5,
                              color: AppColors.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle,
                        size: 20,
                        color: AppColors.accent,
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Future<void> _save(BuildContext context) async {
    _formKey.currentState?.fields["class_id"]?.validate();

    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      _showSnack("Please correct the highlighted fields.", true);
      return;
    }

    final data = _formKey.currentState!.value;

    final customerId = data["customer_id"];
    final classId = data["class_id"];
    final bookingDate = data["booking_date"];
    final status = data["status"];

    if (customerId == null || classId == null) {
      _showSnack("Incomplete booking information.", true);
      return;
    }

    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final bookingProvider =
        Provider.of<ClassBookingProvider>(context, listen: false);

    final match =
        classProvider.classes.where((c) => c.gymClass.classId == classId);

    if (match.isEmpty) {
      _showSnack("Class no longer exists.", true);
      return;
    }

    final selectedClass = match.first.gymClass;

    if (selectedClass.scheduleTime.isBefore(DateTime.now())) {
      _showSnack("Cannot book past classes.", true);
      return;
    }

    final count = bookingProvider
        .getBookingsForDay(selectedClass.scheduleTime)
        .length;

    if (count >= MAX_CAPACITY) {
      _showSnack("This class is fully booked.", true);
      return;
    }

    final conflict = bookingProvider.validateBooking(
      customerId,
      selectedClass,
      excludeBookingId: widget.booking?.bookingId,
    );

    if (conflict != null) {
      _showSnack(conflict, true);
      return;
    }

    final newBooking = ClassBooking(
      bookingId: widget.booking?.bookingId,
      customerId: customerId,
      classId: classId,
      bookingDate: bookingDate,
      status: status,
    );

    try {
      final pkgProvider =
          Provider.of<TrainerPackageProvider>(context, listen: false);

      if (widget.booking == null) {
        await bookingProvider.addClassBooking(newBooking, pkgProvider);
      } else {
        await bookingProvider.updateClassBooking(newBooking);
      }

      if (!mounted) return;

      _showSnack("Booking saved!", false);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _showSnack("Error: $e", true);
    }
  }

  void _showSnack(String msg, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
