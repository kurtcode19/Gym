// lib/screens/add_trainer_package_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gym/models/trainer_package.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/trainer_package_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:provider/provider.dart';

class AddTrainerPackageScreen extends StatefulWidget {
  final TrainerPackage? package;

  const AddTrainerPackageScreen({super.key, this.package});

  @override
  State<AddTrainerPackageScreen> createState() =>
      _AddTrainerPackageScreenState();
}

class _AddTrainerPackageScreenState extends State<AddTrainerPackageScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  int _planType = 0; // 0 = session-based, 1 = unlimited

  @override
  void initState() {
    super.initState();
    if (widget.package != null) {
      _planType = widget.package!.totalSessions == -1 ? 1 : 0;
    }
  }

  InputDecoration _fieldDecoration(
    String label,
    GymIconName icon, {
    String? hint,
    String? prefix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      prefixIcon: Padding(
        padding: const EdgeInsets.all(13),
        child: GymIcon(icon, size: 18, color: AppColors.slate),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.package != null;
    final customerProvider = Provider.of<CustomerProvider>(context);
    final trainerProvider = Provider.of<TrainerProvider>(context);

    final customerList = customerProvider.customers;
    final trainerList = trainerProvider.trainers;

    if (customerList.isEmpty || trainerList.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Sell PT Package"),
        ),
        body: const GymEmptyState(
          gymIcon: GymIconName.ticket,
          title: "Missing Required Data",
          message: "Required data missing. Please sync your database.",
        ),
      );
    }

    final initialValues = widget.package == null
        ? {
            'start_date': DateTime.now(),
            'end_date': DateTime.now().add(const Duration(days: 30)),
            'sessions': '10',
            'price': '0.00',
          }
        : {
            'customer_id': widget.package!.customerId,
            'trainer_id': widget.package!.trainerId,
            'start_date': widget.package!.startDate,
            'end_date': widget.package!.endDate,
            'sessions': widget.package!.totalSessions == -1
                ? "Unlimited"
                : widget.package!.totalSessions.toString(),
            'package_name': widget.package!.packageName,
            'price': widget.package!.price.toStringAsFixed(2),
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit PT Package" : "Sell PT Package"),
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
                title: "Participants",
                children: [
                  FormBuilderDropdown<String>(
                    name: 'customer_id',
                    decoration: _fieldDecoration(
                      "Select Member",
                      GymIconName.members,
                    ),
                    validator: (v) => v == null ? "Required" : null,
                    items: customerList
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.customerId,
                            child: Text("${c.firstName} ${c.lastName}"),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDropdown<String>(
                    name: 'trainer_id',
                    decoration: _fieldDecoration(
                      "Select Trainer",
                      GymIconName.barbell,
                    ),
                    validator: (v) => v == null ? "Required" : null,
                    items: trainerList
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.trainerId,
                            child: Text("${t.firstName} ${t.lastName}"),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Plan Configuration",
                children: [
                  _planTypeSelector(),
                  if (_planType == 0) ...[
                    const SizedBox(height: 14),
                    FormBuilderTextField(
                      name: 'sessions',
                      decoration: _fieldDecoration(
                        "Number of Sessions",
                        GymIconName.layers,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                  ],
                  const SizedBox(height: 14),
                  FormBuilderDateTimePicker(
                    name: 'start_date',
                    inputType: InputType.date,
                    decoration: _fieldDecoration(
                      "Start Date",
                      GymIconName.calendar,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDateTimePicker(
                    name: 'end_date',
                    inputType: InputType.date,
                    decoration: _fieldDecoration(
                      "End Date",
                      GymIconName.calendarCheck,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'package_name',
                    decoration: _fieldDecoration(
                      "Package Name",
                      GymIconName.ticket,
                      hint: "e.g. 12-Session Promo",
                    ),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'price',
                    decoration: _fieldDecoration(
                      "Total Price",
                      GymIconName.wallet,
                      prefix: "₱ ",
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Required" : null,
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
              onPressed: _submitButton(isEditing),
              child: Text(isEditing ? "Update Package" : "Activate Package"),
            ),
          ),
        ),
      ),
    );
  }

  Widget _planTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _planSegment(0, "Session-Based"),
          const SizedBox(width: 4),
          _planSegment(1, "Unlimited"),
        ],
      ),
    );
  }

  Widget _planSegment(int index, String label) {
    final selected = _planType == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _planType = index;
            _formKey.currentState?.fields['sessions']
                ?.didChange(index == 1 ? "Unlimited" : "10");
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.obsidian : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            label,
            style: AppTheme.bodyStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.slate,
            ),
          ),
        ),
      ),
    );
  }

  VoidCallback _submitButton(bool isEditing) {
    return () async {
      try {
        if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
          _toast("Please complete all required fields.", isError: true);
          return;
        }

        final data = _formKey.currentState!.value;

        if (data['customer_id'] == null || data['trainer_id'] == null) {
          _toast("Customer and trainer must be selected.", isError: true);
          return;
        }

        final double? price = double.tryParse(data['price'].toString());
        if (price == null || price < 0) {
          _toast("Invalid price.", isError: true);
          return;
        }

        int sessions = -1;
        if (_planType == 0) {
          sessions = int.tryParse(data['sessions'].toString()) ?? -1;
          if (sessions <= 0) {
            _toast(
              "Number of sessions must be a positive number.",
              isError: true,
            );
            return;
          }
        }

        final start = data['start_date'];
        final end = data['end_date'];

        if (start is! DateTime || end is! DateTime) {
          _toast("Invalid date format.", isError: true);
          return;
        }

        if (end.isBefore(start)) {
          _toast("End date cannot be before start date.", isError: true);
          return;
        }

        final provider =
            Provider.of<TrainerPackageProvider>(context, listen: false);

        final pkg = TrainerPackage(
          packageId: isEditing ? widget.package!.packageId : null,
          customerId: data['customer_id'],
          trainerId: data['trainer_id'],
          packageName: data['package_name'],
          price: price,
          totalSessions: sessions,
          sessionsUsed: isEditing ? widget.package!.sessionsUsed : 0,
          startDate: start,
          endDate: end,
          status: "Active",
        );

        if (isEditing) {
          await provider.updatePackage(pkg);
          if (!mounted) return;
          _toast("Package updated!");
        } else {
          await provider.addPackage(pkg);
          if (!mounted) return;
          _toast("Package activated!");
        }

        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) _toast("Unexpected error: $e", isError: true);
      }
    };
  }

  void _toast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
