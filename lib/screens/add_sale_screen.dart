import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'package:gym/models/product.dart';
import 'package:gym/models/sale.dart';
import 'package:gym/models/sale_item.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/product_provider.dart';
import 'package:gym/providers/sale_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AddSaleScreen extends StatefulWidget {
  final DetailedSale? detailedSale;

  const AddSaleScreen({super.key, this.detailedSale});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  List<SaleItem> _currentSaleItems = [];
  double _totalAmount = 0.0;

  String? _selectedCustomerId;
  String? _selectedProductId;

  final TextEditingController _quantityController =
      TextEditingController(text: '1');

  final TextEditingController _productSearchController =
      TextEditingController();

  Widget _prefixIcon(GymIconName icon) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: GymIcon(icon, size: 18, color: AppColors.slate),
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.detailedSale != null) {
      _currentSaleItems =
          widget.detailedSale!.items.map((e) => e.saleItem).toList();
      _selectedCustomerId = widget.detailedSale!.sale.customerId;
    }

    _calculateTotal();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _productSearchController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    double total = 0.0;
    for (var item in _currentSaleItems) {
      total += item.quantity * item.unitPrice;
    }

    setState(() {
      _totalAmount = total;
    });

    _formKey.currentState?.fields['total_amount']
        ?.didChange(_totalAmount.toStringAsFixed(2));
  }

  void _removeSaleItem(int index) {
    setState(() {
      _currentSaleItems.removeAt(index);
      _calculateTotal();
    });
  }

  void _addSaleItem(Product selectedProduct, int quantity) {
    if (quantity <= 0) {
      _showError('Quantity must be positive.');
      return;
    }

    if (selectedProduct.stockQuantity < quantity) {
      _showError(
        'Not enough stock. Only ${selectedProduct.stockQuantity} available.',
      );
      return;
    }

    final index = _currentSaleItems.indexWhere(
      (item) => item.productId == selectedProduct.productId,
    );

    if (index != -1) {
      final existing = _currentSaleItems[index];

      if (selectedProduct.stockQuantity < existing.quantity + quantity) {
        _showError('Not enough stock.');
        return;
      }

      setState(() {
        _currentSaleItems[index] =
            existing.copyWith(quantity: existing.quantity + quantity);
      });
    } else {
      _currentSaleItems.add(
        SaleItem(
          saleId: widget.detailedSale?.sale.saleId ?? const Uuid().v4(),
          productId: selectedProduct.productId,
          quantity: quantity,
          unitPrice: selectedProduct.unitPrice,
        ),
      );
    }

    _calculateTotal();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.danger),
    );
  }

  void _openProductPicker(ProductProvider provider) {
    showDialog(
      context: context,
      builder: (popupCtx) => StatefulBuilder(
        builder: (popupCtx, update) {
          final filtered = provider.products.where((p) {
            final keyword = _productSearchController.text.toLowerCase();
            return p.product.status == 'Available' &&
                p.product.stockQuantity > 0 &&
                p.product.productName.toLowerCase().contains(keyword);
          }).toList();

          return AlertDialog(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Product',
                  style: AppTheme.displayStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                GymSearchBar(
                  controller: _productSearchController,
                  hintText: 'Search product...',
                  onChanged: (_) => update(() {}),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No available products match your search.',
                        style: AppTheme.bodyStyle(color: AppColors.slate),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.15,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (_, i) {
                        final prod = filtered[i].product;
                        final isSelected = prod.productId == _selectedProductId;

                        return GymCard(
                          onTap: () {
                            setState(() => _selectedProductId = prod.productId);
                            Navigator.pop(popupCtx);
                          },
                          borderColor: isSelected
                              ? AppColors.accent
                              : AppColors.border,
                          color: isSelected
                              ? AppColors.accentSoft
                              : AppColors.surface,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prod.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.bodyStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '₱${prod.unitPrice.toStringAsFixed(2)}',
                                style: AppTheme.displayStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                  tabular: true,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${prod.stockQuantity} in stock',
                                style: AppTheme.bodyStyle(
                                  fontSize: 12,
                                  color: AppColors.slate,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(popupCtx),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.detailedSale != null;

    final customerProvider = Provider.of<CustomerProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    final initialValues = isEditing
        ? {
            'customer_id': widget.detailedSale!.sale.customerId,
            'sale_date': widget.detailedSale!.sale.saleDate,
            'payment_method': widget.detailedSale!.sale.paymentMethod,
            'total_amount':
                widget.detailedSale!.sale.totalAmount.toStringAsFixed(2),
          }
        : {
            'customer_id': _selectedCustomerId,
            'sale_date': DateTime.now(),
            'payment_method': 'Cash',
            'total_amount': '0.00',
          };

    final selectedName = _selectedProductId == null
        ? ''
        : productProvider.products
            .firstWhere((p) => p.product.productId == _selectedProductId!)
            .product
            .productName;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Sale' : 'New Sale'),
      ),
      body: FormBuilder(
        key: _formKey,
        initialValue: initialValues,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            GymFormSection(
              title: 'Transaction details',
              children: [
                FormBuilderDropdown<String>(
                  name: 'customer_id',
                  decoration: InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: _prefixIcon(GymIconName.members),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  validator: (v) => v == null ? 'Required' : null,
                  items: customerProvider.customers
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.customerId,
                          child: Text('${c.firstName} ${c.lastName}'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCustomerId = val),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FormBuilderDateTimePicker(
                        name: 'sale_date',
                        decoration: InputDecoration(
                          labelText: 'Sale Date',
                          prefixIcon: _prefixIcon(GymIconName.calendar),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        inputType: InputType.date,
                        format: DateFormat('yyyy-MM-dd'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FormBuilderDropdown<String>(
                        name: 'payment_method',
                        decoration: InputDecoration(
                          labelText: 'Payment Method',
                          prefixIcon: _prefixIcon(GymIconName.card),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        items: const [
                          'Cash',
                          'Credit Card',
                          'Debit Card',
                          'Bank Transfer',
                          'Other',
                        ]
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(m),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Add items',
              children: [
                TextFormField(
                  key: ValueKey(selectedName),
                  initialValue: selectedName,
                  readOnly: true,
                  onTap: () => _openProductPicker(productProvider),
                  decoration: InputDecoration(
                    labelText: 'Select Product',
                    hintText: 'Tap to choose a product',
                    prefixIcon: _prefixIcon(GymIconName.box),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                    suffixIcon: const Padding(
                      padding: EdgeInsets.all(13),
                      child: GymIcon(
                        GymIconName.chevronRight,
                        size: 18,
                        color: AppColors.slate,
                      ),
                    ),
                    suffixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_selectedProductId == null) {
                          _showError('Select a product first.');
                          return;
                        }

                        final product = productProvider.products
                            .firstWhere(
                              (p) => p.product.productId == _selectedProductId!,
                            )
                            .product;

                        final qty = int.tryParse(_quantityController.text) ?? 1;

                        _addSaleItem(product, qty);

                        setState(() => _selectedProductId = null);
                        _quantityController.text = '1';
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                      ),
                      icon: const GymIcon(
                        GymIconName.bagPlus,
                        size: 18,
                        color: Colors.white,
                      ),
                      label: const Text('Add Item'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            GymFormSection(
              title: 'Order summary',
              children: [
                if (_currentSaleItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Your cart is empty',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyStyle(color: AppColors.slate),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _currentSaleItems.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final item = _currentSaleItems[index];
                      final prod = productProvider.products
                          .firstWhere(
                            (p) => p.product.productId == item.productId,
                          )
                          .product;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prod.productName,
                                    style: AppTheme.bodyStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.quantity} × ₱${item.unitPrice.toStringAsFixed(2)}',
                                    style: AppTheme.bodyStyle(
                                      fontSize: 12.5,
                                      color: AppColors.slate,
                                      tabular: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₱${(item.quantity * item.unitPrice).toStringAsFixed(2)}',
                              style: AppTheme.displayStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              onPressed: () => _removeSaleItem(index),
                              tooltip: 'Remove item',
                              icon: const GymIcon(
                                GymIconName.trash,
                                size: 18,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: AppTheme.bodyStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.obsidian,
                        ),
                      ),
                      Text(
                        '₱${_totalAmount.toStringAsFixed(2)}',
                        style: AppTheme.displayStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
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
                if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;

                if (_currentSaleItems.isEmpty) {
                  _showError('Please add at least one product.');
                  return;
                }

                final data = _formKey.currentState!.value;

                final saleId = isEditing
                    ? widget.detailedSale!.sale.saleId
                    : const Uuid().v4();

                final sale = Sale(
                  saleId: saleId,
                  customerId: data['customer_id'],
                  saleDate: data['sale_date'],
                  totalAmount: _totalAmount,
                  paymentMethod: data['payment_method'],
                );

                final items = _currentSaleItems
                    .map((i) => i.copyWith(saleId: saleId))
                    .toList();

                try {
                  final provider =
                      Provider.of<SaleProvider>(context, listen: false);

                  if (isEditing) {
                    await provider.updateSale(sale, items);
                  } else {
                    await provider.addSale(sale, items);
                  }

                  await productProvider.fetchProducts();

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sale saved successfully!'),
                        backgroundColor: AppColors.positive,
                      ),
                    );
                    Navigator.pop(context);
                  }
                } catch (e) {
                  _showError('Error: $e');
                }
              },
              child: Text(isEditing ? 'Update Sale' : 'Complete Sale'),
            ),
          ),
        ),
      ),
    );
  }
}
