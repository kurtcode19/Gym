import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/product.dart';
import 'package:gym/providers/product_category_provider.dart';
import 'package:gym/providers/product_provider.dart';
import 'package:gym/screens/add_product_screen.dart';
import 'package:gym/screens/product_categories_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_ui.dart';

class ProductsScreen extends StatefulWidget {
  final String? initialCategoryId;

  const ProductsScreen({super.key, this.initialCategoryId});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshData());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshData() {
    Provider.of<ProductCategoryProvider>(context, listen: false)
        .fetchProductCategories();
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    if (_selectedCategoryId != null) {
      productProvider.filterProductsByCategory(_selectedCategoryId!);
    } else {
      productProvider.fetchProducts();
    }
  }

  void _onCategorySelected(String? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (categoryId == null) {
      provider.fetchProducts();
    } else {
      provider.filterProductsByCategory(categoryId);
    }
  }

  GymStatusBadge _statusBadge(String? status) {
    final label = status ?? 'Unknown';
    switch (label.toLowerCase()) {
      case 'available':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.positive,
          background: AppColors.positiveSoft,
        );
      case 'out of stock':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.danger,
          background: AppColors.dangerSoft,
        );
      default:
        return GymStatusBadge(
          label: label,
          foreground: AppColors.slate,
          background: AppColors.surfaceMuted,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<ProductCategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: 'Manage categories',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductCategoriesScreen(),
                ),
              );
              if (context.mounted) {
                Provider.of<ProductCategoryProvider>(context, listen: false)
                    .fetchProductCategories();
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                GymSearchBar(
                  controller: _searchController,
                  hintText: 'Search products...',
                  onChanged: (q) {
                    Provider.of<ProductProvider>(context, listen: false)
                        .searchProducts(q, categoryId: _selectedCategoryId);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _categoryChip('All', null),
                      ...categoryProvider.categories.map(
                        (cat) => _categoryChip(cat.categoryName, cat.categoryId),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (_, provider, __) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.products.isEmpty) {
                  return GymEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No products found',
                    message:
                        'Add supplements, drinks, or gear to track stock and sell at the desk.',
                    actionLabel: 'Add product',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddProductScreen(
                          initialCategoryId: _selectedCategoryId,
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () async => _refreshData(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: provider.products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) =>
                        _productCard(context, provider, provider.products[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('New product'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  AddProductScreen(initialCategoryId: _selectedCategoryId),
            ),
          );
        },
      ),
    );
  }

  Widget _categoryChip(String label, String? id) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: AppColors.obsidian,
        backgroundColor: AppColors.surface,
        labelStyle: AppTheme.bodyStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : AppColors.obsidian,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.obsidian : AppColors.border,
        ),
        onSelected: (_) => _onCategorySelected(id),
      ),
    );
  }

  Widget _productCard(
    BuildContext context,
    ProductProvider provider,
    DetailedProduct detailed,
  ) {
    final p = detailed.product;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddProductScreen(product: p)),
        );
      },
      child: Row(
        children: [
          GymAvatar(name: p.productName, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_selectedCategoryId == null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detailed.categoryName ?? 'Uncategorized',
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    _statusBadge(p.status),
                    const SizedBox(width: 8),
                    Text(
                      'Stock: ${p.stockQuantity}',
                      style: AppTheme.bodyStyle(
                        fontSize: 12,
                        color: AppColors.slate,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currency.format(p.unitPrice),
                style: AppTheme.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  tabular: true,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _confirmDelete(context, provider, p),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ProductProvider provider,
    Product product,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          'Delete "${product.productName}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              provider.deleteProduct(product.productId);
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.productName} deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
