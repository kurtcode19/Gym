import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';

import 'package:gym/models/product.dart';
import 'package:gym/providers/product_category_provider.dart';
import 'package:gym/providers/product_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // For editing
  final String? initialCategoryId;

  const AddProductScreen({
    super.key,
    this.product,
    this.initialCategoryId,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool isSubmitting = false;

  Widget _prefixIcon(GymIconName icon) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: GymIcon(icon, size: 18, color: AppColors.slate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;
    final categoryProvider =
        Provider.of<ProductCategoryProvider>(context, listen: false);

    final initialValues = isEditing
        ? {
            'product_name': widget.product!.productName,
            'category_id': widget.product!.categoryId,
            'description': widget.product!.description,
            'unit_price': widget.product!.unitPrice.toString(),
            'stock_quantity': widget.product!.stockQuantity.toString(),
            'status': widget.product!.status,
          }
        : {
            'category_id': widget.initialCategoryId,
            'unit_price': '0',
            'stock_quantity': '0',
            'status': 'Available',
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            GymFormSection(
              title: 'Basic information',
              children: [
                FormBuilderTextField(
                  name: 'product_name',
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    prefixIcon: _prefixIcon(GymIconName.box),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                FormBuilderDropdown<String>(
                  name: 'category_id',
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: _prefixIcon(GymIconName.layers),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Uncategorized'),
                    ),
                    ...categoryProvider.categories
                        .where((c) => c.status == 'Active')
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.categoryId,
                            child: Text(c.categoryName),
                          ),
                        ),
                  ],
                  validator: (v) {
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'description',
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Pricing and stock',
              children: [
                FormBuilderTextField(
                  name: 'unit_price',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Unit Price (₱)',
                    prefixIcon: _prefixIcon(GymIconName.wallet),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final val = double.tryParse(v);
                    if (val == null) return 'Invalid number';
                    if (val < 0) return 'Cannot be negative';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'stock_quantity',
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Stock Quantity',
                    prefixIcon: _prefixIcon(GymIconName.box),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final val = int.tryParse(v);
                    if (val == null) return 'Invalid number';
                    if (val < 0) return 'Cannot be negative';
                    return null;
                  },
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
                      value: 'Available',
                      child: Text('Available'),
                    ),
                    DropdownMenuItem(
                      value: 'Out of Stock',
                      child: Text('Out of Stock'),
                    ),
                    DropdownMenuItem(
                      value: 'Discontinued',
                      child: Text('Discontinued'),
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
              onPressed: isSubmitting ? null : () => _submit(context, isEditing),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(isEditing ? 'Save Changes' : 'Add Product'),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, bool isEditing) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      _toastError(context, 'Please correct the highlighted errors.');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final data = _formKey.currentState!.value;
      final provider = Provider.of<ProductProvider>(context, listen: false);

      final exists = provider.products.any((p) =>
          p.product.productName.trim().toLowerCase() ==
              data['product_name'].trim().toLowerCase() &&
          p.product.productId != widget.product?.productId);

      if (exists) {
        _toastError(context, 'A product with this name already exists.');
        setState(() => isSubmitting = false);
        return;
      }

      final product = Product(
        productId: isEditing ? widget.product!.productId : null,
        productName: data['product_name'],
        categoryId: data['category_id'],
        description: data['description'],
        unitPrice: double.parse(data['unit_price']),
        stockQuantity: int.parse(data['stock_quantity']),
        status: data['status'],
      );

      if (isEditing) {
        await provider.updateProduct(product);
        if (context.mounted) _toastSuccess(context, 'Product updated!');
      } else {
        await provider.addProduct(product);
        if (context.mounted) _toastSuccess(context, 'Product added!');
      }

      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) _toastError(context, 'Error saving product: $e');
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  void _toastSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.positive,
      ),
    );
  }

  void _toastError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.danger,
      ),
    );
  }
}
