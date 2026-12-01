import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:gym/models/payment.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/providers/payment_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddPaymentScreen extends StatefulWidget {
  final Payment? payment;
  final String? preSelectedMembershipId;

  const AddPaymentScreen({
    super.key,
    this.payment,
    this.preSelectedMembershipId,
  });

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  String? _selectedMembershipId;
  double _planMonthlyFee = 0.0;
  bool _isSubmitting = false;

  Widget _prefixIcon(GymIconName icon) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: GymIcon(icon, size: 18, color: AppColors.slate),
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedMembershipId = widget.preSelectedMembershipId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.payment != null) {
        _loadMembershipDetails(widget.payment!.membershipId, context);
      } else if (widget.preSelectedMembershipId != null) {
        _loadMembershipDetails(widget.preSelectedMembershipId!, context);
      }
    });
  }

  void _loadMembershipDetails(String membershipId, BuildContext context) {
    final membershipProvider =
        Provider.of<MembershipProvider>(context, listen: false);

    try {
      final selectedMembership = membershipProvider.memberships.firstWhere(
        (dm) => dm.membership.membershipId == membershipId,
      );

      setState(() {
        _planMonthlyFee = selectedMembership.planMonthlyFee;
      });

      if (widget.payment == null) {
        _formKey.currentState?.fields['amount']
            ?.didChange(_planMonthlyFee.toStringAsFixed(2));
      }
    } catch (_) {}
  }

  void _onMembershipChanged(String? membershipId, BuildContext context) {
    if (membershipId == null) return;

    setState(() => _selectedMembershipId = membershipId);

    final membershipProvider =
        Provider.of<MembershipProvider>(context, listen: false);

    try {
      final selectedMembership = membershipProvider.memberships.firstWhere(
        (dm) => dm.membership.membershipId == membershipId,
      );

      setState(() {
        _planMonthlyFee = selectedMembership.planMonthlyFee;
      });

      _formKey.currentState?.fields['amount']
          ?.didChange(_planMonthlyFee.toStringAsFixed(2));
    } catch (_) {}
  }

  List<DetailedMembership> _getActiveMemberships(
    MembershipProvider membershipProvider,
  ) {
    return membershipProvider.memberships
        .where((dm) => dm.membership.status.toLowerCase() != 'expired')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.payment != null;
    final membershipProvider = Provider.of<MembershipProvider>(context);
    final activeMemberships = _getActiveMemberships(membershipProvider);

    final initialValues = isEditing
        ? {
            'membership_id': widget.payment!.membershipId,
            'amount': widget.payment!.amount.toStringAsFixed(2),
            'method': widget.payment!.method,
            'payment_date': widget.payment!.paymentDate,
            'status': widget.payment!.status,
          }
        : {
            'membership_id': _selectedMembershipId,
            'amount': '0.00',
            'method': 'Cash',
            'payment_date': DateTime.now(),
            'status': 'Completed',
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Payment' : 'Record Payment'),
      ),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : FormBuilder(
              key: _formKey,
              initialValue: initialValues,
              enabled: !membershipProvider.isLoading && !_isSubmitting,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  GymFormSection(
                    title: 'Membership link',
                    children: [
                      FormBuilderDropdown<String>(
                        name: 'membership_id',
                        decoration: InputDecoration(
                          labelText: 'Select Membership',
                          prefixIcon: _prefixIcon(GymIconName.members),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        validator: (value) => value == null ? 'Required' : null,
                        items: activeMemberships
                            .map(
                              (dm) => DropdownMenuItem(
                                value: dm.membership.membershipId,
                                child: Text(
                                  '${dm.customerFirstName} ${dm.customerLastName} (₱${dm.planMonthlyFee})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            _onMembershipChanged(value, context),
                      ),
                      if (_selectedMembershipId != null && !isEditing) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Row(
                            children: [
                              const GymIcon(
                                GymIconName.info,
                                size: 16,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Monthly Fee: ₱${_planMonthlyFee.toStringAsFixed(2)}',
                                style: AppTheme.bodyStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  GymFormSection(
                    title: 'Transaction details',
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: FormBuilderTextField(
                              name: 'amount',
                              decoration: InputDecoration(
                                labelText: 'Amount',
                                prefixIcon: _prefixIcon(GymIconName.wallet),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Required';
                                }
                                if (double.tryParse(v) == null) {
                                  return 'Invalid number';
                                }
                                if (double.parse(v) <= 0) {
                                  return 'Must be greater than 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          if (_selectedMembershipId != null && !isEditing)
                            Padding(
                              padding: const EdgeInsets.only(left: 10, top: 2),
                              child: OutlinedButton(
                                onPressed: () {
                                  _formKey.currentState?.fields['amount']
                                      ?.didChange(
                                    _planMonthlyFee.toStringAsFixed(2),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  foregroundColor: AppColors.accent,
                                  side: const BorderSide(
                                    color: AppColors.accent,
                                  ),
                                ),
                                child: const Text('Use fee'),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FormBuilderDropdown<String>(
                        name: 'method',
                        decoration: InputDecoration(
                          labelText: 'Payment Method',
                          prefixIcon: _prefixIcon(GymIconName.card),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                          DropdownMenuItem(
                            value: 'Card',
                            child: Text('Credit/Debit Card'),
                          ),
                          DropdownMenuItem(
                            value: 'Bank Transfer',
                            child: Text('Bank Transfer'),
                          ),
                          DropdownMenuItem(
                            value: 'Online',
                            child: Text('Online Payment'),
                          ),
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FormBuilderDateTimePicker(
                        name: 'payment_date',
                        decoration: InputDecoration(
                          labelText: 'Payment Date',
                          prefixIcon: _prefixIcon(GymIconName.calendar),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        inputType: InputType.date,
                        format: DateFormat('yyyy-MM-dd'),
                      ),
                      const SizedBox(height: 14),
                      FormBuilderDropdown<String>(
                        name: 'status',
                        decoration: InputDecoration(
                          labelText: 'Status',
                          prefixIcon: _prefixIcon(GymIconName.info),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Completed',
                            child: Text('Completed'),
                          ),
                          DropdownMenuItem(
                            value: 'Pending',
                            child: Text('Pending'),
                          ),
                          DropdownMenuItem(
                            value: 'Failed',
                            child: Text('Failed'),
                          ),
                          DropdownMenuItem(
                            value: 'Refunded',
                            child: Text('Refunded'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: 16),
                    GymCard(
                      color: AppColors.warningSoft,
                      borderColor: AppColors.warning.withValues(alpha: 0.25),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const GymIcon(
                            GymIconName.info,
                            size: 18,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Marking as Completed will update the membership status to Active.',
                              style: AppTheme.bodyStyle(
                                fontSize: 13,
                                color: AppColors.obsidian,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.borderSubtle, width: 1),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () async {
                      if (_formKey.currentState?.saveAndValidate() ?? false) {
                        setState(() => _isSubmitting = true);

                        final data = _formKey.currentState!.value;

                        final paymentToSave = Payment(
                          paymentId:
                              isEditing ? widget.payment!.paymentId : null,
                          membershipId: data['membership_id'],
                          amount: double.parse(data['amount']),
                          method: data['method'],
                          paymentDate: data['payment_date'],
                          status: data['status'],
                        );

                        try {
                          final provider = Provider.of<PaymentProvider>(
                            context,
                            listen: false,
                          );

                          if (isEditing) {
                            await provider.updatePayment(paymentToSave);
                            _showSnackBar('Payment updated!');
                          } else {
                            await provider.addPayment(paymentToSave);
                            _showSnackBar('Payment recorded successfully!');
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          _showSnackBar('Error: $e', isError: true);
                        } finally {
                          if (mounted) {
                            setState(() => _isSubmitting = false);
                          }
                        }
                      }
                    },
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(isEditing ? 'Update Payment' : 'Confirm Payment'),
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
