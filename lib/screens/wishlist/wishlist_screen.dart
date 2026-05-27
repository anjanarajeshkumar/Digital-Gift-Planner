import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../providers/data_provider.dart';
import '../../models/wishlist_item_model.dart';
import '../../core/utils/ui_utils.dart';

class WishListScreen extends StatefulWidget {
  const WishListScreen({super.key});

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {
  String _selectedFilter = 'All'; // 'All', 'Wishlisted', 'Purchased', 'Gifted'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<DataProvider>(
        builder: (context, data, child) {
          if (data.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final allItems = data.wishlist;

          final filteredItems = _selectedFilter == 'All'
              ? allItems
              : allItems.where((item) {
                  if (_selectedFilter == 'Wishlisted') {
                    return item.status == WishListItem.statusWishlisted ||
                        item.status == WishListItem.statusPlanned;
                  } else if (_selectedFilter == 'Purchased') {
                    return item.status == WishListItem.statusPurchased;
                  } else if (_selectedFilter == 'Gifted') {
                    return item.status == WishListItem.statusGifted;
                  }
                  return true;
                }).toList();

          return Column(
            children: [
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Wishlisted'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Purchased'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Gifted'),
                  ],
                ),
              ),

              Expanded(
                child: filteredItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.filter_list_off,
                              size: 64,
                              color: Colors.purple.shade200,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'All'
                                  ? 'Your wish list is empty.'
                                  : 'No items in $_selectedFilter.',
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getStatusColor(
                                  item.status,
                                ).withValues(alpha: 0.2),
                                child: Icon(
                                  _getStatusIcon(item.status),
                                  color: _getStatusColor(item.status),
                                ),
                              ),
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration:
                                      (item.status ==
                                              WishListItem.statusPurchased ||
                                          item.status ==
                                              WishListItem.statusGifted)
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                "₹${item.price.toStringAsFixed(0)} • ${item.category ?? 'General'}\nStatus: ${item.status.toUpperCase()}",
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Status Dropdown
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.edit_attributes),
                                    onSelected: (newStatus) async {
                                      final success = await context
                                          .read<DataProvider>()
                                          .updateWishListStatus(
                                            item.id,
                                            newStatus,
                                          );
                                      if (!success && context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Mark as 'Purchased' before 'Gifted'",
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: WishListItem.statusWishlisted,
                                        child: Text('Wishlist'),
                                      ),
                                      const PopupMenuItem(
                                        value: WishListItem.statusPlanned,
                                        child: Text('Planned'),
                                      ),
                                      const PopupMenuItem(
                                        value: WishListItem.statusPurchased,
                                        child: Text('Purchased'),
                                      ),
                                      const PopupMenuItem(
                                        value: WishListItem.statusGifted,
                                        child: Text('Gifted'),
                                      ),
                                    ],
                                  ),
                                  if (item.amazonUrl != null &&
                                      item.amazonUrl!.isNotEmpty)
                                    IconButton(
                                      icon: const Icon(
                                        Icons.open_in_new,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () =>
                                          _launchUrl(context, item.amazonUrl!),
                                      tooltip: 'Open Link',
                                    ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      final shouldDelete = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Delete Item?'),
                                          content: Text(
                                            'Remove "${item.name}" from your wishlist?',
                                          ),
                                          actions: [
                                            TextButton(
                                              child: const Text('Cancel'),
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                            ),
                                            TextButton(
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                              onPressed: () =>
                                                  Navigator.pop(ctx, true),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (shouldDelete == true &&
                                          context.mounted) {
                                        try {
                                          await context
                                              .read<DataProvider>()
                                              .removeFromWishList(item.id);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text('Item removed'),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          // Handle error
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == label,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _selectedFilter = label;
          });
        }
      },
      selectedColor: Colors.purple.shade100,
      checkmarkColor: Colors.purple,
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case WishListItem.statusPurchased:
        return Colors.green;
      case WishListItem.statusGifted:
        return Colors.grey;
      case WishListItem.statusPlanned:
        return Colors.blue;
      default:
        return Colors.purple;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case WishListItem.statusPurchased:
        return Icons.check_circle;
      case WishListItem.statusGifted:
        return Icons.card_giftcard;
      case WishListItem.statusPlanned:
        return Icons.schedule;
      default:
        return Icons.favorite;
    }
  }

  void _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        UIUtils.showSnackBar(context, 'Could not launch URL', isError: true);
      }
    }
  }

  void _showAddDialog(BuildContext context) {
    // ... existing dialog code with updated context usage ...
    // Since we are inside a State, we can use 'context' directly or pass it.
    // Copying the existing _showAddDialog implementation but ensuring it works in State.
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final urlController = TextEditingController();
    String category = 'General';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add to Wishlist'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Item Name'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price (Approx)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'Link (Optional)',
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: ['General', 'Tech', 'Books', 'Fashion', 'Home']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    setState(() {
                      category = v!;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    priceController.text.isEmpty) {
                  return;
                }
                final item = WishListItem(
                  id: const Uuid().v4(),
                  name: nameController.text,
                  price: double.tryParse(priceController.text) ?? 0.0,
                  amazonUrl: urlController.text.isEmpty
                      ? null
                      : urlController.text,
                  category: category,
                  addedDate: DateTime.now(),
                  // Default status is wishlisted
                );

                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await context.read<DataProvider>().addToWishList(item);
                  if (navigator.mounted) {
                    navigator.pop();
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Item added')),
                    );
                  }
                } catch (e) {
                  // handle error
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
