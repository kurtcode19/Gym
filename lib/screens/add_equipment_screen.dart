// lib/screens/add_equipment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/equipment.dart';
import 'package:gym/providers/equipment_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddEquipmentScreen extends StatefulWidget {
  final Equipment? equipment;

  const AddEquipmentScreen({super.key, this.equipment});

  @override
  State<AddEquipmentScreen> createState() => _AddEquipmentScreenState();
}

class _AddEquipmentScreenState extends State<AddEquipmentScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _submit(bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final data = _formKey.currentState!.value;
    final newEquipment = Equipment(
      equipmentId: isEditing ? widget.equipment!.equipmentId : null,
      equipmentName: data['equipment_name'],
      purchaseDate: data['purchase_date'],
      condition: data['condition'],
    );

    try {
      final provider = Provider.of<EquipmentProvider>(context, listen: false);

      if (isEditing) {
        await provider.updateEquipment(newEquipment);
        _showSnackBar("Equipment updated!");
      } else {
        await provider.addEquipment(newEquipment);
        _showSnackBar("Equipment added!");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showSnackBar("Error: $e", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.equipment != null;

    final initialValues = isEditing
        ? {
            'equipment_name': widget.equipment!.equipmentName,
            'purchase_date': widget.equipment!.purchaseDate,
            'condition': widget.equipment!.condition,
          }
        : {
            'purchase_date': DateTime.now(),
            'condition': 'Good',
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Equipment" : "Add Equipment"),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            GymFormSection(
              title: "Equipment Details",
              children: [
                FormBuilderTextField(
                  name: 'equipment_name',
                  decoration: const InputDecoration(
                    labelText: 'Equipment Name',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.barbell,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    prefixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 14),
                FormBuilderDateTimePicker(
                  name: 'purchase_date',
                  decoration: const InputDecoration(
                    labelText: 'Purchase Date',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.calendar,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    prefixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  inputType: InputType.date,
                  format: DateFormat('yyyy-MM-dd'),
                  validator: (v) => v == null ? "Required" : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Status & Condition",
              children: [
                FormBuilderDropdown<String>(
                  name: 'condition',
                  decoration: const InputDecoration(
                    labelText: 'Condition',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.wrench,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    prefixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                  items: const [
                    DropdownMenuItem(value: 'New', child: Text('New')),
                    DropdownMenuItem(value: 'Good', child: Text('Good')),
                    DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                    DropdownMenuItem(
                      value: 'Needs Repair',
                      child: Text('Needs Repair'),
                    ),
                    DropdownMenuItem(
                      value: 'Out of Service',
                      child: Text('Out of Service'),
                    ),
                  ],
                ),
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
                  Text(isEditing ? "Save Changes" : "Add Equipment"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
