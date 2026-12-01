import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';

import 'package:gym/models/product_category.dart';
import 'package:gym/providers/product_category_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddProductCategoryScreen extends StatefulWidget {
  final ProductCategory? category; // Optional: for editing existing category

  const AddProductCategoryScreen({super.key, this.category});

  @override
  State<AddProductCategoryScreen> createState() =>
      _AddProductCategoryScreenState();
}

class _AddProductCategoryScreenState extends State<AddProductCategoryScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Widget _prefixIcon(GymIconName icon) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: GymIcon(icon, size: 18, color: AppColors.slate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;

    final Map<String, dynamic> initialValues = isEditing
        ? {
            'category_name': widget.category!.categoryName,
            'description': widget.category!.description,
            'status': widget.category!.status,
          }
        : {
            'status': 'Active',
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Product Category' : 'Add Product Category',
        ),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            GymFormSection(
              title: 'Category details',
              children: [
                FormBuilderTextField(
                  name: 'category_name',
                  decoration: InputDecoration(
                    labelText: 'Category Name',
                    prefixIcon: _prefixIcon(GymIconName.layers),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Category name cannot be empty'
                      : null,
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'description',
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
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
                  validator: (value) => value == null || value.isEmpty
                      ? 'Status cannot be empty'
                      : null,
                  items: const [
                    DropdownMenuItem(value: 'Active', child: Text('Active')),
                    DropdownMenuItem(
                      value: 'Inactive',
                      child: Text('Inactive'),
                    ),
                  ],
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
                  final newCategory = ProductCategory(
                    categoryId: isEditing ? widget.category!.categoryId : null,
                    categoryName: data['category_name'],
                    description: data['description'],
                    status: data['status'],
                  );

                  final provider = Provider.of<ProductCategoryProvider>(
                    context,
                    listen: false,
                  );

                  if (isEditing) {
                    await provider.updateProductCategory(newCategory);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${newCategory.categoryName} updated successfully!',
                          ),
                          backgroundColor: AppColors.positive,
                        ),
                      );
                    }
                  } else {
                    await provider.addProductCategory(newCategory);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${newCategory.categoryName} added successfully!',
                          ),
                          backgroundColor: AppColors.positive,
                        ),
                      );
                    }
                  }
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                }
              },
              child: Text(isEditing ? 'Update Category' : 'Add Category'),
            ),
          ),
        ),
      ),
    );
  }
}
