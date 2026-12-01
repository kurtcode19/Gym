// lib/screens/add_class_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gym/models/class.dart';
import 'package:gym/providers/class_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddClassScreen extends StatefulWidget {
  final GymClass? gymClass;

  const AddClassScreen({super.key, this.gymClass});

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  bool _isRecurring = false;
  final List<int> _selectedWeekdays = [];
  DateTime? _recurrenceEndDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.gymClass == null) {
      _recurrenceEndDate = DateTime.now().add(const Duration(days: 30));
    }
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

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.gymClass != null;
    final trainerProvider = Provider.of<TrainerProvider>(context);

    final initialValues = isEditing
        ? {
            "class_name": widget.gymClass!.className,
            "trainer_id": widget.gymClass!.trainerId,
            "schedule_time": widget.gymClass!.scheduleTime,
            "duration_minutes": widget.gymClass!.durationMinutes.toString(),
          }
        : {
            "schedule_time": DateTime.now()
                .add(const Duration(hours: 1))
                .copyWith(minute: 0, second: 0, millisecond: 0),
            "duration_minutes": "60",
            if (_recurrenceEndDate != null)
              "recurrence_end": _recurrenceEndDate,
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Class Session" : "Schedule Class"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: FormBuilder(
          key: _formKey,
          initialValue: initialValues,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GymFormSection(
                title: "Class Details",
                children: [
                  FormBuilderTextField(
                    name: "class_name",
                    decoration:
                        _fieldDecoration("Class Name", GymIconName.barbell),
                    validator: (v) => v == null || v.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDropdown<String>(
                    name: "trainer_id",
                    decoration: _fieldDecoration("Trainer", GymIconName.users),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text("Unassigned"),
                      ),
                      ...trainerProvider.trainers.map(
                        (t) => DropdownMenuItem(
                          value: t.trainerId,
                          child: Text("${t.firstName} ${t.lastName}"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Timing",
                children: [
                  FormBuilderDateTimePicker(
                    name: "schedule_time",
                    inputType: InputType.both,
                    decoration:
                        _fieldDecoration("Date & Time", GymIconName.calendar),
                    format: DateFormat("EEE, MMM d, yyyy - h:mm a"),
                    validator: (v) {
                      if (v == null) return "Required";
                      if (!isEditing && v.isBefore(DateTime.now())) {
                        return "Must be in the future";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: "duration_minutes",
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration(
                      "Duration (min)",
                      GymIconName.stopwatch,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Required";
                      final val = int.tryParse(v);
                      if (val == null) return "Invalid number";
                      if (val < 30) return "Min 30 minutes";
                      if (val > 300) return "Max 300 minutes";
                      return null;
                    },
                  ),
                ],
              ),
              if (!isEditing) ...[
                const SizedBox(height: 20),
                GymFormSection(
                  title: "Recurrence",
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Recurring Schedule",
                                style: AppTheme.bodyStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.obsidian,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Generate sessions across selected weekdays",
                                style: AppTheme.bodyStyle(
                                  fontSize: 12,
                                  color: AppColors.slate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isRecurring,
                          activeColor: AppColors.accent,
                          onChanged: (v) => setState(() => _isRecurring = v),
                        ),
                      ],
                    ),
                    if (_isRecurring) ...[
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 14),
                      Text(
                        "Repeat on days",
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _dayChip("M", DateTime.monday),
                          _dayChip("T", DateTime.tuesday),
                          _dayChip("W", DateTime.wednesday),
                          _dayChip("Th", DateTime.thursday),
                          _dayChip("F", DateTime.friday),
                          _dayChip("Sa", DateTime.saturday),
                          _dayChip("Su", DateTime.sunday),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FormBuilderDateTimePicker(
                        name: "recurrence_end",
                        inputType: InputType.date,
                        decoration: _fieldDecoration(
                          "Repeat Until",
                          GymIconName.calendarCheck,
                        ),
                        validator: (v) {
                          if (_isRecurring && v == null) return "Required";
                          return null;
                        },
                        onChanged: (v) => _recurrenceEndDate = v,
                      ),
                    ],
                  ],
                ),
              ],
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
              onPressed: _isSaving ? null : () => _handleSave(isEditing),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isEditing
                          ? "Update Session"
                          : (_isRecurring
                              ? "Generate Classes"
                              : "Schedule Class"),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayChip(String label, int weekday) {
    final selected = _selectedWeekdays.contains(weekday);

    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.obsidian,
      backgroundColor: AppColors.canvas,
      side: BorderSide(
        color: selected ? AppColors.obsidian : AppColors.border,
      ),
      labelStyle: AppTheme.bodyStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.obsidian,
      ),
      onSelected: (v) {
        setState(() {
          if (v) {
            _selectedWeekdays.add(weekday);
          } else {
            _selectedWeekdays.remove(weekday);
          }
        });
      },
    );
  }

  Future<void> _handleSave(bool isEditing) async {
    if (!_formKey.currentState!.saveAndValidate()) return;

    final data = _formKey.currentState!.value;
    final provider = Provider.of<ClassProvider>(context, listen: false);

    setState(() => _isSaving = true);

    try {
      if (isEditing) {
        final updated = GymClass(
          classId: widget.gymClass!.classId,
          className: data["class_name"],
          trainerId: data["trainer_id"],
          scheduleTime: data["schedule_time"],
          durationMinutes: int.parse(data["duration_minutes"]),
        );

        final conflict = provider.validateFullConflict(
          updated,
          excludeId: updated.classId,
        );

        if (conflict != null) {
          _showErrorDialog(conflict);
          setState(() => _isSaving = false);
          return;
        }

        await provider.updateGymClass(updated);
        if (!mounted) return;
        _showSnack("Class updated!");
        Navigator.pop(context);
      } else {
        final List<GymClass> sessions = [];

        final base = GymClass(
          classId: const Uuid().v4(),
          className: data["class_name"],
          trainerId: data["trainer_id"],
          scheduleTime: data["schedule_time"],
          durationMinutes: int.parse(data["duration_minutes"]),
        );

        if (!_isRecurring) {
          sessions.add(base);
        } else {
          final DateTime start = data["schedule_time"];
          DateTime end = data["recurrence_end"];

          if (end.isBefore(start)) end = start;

          DateTime pointer = start;

          while (!pointer.isAfter(end)) {
            if (_selectedWeekdays.contains(pointer.weekday)) {
              sessions.add(
                GymClass(
                  classId: const Uuid().v4(),
                  className: base.className,
                  trainerId: base.trainerId,
                  scheduleTime: pointer,
                  durationMinutes: base.durationMinutes,
                ),
              );
            }
            pointer = pointer.add(const Duration(days: 1));
          }
        }

        final conflicts = provider.validateBatchSchedule(sessions);
        if (conflicts.isNotEmpty) {
          _showErrorDialog(conflicts.first);
          setState(() => _isSaving = false);
          return;
        }

        await provider.addBatchGymClasses(sessions);
        if (!mounted) return;
        _showSnack("Classes created!");
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showSnack("Error: $e", true);
    }

    if (mounted) setState(() => _isSaving = false);
  }

  void _showErrorDialog(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const GymIcon(GymIconName.info, size: 20, color: AppColors.warning),
            const SizedBox(width: 10),
            const Text("Schedule Conflict"),
          ],
        ),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, [bool error = false]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
