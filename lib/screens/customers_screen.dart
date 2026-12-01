import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/customer.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/screens/add_customer_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_ui.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: GymSearchBar(
              hintText: 'Search by name, email, or phone...',
              onChanged: (query) {
                Provider.of<CustomerProvider>(context, listen: false)
                    .searchCustomers(query);
              },
            ),
          ),
          Consumer<CustomerProvider>(
            builder: (context, customerProvider, _) {
              if (customerProvider.customers.isEmpty) {
                return const SizedBox.shrink();
              }
              final count = customerProvider.customers.length;
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Row(
                  children: [
                    Text(
                      '$count ${count == 1 ? 'customer' : 'customers'}',
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: Consumer<CustomerProvider>(
              builder: (context, customerProvider, _) {
                if (customerProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (customerProvider.customers.isEmpty) {
                  return GymEmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'No customers yet',
                    message:
                        'Add your first customer to start assigning memberships and check-ins.',
                    actionLabel: 'Add customer',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddCustomerScreen(),
                        ),
                      );
                    },
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => customerProvider.fetchCustomers(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: customerProvider.customers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final customer = customerProvider.customers[index];
                      return _buildCustomerCard(
                          customer, customerProvider, context);
                    },
                  ),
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
            MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add customer'),
      ),
    );
  }

  Widget _buildCustomerCard(
    Customer customer,
    CustomerProvider customerProvider,
    BuildContext context,
  ) {
    final fullName = '${customer.firstName} ${customer.lastName}';

    return GymCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddCustomerScreen(customer: customer),
          ),
        );
      },
      child: Row(
        children: [
          GymAvatar(name: fullName, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.obsidian,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customer.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 13,
                    color: AppColors.slate,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Joined ${_formatDate(customer.dateJoined)}',
                      style: AppTheme.bodyStyle(
                        fontSize: 12,
                        color: AppColors.slateLight,
                      ),
                    ),
                    if (customer.phoneNumber != null &&
                        customer.phoneNumber!.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          customer.phoneNumber!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.bodyStyle(
                            fontSize: 12,
                            color: AppColors.slate,
                            tabular: true,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.slate),
            onSelected: (value) {
              if (value == 'edit') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddCustomerScreen(customer: customer),
                  ),
                );
              } else if (value == 'delete') {
                _confirmDelete(context, customerProvider, customer);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        color: AppColors.danger, size: 18),
                    SizedBox(width: 10),
                    Text('Delete', style: TextStyle(color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'today';
    if (difference.inDays == 1) return 'yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    return DateFormat('MMM d, yyyy').format(date);
  }

  void _confirmDelete(
    BuildContext context,
    CustomerProvider customerProvider,
    Customer customer,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete customer?'),
          content: Text(
            'Delete ${customer.firstName} ${customer.lastName} and any associated memberships? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                customerProvider.deleteCustomer(customer.customerId);
                Navigator.of(dialogContext).pop();
                if (context.mounted) {
                  await AppRefresher.refreshAll(context);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${customer.firstName} deleted.'),
                    ),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
