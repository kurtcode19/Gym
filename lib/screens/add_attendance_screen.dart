// lib/screens/add_attendance_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/attendance.dart';
import 'package:gym/providers/attendance_provider.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddAttendanceScreen extends StatefulWidget {
  final Attendance? attendance;

  const AddAttendanceScreen({super.key, this.attendance});

  @override
  State<AddAttendanceScreen> createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  void _onCustomerSelected(String? customerId) {
    if (customerId == null) return;

    final membershipProvider =
        Provider.of<MembershipProvider>(context, listen: false);

    final hasActiveMembership = membershipProvider.memberships.any(
      (m) =>
          m.membership.customerId == customerId &&
          m.membership.status.toLowerCase() == 'active' &&
          m.membership.endDate.isAfter(DateTime.now()),
    );

    if (hasActiveMembership) {
      _formKey.currentState?.fields['type']?.didChange('Member');
      _formKey.currentState?.fields['amount_paid']?.didChange('0.00');
    } else {
      _formKey.currentState?.fields['type']?.didChange('Walk-In');
      _formKey.currentState?.fields['amount_paid']?.didChange('15.00');
    }
  }

  Future<void> _submit(bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final data = _formKey.currentState!.value;
    final newAttendance = Attendance(
      attendanceId: isEditing ? widget.attendance!.attendanceId : null,
      memberId: data['member_id'],
      checkinTime: data['checkin_time'],
      checkoutTime: data['checkout_time'],
      date: data['date'],
      facilityUsed: data['facility_used'],
      type: data['type'],
      amountPaid: double.tryParse(data['amount_paid'].toString()) ?? 0.0,
    );

    try {
      final provider = Provider.of<AttendanceProvider>(context, listen: false);
      if (isEditing) {
        await provider.updateAttendance(newAttendance);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record updated!'),
              backgroundColor: AppColors.positive,
            ),
          );
        }
      } else {
        await provider.addAttendance(newAttendance);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Checked in!'),
              backgroundColor: AppColors.positive,
            ),
          );
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.attendance != null;
    final customerProvider = Provider.of<CustomerProvider>(context);

    // Ensure memberships are available for auto-select logic
    Provider.of<MembershipProvider>(context);

    final Map<String, dynamic> initialValues = isEditing
        ? {
            'member_id': widget.attendance!.memberId,
            'checkin_time': widget.attendance!.checkinTime,
            'checkout_time': widget.attendance!.checkoutTime,
            'date': widget.attendance!.date,
            'facility_used': widget.attendance!.facilityUsed,
            'type': widget.attendance!.type,
            'amount_paid': widget.attendance!.amountPaid.toStringAsFixed(2),
          }
        : {
            'checkin_time': DateTime.now(),
            'date': DateTime.now(),
            'type': 'Member',
            'amount_paid': '0.00',
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Attendance' : 'Add New Attendance'),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        enabled: !customerProvider.isLoading,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            GymFormSection(
              title: 'Member & Visit',
              children: [
                FormBuilderDropdown<String>(
                  name: 'member_id',
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.users,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    prefixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (value) =>
                      value == null ? 'Please select a customer' : null,
                  items: customerProvider.customers
                      .map(
                        (customer) => DropdownMenuItem<String>(
                          value: customer.customerId,
                          child: Text(
                            '${customer.firstName} ${customer.lastName}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => _onCustomerSelected(val),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: FormBuilderDropdown<String>(
                        name: 'type',
                        decoration: const InputDecoration(
                          labelText: 'Visit Type',
                        ),
                        validator: (val) => val == null ? 'Required' : null,
                        items: ['Member', 'Walk-In', 'Guest', 'Staff']
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == 'Walk-In') {
                            _formKey.currentState?.fields['amount_paid']
                                ?.didChange('15.00');
                          } else if (val == 'Member') {
                            _formKey.currentState?.fields['amount_paid']
                                ?.didChange('0.00');
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FormBuilderTextField(
                        name: 'amount_paid',
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₱',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null) return 'Invalid #';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Session Timing',
              children: [
                FormBuilderDateTimePicker(
                  name: 'checkin_time',
                  decoration: const InputDecoration(
                    labelText: 'Check-in Time',
                    suffixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.clock,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    suffixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  inputType: InputType.both,
                  format: DateFormat('yyyy-MM-dd h:mm a'),
                  validator: (value) => value == null ? 'Required' : null,
                  onChanged: (DateTime? newValue) {
                    if (newValue != null) {
                      _formKey.currentState?.fields['date']?.didChange(
                        DateTime(newValue.year, newValue.month, newValue.day),
                      );
                    }
                  },
                ),
                const SizedBox(height: 14),
                FormBuilderDateTimePicker(
                  name: 'checkout_time',
                  decoration: const InputDecoration(
                    labelText: 'Check-out Time (Optional)',
                    suffixIcon: Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.checkOut,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    suffixIconConstraints:
                        BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  inputType: InputType.both,
                  format: DateFormat('yyyy-MM-dd h:mm a'),
                ),
                FormBuilderField(
                  name: 'date',
                  builder: (field) => const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Facility',
              children: [
                FormBuilderTextField(
                  name: 'facility_used',
                  decoration: const InputDecoration(
                    labelText: 'Facility Used (Optional)',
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
              onPressed:
                  customerProvider.isLoading ? null : () => _submit(isEditing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GymIcon(
                    isEditing ? GymIconName.edit : GymIconName.checkIn,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(isEditing ? 'Update Attendance' : 'Check In'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
