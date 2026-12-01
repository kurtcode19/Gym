// lib/screens/add_pt_session_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:gym/models/pt_session.dart';
import 'package:gym/models/trainer_package.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/database_helper.dart';
import 'package:gym/providers/pt_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddPTSessionScreen extends StatefulWidget {
  final String? preselectedCustomerId;
  final String? preselectedTrainerId;
  final String? preselectedPackageId;

  const AddPTSessionScreen({
    super.key,
    this.preselectedCustomerId,
    this.preselectedTrainerId,
    this.preselectedPackageId,
  });

  @override
  State<AddPTSessionScreen> createState() => _AddPTSessionScreenState();
}

class _AddPTSessionScreenState extends State<AddPTSessionScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  List<TrainerPackage> _availablePackages = [];
  bool _isLoadingPackages = false;

  bool _usingPackage = false;
  double _trainerRate = 0.0;

  @override
  void initState() {
    super.initState();

    _usingPackage = widget.preselectedPackageId != null;

    if (widget.preselectedCustomerId != null) {
      Future.microtask(() {
        _fetchPackages(widget.preselectedCustomerId!);
      });
    }

    _loadPreselectedTrainer();
  }

  void _loadPreselectedTrainer() {
    if (widget.preselectedTrainerId == null) return;

    try {
      final trainerProvider =
          Provider.of<TrainerProvider>(context, listen: false);

      final trainer = trainerProvider.trainers.firstWhere(
        (t) => t.trainerId == widget.preselectedTrainerId,
        orElse: () => throw Exception("Trainer not found"),
      );

      _trainerRate = trainer.ratePerSession;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_usingPackage) {
          _formKey.currentState?.fields['cost']
              ?.didChange(_trainerRate.toStringAsFixed(2));
        }
      });
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Unable to load trainer rate."),
            backgroundColor: AppColors.danger,
          ),
        );
      });
    }
  }

  InputDecoration _fieldDecoration(
    String label,
    GymIconName icon, {
    String? hintText,
    String? suffixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      suffixText: suffixText,
      prefixIcon: Padding(
        padding: const EdgeInsets.all(13),
        child: GymIcon(icon, size: 18, color: AppColors.slate),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }

  Future<void> _fetchPackages(String customerId) async {
    setState(() => _isLoadingPackages = true);

    try {
      final db = DatabaseHelper();
      final raw = await db.getTrainerPackages();

      final filtered = raw
          .map((m) => TrainerPackage.fromJson(m))
          .where(
            (p) =>
                p.customerId == customerId &&
                p.calculatedStatus == "Active" &&
                p.sessionsRemaining > 0,
          )
          .toList();

      if (mounted) setState(() => _availablePackages = filtered);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to load PT packages."),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingPackages = false);
    }
  }

  void _onTrainerSelected(String? trainerId) {
    if (trainerId == null) return;

    try {
      final trainerProvider =
          Provider.of<TrainerProvider>(context, listen: false);

      final trainer = trainerProvider.trainers.firstWhere(
        (t) => t.trainerId == trainerId,
        orElse: () => throw Exception("Trainer not found"),
      );

      setState(() => _trainerRate = trainer.ratePerSession);

      if (!_usingPackage) {
        _formKey.currentState?.fields['cost']
            ?.didChange(_trainerRate.toStringAsFixed(2));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to update trainer info."),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);
    final trainerProvider = Provider.of<TrainerProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Book PT Session"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: FormBuilder(
          key: _formKey,
          initialValue: {
            'customer_id': widget.preselectedCustomerId,
            'trainer_id': widget.preselectedTrainerId,
            'package_id': widget.preselectedPackageId ?? 'cash',
            'start_time': DateTime.now().add(const Duration(hours: 1)),
            'duration': '60',
            'cost': widget.preselectedPackageId != null
                ? "0.00"
                : _trainerRate.toStringAsFixed(2),
            'is_paid': false,
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GymFormSection(
                title: "Participants",
                children: [
                  FormBuilderDropdown<String>(
                    name: 'customer_id',
                    enabled: widget.preselectedCustomerId == null,
                    decoration: _fieldDecoration(
                      "Customer",
                      GymIconName.members,
                      hintText: "Select",
                    ),
                    items: customerProvider.customers
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.customerId,
                            child: Text("${c.firstName} ${c.lastName}"),
                          ),
                        )
                        .toList(),
                    onChanged: widget.preselectedCustomerId == null
                        ? (val) {
                            if (val != null) _fetchPackages(val);
                          }
                        : null,
                  ),
                  const SizedBox(height: 14),
                  FormBuilderDropdown<String>(
                    name: 'trainer_id',
                    enabled: widget.preselectedTrainerId == null,
                    decoration: _fieldDecoration(
                      "Trainer",
                      GymIconName.barbell,
                      hintText: "Select",
                    ),
                    items: trainerProvider.trainers
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.trainerId,
                            child: Text(
                              "${t.firstName} ${t.lastName} (₱${t.ratePerSession})",
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: widget.preselectedTrainerId == null
                        ? _onTrainerSelected
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Schedule",
                children: [
                  FormBuilderDateTimePicker(
                    name: 'start_time',
                    inputType: InputType.both,
                    decoration: _fieldDecoration(
                      "Date & Time",
                      GymIconName.calendar,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'duration',
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration(
                      "Duration",
                      GymIconName.stopwatch,
                      hintText: "Enter duration in minutes",
                      suffixText: "min",
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return "Required";
                      }
                      final parsed = int.tryParse(val);
                      if (parsed == null) {
                        return "Must be a valid number";
                      }
                      if (parsed < 30) {
                        return "Minimum duration is 30 minutes";
                      }
                      if (parsed > 300) {
                        return "Maximum duration is 5 hours (300 minutes)";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sessions must be between 30 minutes and 5 hours.",
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GymFormSection(
                title: "Payment",
                children: [
                  _isLoadingPackages
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: LinearProgressIndicator(
                            color: AppColors.accent,
                          ),
                        )
                      : FormBuilderDropdown<String>(
                          name: 'package_id',
                          enabled: widget.preselectedPackageId == null,
                          decoration: _fieldDecoration(
                            "Payment Method",
                            GymIconName.card,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: 'cash',
                              child: Text("Pay Per Session"),
                            ),
                            ..._availablePackages.map(
                              (p) => DropdownMenuItem(
                                value: p.packageId,
                                child: Text(
                                  "${p.packageName} (${p.sessionsRemaining} left)",
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            try {
                              if (val == 'cash') {
                                _formKey.currentState?.fields['cost']?.didChange(
                                  _trainerRate.toStringAsFixed(2),
                                );
                                setState(() => _usingPackage = false);
                              } else {
                                _formKey.currentState?.fields['cost']
                                    ?.didChange("0.00");
                                setState(() => _usingPackage = true);
                              }
                            } catch (_) {}
                          },
                        ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: FormBuilderTextField(
                          name: 'cost',
                          readOnly: _usingPackage,
                          keyboardType: TextInputType.number,
                          decoration: _fieldDecoration(
                            "Cost (₱)",
                            GymIconName.wallet,
                            hintText: "0.00",
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: FormBuilderSwitch(
                          name: 'is_paid',
                          enabled: !_usingPackage,
                          title: Text(
                            "Paid",
                            style: AppTheme.bodyStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.obsidian,
                            ),
                          ),
                          decoration: const InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          activeColor: AppColors.positive,
                          inactiveThumbColor: AppColors.slateLight,
                          inactiveTrackColor: AppColors.surfaceMuted,
                        ),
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
              onPressed: _handleSave,
              child: const Text("Confirm Booking"),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fix the highlighted fields."),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    try {
      final data = _formKey.currentState!.value;

      final duration = int.tryParse(data['duration'].toString());
      if (duration == null) {
        throw Exception("Invalid session duration.");
      }

      if (duration < 30 || duration > 300) {
        throw Exception(
          "Session duration must be between 30 and 300 minutes.",
        );
      }

      final cost = double.tryParse(data['cost'].toString());
      if (cost == null || cost < 0) {
        throw Exception("Invalid cost value.");
      }

      final ptProvider = Provider.of<PTProvider>(context, listen: false);

      bool isAvailable = false;
      try {
        isAvailable = ptProvider.checkAvailability(
          data['trainer_id'],
          data['start_time'],
          duration,
        );
      } catch (_) {
        throw Exception("Unable to validate trainer availability.");
      }

      if (!isAvailable) {
        throw Exception("Trainer is already booked at this time.");
      }

      final session = PTSession(
        sessionId: const Uuid().v4(),
        customerId: data['customer_id'],
        trainerId: data['trainer_id'],
        packageId: data['package_id'] == 'cash' ? null : data['package_id'],
        startTime: data['start_time'],
        durationMinutes: duration,
        cost: cost,
        status: "Completed",
        isPaid: data['package_id'] == 'cash' ? data['is_paid'] ?? false : false,
        trainerPaid: false,
        notes: null,
      );

      await ptProvider.addSession(session);

      if (mounted) {
        await AppRefresher.refreshAll(context);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("PT Session saved successfully!"),
            backgroundColor: AppColors.positive,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll("Exception:", "").trim(),
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
