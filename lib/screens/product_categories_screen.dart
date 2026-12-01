import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/product_category.dart';
import 'package:gym/providers/product_category_provider.dart';
import 'package:gym/screens/add_product_category_screen.dart';
import 'package:gym/screens/products_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class ProductCategoriesScreen extends StatelessWidget {
  const ProductCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product categories')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search categories...',
              onChanged: (query) {
                Provider.of<ProductCategoryProvider>(context, listen: false)
                    .searchProductCategories(query);
              },
            ),
          ),
          Expanded(
            child: Consumer<ProductCategoryProvider>(
              builder: (context, categoryProvider, _) {
                if (categoryProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (categoryProvider.categories.isEmpty) {
                  return GymEmptyState(
                    gymIcon: GymIconName.box,
                    title: 'No categories yet',
                    message:
                        'Group your retail items into categories like Supplements, Drinks, or Apparel.',
                    actionLabel: 'New category',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddProductCategoryScreen(),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                  itemCount: categoryProvider.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final category = categoryProvider.categories[index];
                    final isActive =
                        (category.status ?? '').toLowerCase() == 'active';

                    return GymCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductsScreen(
                              initialCategoryId: category.categoryId,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          GymIcon(
                            GymIconName.layers,
                            color: isActive
                                ? AppColors.obsidian
                                : AppColors.slateLight,
                            size: 20,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.categoryName,
                                  style: AppTheme.bodyStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (category.description != null &&
                                    category.description!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    category.description!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.bodyStyle(
                                      fontSize: 13,
                                      color: AppColors.slate,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                GymStatusBadge.forStatus(
                                    category.status ?? 'Active'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const GymIcon(
                              GymIconName.edit,
                              size: 18,
                              color: AppColors.slate,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddProductCategoryScreen(
                                      category: category),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const GymIcon(
                              GymIconName.trash,
                              size: 18,
                              color: AppColors.danger,
                            ),
                            onPressed: () => _confirmDelete(
                                context, categoryProvider, category),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AddProductCategoryScreen()),
          );
        },
        label: const Text('New category'),
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ProductCategoryProvider categoryProvider,
    ProductCategory category,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Delete "${category.categoryName}"? Products in this category will be set to Uncategorized.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              categoryProvider.deleteProductCategory(category.categoryId);
              Navigator.of(dialogCtx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${category.categoryName} deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
