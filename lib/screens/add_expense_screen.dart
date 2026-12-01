import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:gym/models/expense.dart';
import 'package:gym/providers/expense_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Widget _prefixIcon(GymIconName icon) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: GymIcon(icon, size: 18, color: AppColors.slate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;

    final initialValues = isEditing
        ? {
            'category': widget.expense!.category,
            'description': widget.expense!.description,
            'amount': widget.expense!.amount.toString(),
            'expense_date': widget.expense!.expenseDate,
          }
        : {
            'amount': '',
            'expense_date': DateTime.now(),
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Record Expense'),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            GymFormSection(
              title: 'Classification',
              children: [
                FormBuilderDropdown<String>(
                  name: 'category',
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: _prefixIcon(GymIconName.layers),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Rent', child: Text('Rent')),
                    DropdownMenuItem(
                      value: 'Utilities',
                      child: Text('Utilities'),
                    ),
                    DropdownMenuItem(
                      value: 'Salaries',
                      child: Text('Salaries'),
                    ),
                    DropdownMenuItem(
                      value: 'Maintenance',
                      child: Text('Maintenance'),
                    ),
                    DropdownMenuItem(
                      value: 'Supplies',
                      child: Text('Supplies'),
                    ),
                    DropdownMenuItem(
                      value: 'Marketing',
                      child: Text('Marketing'),
                    ),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'description',
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Cost and date',
              children: [
                FormBuilderTextField(
                  name: 'amount',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: _prefixIcon(GymIconName.wallet),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Invalid amount';
                    }
                    if (double.parse(value) <= 0) {
                      return 'Must be positive';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FormBuilderDateTimePicker(
                  name: 'expense_date',
                  decoration: InputDecoration(
                    labelText: 'Date',
                    prefixIcon: _prefixIcon(GymIconName.calendar),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  inputType: InputType.date,
                  format: DateFormat('yyyy-MM-dd'),
                  validator: (v) => v == null ? 'Required' : null,
                ),
              ],
            ),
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
              onPressed: () async {
                if (_formKey.currentState?.saveAndValidate() ?? false) {
                  final data = _formKey.currentState!.value;

                  final newExpense = Expense(
                    expenseId: isEditing ? widget.expense!.expenseId : null,
                    category: data['category'],
                    description: data['description'],
                    amount: double.parse(data['amount']),
                    expenseDate: data['expense_date'],
                  );

                  try {
                    final provider = Provider.of<ExpenseProvider>(
                      context,
                      listen: false,
                    );

                    if (isEditing) {
                      await provider.updateExpense(newExpense);
                      _showSnackBar('Expense updated successfully!');
                    } else {
                      await provider.addExpense(newExpense);
                      _showSnackBar('Expense added successfully!');
                    }

                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    _showSnackBar('Error: $e', isError: true);
                  }
                }
              },
              child: Text(isEditing ? 'Save Changes' : 'Record Expense'),
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.positive,
      ),
    );
  }
}
