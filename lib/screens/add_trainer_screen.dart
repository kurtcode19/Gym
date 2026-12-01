// lib/screens/add_trainer_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gym/models/trainer.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AddTrainerScreen extends StatefulWidget {
  final Trainer? trainer;

  const AddTrainerScreen({super.key, this.trainer});

  @override
  State<AddTrainerScreen> createState() => _AddTrainerScreenState();
}

class _AddTrainerScreenState extends State<AddTrainerScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  InputDecoration _fieldDecoration(
    String label, {
    GymIconName? icon,
    IconData? fallbackIcon,
  }) {
    Widget? prefix;
    if (icon != null) {
      prefix = Padding(
        padding: const EdgeInsets.all(13),
        child: GymIcon(icon, size: 18, color: AppColors.slate),
      );
    } else if (fallbackIcon != null) {
      prefix = Icon(fallbackIcon, size: 19, color: AppColors.slate);
    }

    return InputDecoration(
      labelText: label,
      prefixIcon: prefix,
      prefixIconConstraints: prefix != null
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.trainer != null;

    final initialValues = {
      "first_name": widget.trainer?.firstName,
      "last_name": widget.trainer?.lastName,
      "email": widget.trainer?.email,
      "phone_number": widget.trainer?.phoneNumber,
      "hire_date": widget.trainer?.hireDate ?? DateTime.now(),
      "rate_per_session": widget.trainer != null
          ? widget.trainer!.ratePerSession.toString()
          : "0.00",
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Trainer" : "Add Trainer"),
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
                title: "Personal Information",
                children: [
                  FormBuilderTextField(
                    name: "first_name",
                    decoration: _fieldDecoration(
                      "First Name",
                      icon: GymIconName.members,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? "Required" : null,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: "last_name",
                    decoration: _fieldDecoration(
                      "Last Name",
                      icon: GymIconName.users,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? "Required" : null,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDateTimePicker(
                    name: "hire_date",
                    inputType: InputType.date,
                    decoration: _fieldDecoration(
                      "Date Hired",
                      icon: GymIconName.calendar,
                    ),
                    format: DateFormat("yyyy-MM-dd"),
                    validator: (v) => v == null ? "Required" : null,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: "rate_per_session",
                    decoration: _fieldDecoration(
                      "Rate Per Class (₱)",
                      icon: GymIconName.wallet,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Required";
                      if (double.tryParse(value) == null) {
                        return "Invalid number";
                      }
                      if (double.parse(value) < 0) return "Cannot be negative";
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Contact Details",
                children: [
                  FormBuilderTextField(
                    name: "email",
                    decoration: _fieldDecoration(
                      "Email Address",
                      icon: GymIconName.mail,
                    ),
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                              .hasMatch(value.trim())) {
                        return "Invalid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: "phone_number",
                    decoration: _fieldDecoration(
                      "Phone Number",
                      fallbackIcon: Icons.phone_outlined,
                    ),
                    keyboardType: TextInputType.phone,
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
              onPressed: _handleSave,
              child: Text(isEditing ? "Save Changes" : "Add Trainer"),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    try {
      if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
        _showSnack("Please fix the errors in the form.", true);
        return;
      }

      final data = _formKey.currentState!.value;

      final rateText = data["rate_per_session"].toString();
      final parsedRate = double.tryParse(rateText);
      if (parsedRate == null) {
        _showSnack("Invalid rate per class.", true);
        return;
      }

      if (parsedRate < 0) {
        _showSnack("Rate cannot be negative.", true);
        return;
      }

      final hireDate = data["hire_date"];
      if (hireDate is! DateTime) {
        _showSnack("Invalid hire date.", true);
        return;
      }

      final trainer = Trainer(
        trainerId: widget.trainer?.trainerId,
        firstName: data["first_name"],
        lastName: data["last_name"],
        email: data["email"],
        phoneNumber: data["phone_number"],
        hireDate: hireDate,
        ratePerSession: parsedRate,
      );

      final provider = Provider.of<TrainerProvider>(context, listen: false);

      if (widget.trainer != null) {
        await provider.updateTrainer(trainer);
        if (!mounted) return;
        _showSnack("Trainer updated successfully!");
      } else {
        await provider.addTrainer(trainer);
        if (!mounted) return;
        _showSnack("Trainer added successfully!");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _showSnack("Unexpected error: $e", true);
    }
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
