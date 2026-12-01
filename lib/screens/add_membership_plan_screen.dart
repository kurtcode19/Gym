// lib/screens/add_membership_plan_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/membership_plan.dart';
import 'package:gym/providers/membership_plan_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddMembershipPlanScreen extends StatefulWidget {
  final MembershipPlan? plan;

  const AddMembershipPlanScreen({super.key, this.plan});

  @override
  State<AddMembershipPlanScreen> createState() =>
      _AddMembershipPlanScreenState();
}

class _AddMembershipPlanScreenState extends State<AddMembershipPlanScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _submit(bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final data = _formKey.currentState!.value;
    final plan = MembershipPlan(
      planId: isEditing ? widget.plan!.planId : null,
      planName: data['plan_name'],
      monthlyFee: double.parse(data['monthly_fee']),
      durationValue: int.parse(data['duration_value']),
      durationUnit: data['duration_unit'],
    );

    try {
      final provider =
          Provider.of<MembershipPlanProvider>(context, listen: false);

      if (isEditing) {
        await provider.updateMembershipPlan(plan);
        _success("${plan.planName} updated successfully!");
      } else {
        await provider.addMembershipPlan(plan);
        _success("${plan.planName} added successfully!");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _error("Failed to save plan: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.plan != null;

    final initialValues = isEditing
        ? {
            'plan_name': widget.plan!.planName,
            'monthly_fee': widget.plan!.monthlyFee.toString(),
            'duration_value': widget.plan!.durationValue.toString(),
            'duration_unit': widget.plan!.durationUnit,
          }
        : {
            'duration_value': '12',
            'duration_unit': DurationUnit.months,
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? "Edit Membership Plan" : "Add Membership Plan",
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const GymIcon(
                GymIconName.trash,
                size: 20,
                color: AppColors.danger,
              ),
              tooltip: 'Delete Plan',
              onPressed: () => _showDeleteDialog(context),
            ),
        ],
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            GymFormSection(
              title: "Plan Information",
              children: [
                _textField(
                  name: "plan_name",
                  label: "Plan Name",
                  icon: Icons.badge_outlined,
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                _textField(
                  name: "monthly_fee",
                  label: "Monthly Fee (₱)",
                  icon: Icons.attach_money_outlined,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  hintText: "e.g. 3000.00",
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Duration",
              children: [
                _durationFields(),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _submit(isEditing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GymIcon(
                    isEditing ? GymIconName.edit : GymIconName.plus,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(isEditing ? "Update Plan" : "Add Plan"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required String name,
    required String label,
    required IconData icon,
    bool isRequired = false,
    TextInputType? keyboardType,
    String? hintText,
  }) {
    return FormBuilderTextField(
      name: name,
      keyboardType: keyboardType,
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return "$label is required";
        }
        if (name == "monthly_fee") {
          if (value == null || value.isEmpty) return "Fee is required";
          if (double.tryParse(value) == null) return "Enter a valid number";
          if (double.parse(value) <= 0) return "Fee must be positive";
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _durationFields() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: FormBuilderTextField(
            name: "duration_value",
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Required";
              }
              if (int.tryParse(value) == null) {
                return "Must be number";
              }
              if (int.parse(value) <= 0) {
                return "Must be positive";
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: "Duration",
              hintText: "e.g. 12",
              prefixIcon: Padding(
                padding: EdgeInsets.all(13),
                child: GymIcon(
                  GymIconName.stopwatch,
                  size: 18,
                  color: AppColors.slate,
                ),
              ),
              prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 2,
          child: FormBuilderDropdown<DurationUnit>(
            name: "duration_unit",
            validator: (value) => value == null ? "Required" : null,
            decoration: const InputDecoration(
              labelText: "Unit",
              prefixIcon: Padding(
                padding: EdgeInsets.all(13),
                child: GymIcon(
                  GymIconName.clock,
                  size: 18,
                  color: AppColors.slate,
                ),
              ),
              prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
            ),
            items: DurationUnit.values
                .map(
                  (unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit.toDisplayString()),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            GymIcon(GymIconName.trash, size: 20, color: AppColors.danger),
            SizedBox(width: 10),
            Text("Delete Plan"),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${widget.plan!.planName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<MembershipPlanProvider>(context, listen: false)
                  .deleteMembershipPlan(widget.plan!.planId);

              Navigator.pop(context);
              Navigator.pop(context);
              _success("Plan deleted successfully!");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _success(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.positive,
      ),
    );
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.danger,
      ),
    );
  }
}
