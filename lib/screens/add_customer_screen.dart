// lib/screens/add_customer_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/customer.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddCustomerScreen extends StatefulWidget {
  final Customer? customer;

  const AddCustomerScreen({super.key, this.customer});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _submit(bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final data = _formKey.currentState!.value;
    final newCustomer = Customer(
      customerId: isEditing ? widget.customer!.customerId : null,
      firstName: data['first_name'],
      lastName: data['last_name'],
      email: data['email'],
      phoneNumber: data['phone_number'],
      dateJoined: data['date_joined'],
      address: data['address'],
      emergencyContactPhone: data['emergency_contact_phone'],
    );

    try {
      final provider = Provider.of<CustomerProvider>(context, listen: false);

      if (isEditing) {
        await provider.updateCustomer(newCustomer);
        _success("Customer updated successfully!");
      } else {
        await provider.addCustomer(newCustomer);
        _success("Customer added successfully!");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _error("Failed to save customer: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.customer != null;

    final Map<String, dynamic> initialValues = isEditing
        ? {
            'first_name': widget.customer!.firstName,
            'last_name': widget.customer!.lastName,
            'email': widget.customer!.email,
            'phone_number': widget.customer!.phoneNumber,
            'date_joined': widget.customer!.dateJoined,
            'address': widget.customer!.address,
            'emergency_contact_phone': widget.customer!.emergencyContactPhone,
          }
        : {
            'date_joined': DateTime.now(),
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Customer" : "Add New Customer"),
        actions: [
          if (isEditing)
            IconButton(
              icon: const GymIcon(
                GymIconName.trash,
                size: 20,
                color: AppColors.danger,
              ),
              tooltip: 'Delete Customer',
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
              title: "Personal Information",
              children: [
                _textField(
                  name: "first_name",
                  label: "First Name",
                  icon: Icons.person_outline,
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                _textField(
                  name: "last_name",
                  label: "Last Name",
                  icon: Icons.person_outline,
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                _textField(
                  name: "email",
                  label: "Email Address",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                _textField(
                  name: "phone_number",
                  label: "Phone Number",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Additional Information",
              children: [
                _datePicker(),
                const SizedBox(height: 14),
                _textField(
                  name: "address",
                  label: "Address",
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                _textField(
                  name: "emergency_contact_phone",
                  label: "Emergency Contact Phone",
                  icon: Icons.emergency_outlined,
                  keyboardType: TextInputType.phone,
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
                    isEditing ? GymIconName.edit : GymIconName.userPlus,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(isEditing ? "Update Customer" : "Add Customer"),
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
    int maxLines = 1,
  }) {
    return FormBuilderTextField(
      name: name,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: isRequired
          ? (value) {
              if (value == null || value.isEmpty) {
                return "$label is required";
              }
              if (name == 'email' &&
                  !RegExp(r"^[^@]+@[^@]+\.[^@]+").hasMatch(value)) {
                return "Enter a valid email";
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _datePicker() {
    return FormBuilderDateTimePicker(
      name: 'date_joined',
      inputType: InputType.date,
      format: DateFormat("yyyy-MM-dd"),
      validator: (val) => val == null ? "Required" : null,
      decoration: const InputDecoration(
        labelText: "Date Joined",
        prefixIcon: Padding(
          padding: EdgeInsets.all(13),
          child: GymIcon(GymIconName.calendar, size: 18, color: AppColors.slate),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      ),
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
            Text("Delete Customer"),
          ],
        ),
        content: Text(
          "Are you sure you want to delete ${widget.customer!.firstName} ${widget.customer!.lastName}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Provider.of<CustomerProvider>(context, listen: false)
                  .deleteCustomer(widget.customer!.customerId);

              Navigator.pop(context);
              Navigator.pop(context);
              _success("Customer deleted successfully!");
            },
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
