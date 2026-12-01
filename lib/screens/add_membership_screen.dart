// lib/screens/add_membership_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/membership.dart';
import 'package:gym/models/membership_plan.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/membership_plan_provider.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddMembershipScreen extends StatefulWidget {
  final Membership? membership;
  final bool isRenewal;

  const AddMembershipScreen({
    super.key,
    this.membership,
    this.isRenewal = false,
  });

  @override
  State<AddMembershipScreen> createState() => _AddMembershipScreenState();
}

class _AddMembershipScreenState extends State<AddMembershipScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  MembershipPlan? _selectedPlan;

  @override
  void initState() {
    super.initState();

    if (widget.membership != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final planProvider =
            Provider.of<MembershipPlanProvider>(context, listen: false);
        try {
          _selectedPlan = planProvider.plans.firstWhere(
            (plan) => plan.planId == widget.membership!.planId,
          );
          if (mounted) setState(() {});
        } catch (_) {}
      });
    }
  }

  void _updateEndDate() {
    final start =
        _formKey.currentState?.fields["start_date"]?.value as DateTime?;

    if (start != null && _selectedPlan != null) {
      final newEnd = _selectedPlan!.calculateEndDate(start);
      _formKey.currentState?.fields["end_date"]?.didChange(newEnd);
    }
  }

  Future<void> _submit(bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final data = _formKey.currentState!.value;
    final customerId = data["customer_id"];

    try {
      final membershipProvider =
          Provider.of<MembershipProvider>(context, listen: false);

      // Prevent duplicate active or pending membership for the same customer
      final existing = membershipProvider.memberships.where(
        (m) =>
            m.membership.customerId == customerId &&
            (m.membership.status == "Active" ||
                m.membership.status == "Pending"),
      );

      if (!isEditing && existing.isNotEmpty) {
        _error("This customer already has an active membership.");
        return;
      }

      final membership = Membership(
        membershipId: isEditing ? widget.membership!.membershipId : null,
        customerId: customerId,
        planId: data["plan_id"],
        startDate: data["start_date"],
        endDate: data["end_date"],
        status: data["status"],
      );

      if (isEditing) {
        await membershipProvider.updateMembership(membership);
        _success("Membership updated!");
      } else {
        await membershipProvider.addMembership(membership);
        _success("Membership added!");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _error("Failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.membership != null;
    final customerProvider = Provider.of<CustomerProvider>(context);
    final planProvider = Provider.of<MembershipPlanProvider>(context);

    final initialValues = isEditing
        ? {
            "customer_id": widget.membership!.customerId,
            "plan_id": widget.membership!.planId,
            "start_date": widget.membership!.startDate,
            "end_date": widget.membership!.endDate,
            "status": widget.membership!.status,
          }
        : {
            "start_date": DateTime.now(),
            "end_date": DateTime.now(),
            "status": "Pending",
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Membership" : "Add Membership"),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            GymFormSection(
              title: "Member Information",
              children: [
                _customerDropdown(customerProvider),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Plan Details",
              children: [
                _planDropdown(planProvider),
                if (_selectedPlan != null) ...[
                  const SizedBox(height: 14),
                  _planPriceTag(_selectedPlan!),
                ],
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Membership Period",
              children: [
                _datePickers(),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: "Status",
              children: [
                _statusDropdown(),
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
                  Text(isEditing ? "Update Membership" : "Add Membership"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _customerDropdown(CustomerProvider provider) {
    return FormBuilderDropdown<String>(
      name: "customer_id",
      isExpanded: true,
      validator: (v) => v == null ? "Select a customer" : null,
      decoration: const InputDecoration(
        labelText: "Customer",
        prefixIcon: Padding(
          padding: EdgeInsets.all(13),
          child: GymIcon(GymIconName.users, size: 18, color: AppColors.slate),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      ),
      selectedItemBuilder: (context) => provider.customers
          .map(
            (c) => Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${c.firstName} ${c.lastName}",
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.obsidian,
                ),
              ),
            ),
          )
          .toList(),
      items: provider.customers
          .map(
            (c) => DropdownMenuItem(
              value: c.customerId,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${c.firstName} ${c.lastName}",
                    style: AppTheme.bodyStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.obsidian,
                    ),
                  ),
                  Text(
                    c.email,
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _planDropdown(MembershipPlanProvider provider) {
    return FormBuilderDropdown<String>(
      name: "plan_id",
      isExpanded: true,
      validator: (v) => v == null ? "Select a plan" : null,
      decoration: const InputDecoration(
        labelText: "Membership Plan",
        prefixIcon: Padding(
          padding: EdgeInsets.all(13),
          child: GymIcon(GymIconName.barbell, size: 18, color: AppColors.slate),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      ),
      onChanged: (planId) {
        setState(() {
          _selectedPlan = provider.plans.firstWhere(
            (p) => p.planId == planId,
            orElse: () => provider.plans.first,
          );
        });
        _updateEndDate();
      },
      selectedItemBuilder: (context) => provider.plans
          .map(
            (plan) => Align(
              alignment: Alignment.centerLeft,
              child: Text(
                plan.planName,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.obsidian,
                ),
              ),
            ),
          )
          .toList(),
      items: provider.plans
          .map(
            (plan) => DropdownMenuItem(
              value: plan.planId,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.planName,
                    style: AppTheme.bodyStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.obsidian,
                    ),
                  ),
                  Text(
                    "₱${plan.monthlyFee.toStringAsFixed(2)} / month, ${plan.durationValue} ${plan.durationUnit.toDisplayString()}${plan.durationValue > 1 ? 's' : ''}",
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _planPriceTag(MembershipPlan plan) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: AppColors.accentSoft,
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const GymIcon(GymIconName.ticket, size: 18, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "₱${plan.monthlyFee.toStringAsFixed(2)} / month",
              style: AppTheme.bodyStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
                tabular: true,
              ),
            ),
          ),
          Text(
            "${plan.durationValue} ${plan.durationUnit.toDisplayString()}${plan.durationValue > 1 ? 's' : ''}",
            style: AppTheme.bodyStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _datePickers() {
    return Row(
      children: [
        Expanded(
          child: FormBuilderDateTimePicker(
            name: "start_date",
            inputType: InputType.date,
            format: DateFormat("yyyy-MM-dd"),
            decoration: const InputDecoration(
              labelText: "Start Date",
              prefixIcon: Padding(
                padding: EdgeInsets.all(13),
                child: GymIcon(
                  GymIconName.calendar,
                  size: 18,
                  color: AppColors.slate,
                ),
              ),
              prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
            ),
            onChanged: (_) => _updateEndDate(),
            validator: (v) => v == null ? "Required" : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FormBuilderDateTimePicker(
            name: "end_date",
            inputType: InputType.date,
            enabled: false,
            format: DateFormat("yyyy-MM-dd"),
            decoration: const InputDecoration(
              labelText: "End Date",
              fillColor: AppColors.surfaceMuted,
              prefixIcon: Padding(
                padding: EdgeInsets.all(13),
                child: GymIcon(
                  GymIconName.calendarCheck,
                  size: 18,
                  color: AppColors.slateLight,
                ),
              ),
              prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
            ),
            validator: (v) => v == null ? "Required" : null,
          ),
        ),
      ],
    );
  }

  Widget _statusDropdown() {
    return FormBuilderDropdown<String>(
      name: "status",
      validator: (v) => v == null ? "Required" : null,
      decoration: const InputDecoration(
        labelText: "Status",
        prefixIcon: Padding(
          padding: EdgeInsets.all(13),
          child: GymIcon(GymIconName.info, size: 18, color: AppColors.slate),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      ),
      items: const [
        DropdownMenuItem(value: "Active", child: Text("Active")),
        DropdownMenuItem(value: "Pending", child: Text("Pending")),
        DropdownMenuItem(value: "Expired", child: Text("Expired")),
        DropdownMenuItem(value: "Cancelled", child: Text("Cancelled")),
      ],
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
