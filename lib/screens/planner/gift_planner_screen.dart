import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../models/gift_model.dart';
import '../../models/wishlist_item_model.dart';
import '../../models/contact_model.dart'; // import contact model
import '../../services/recommendation_service.dart';
import '../../core/utils/ui_utils.dart';

import '../../models/event_model.dart';
import 'package:provider/provider.dart';
import '../../providers/data_provider.dart';

class GiftPlannerScreen extends StatefulWidget {
  final Event? event;
  final Contact? contact; // Added contact parameter

  const GiftPlannerScreen({super.key, this.event, this.contact});

  @override
  State<GiftPlannerScreen> createState() => _GiftPlannerScreenState();
}

class _GiftPlannerScreenState extends State<GiftPlannerScreen> {
  final _recommendationService = RecommendationService();
  final _ageController = TextEditingController();

  // Requirements: Dropdowns for Relationship & Budget
  String? _selectedRelationship;
  final List<String> _relationships = [
    'Mom',
    'Dad',
    'Partner',
    'Sibling',
    'Friend',
    'Colleague',
    'Other',
  ];

  String? _selectedBudgetRange;
  final List<String> _budgetRanges = [
    '₹0-₹500',
    '₹500-₹1000',
    '₹1000-₹3000',
    '₹3000-₹5000',
    '₹5000+',
  ];

  // Requirements: Multi-select for Interests
  final List<String> _availableInterests = [
    'Cooking',
    'Music',
    'Fitness',
    'Reading',
    'Tech',
    'Fashion',
    'Art',
    'Travel',
    'Wellness',
    'Decor',
    'Decor',
    'Art',
    'Eco-Friendly',
  ];
  final List<String> _selectedInterests = [];

  List<Gift> _recommendations = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _prefillData();
  }

  void _prefillData() {
    Contact? contactToUse = widget.contact;

    if (contactToUse == null && widget.event != null) {
      final dataProvider = context.read<DataProvider>();
      try {
        contactToUse = dataProvider.contacts.firstWhere(
          (c) => c.id == widget.event!.contactId,
        );
      } catch (e) {
        // Contact might have been deleted
      }
    }

    if (contactToUse != null) {
      // Use addPostFrameCallback to ensure state is ready if needed,
      // though setState in initState is generally safe for sync updates,
      // but good practice if relying on context.
      // Since we have the data directly now, we can just set it.

      // Calculate approximate age if DOB is available
      String ageStr = '';
      if (contactToUse.dob.year != 1900) {
        // Assuming 1900 is default/null-ish
        final age = DateTime.now().year - contactToUse.dob.year;
        ageStr = age.toString();
      } else {
        ageStr = contactToUse.age.toString();
      }

      _ageController.text = ageStr;

      if (_relationships.contains(contactToUse.relationship)) {
        _selectedRelationship = contactToUse.relationship;
      } else {
        // Handle custom relationships or map them
        _selectedRelationship = 'Other';
      }

      _selectedInterests.clear();
      _selectedInterests.addAll(
        contactToUse.interests.where((i) => _availableInterests.contains(i)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.transparent, // Inherits gradient/color from MainScreen if any
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildPlannerForm(),
            const SizedBox(height: 24),
            if (_isLoading)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    "Asking AI for perfect gift ideas...",
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            else if (_recommendations.isNotEmpty)
              _buildResultsList()
            else if (_hasSearched)
              const Center(
                child: Text(
                  'No suggestions found matching strictly to your criteria. Try broadening your budget or interests.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              )
            else
              const Center(
                child: Text('Enter details to find the perfect gift!'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannerForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Refine Your Search",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),

            // Age Input
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Person\'s Age',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.cake),
              ),
            ),
            const SizedBox(height: 16),

            // Relationship Dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedRelationship,
              items: _relationships.map((String rel) {
                return DropdownMenuItem<String>(value: rel, child: Text(rel));
              }).toList(),
              onChanged: (val) => setState(() => _selectedRelationship = val),
              decoration: const InputDecoration(
                labelText: 'Relationship',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.people),
              ),
            ),
            const SizedBox(height: 16),

            // Interests Multi-select
            const Text(
              "Interests (Select multiple):",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _availableInterests.map((interest) {
                return FilterChip(
                  label: Text(interest),
                  selected: _selectedInterests.contains(interest),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _selectedInterests.add(interest);
                      } else {
                        _selectedInterests.remove(interest);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Budget Range Dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedBudgetRange,
              items: _budgetRanges.map((String range) {
                return DropdownMenuItem<String>(
                  value: range,
                  child: Text(range),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedBudgetRange = val),
              decoration: const InputDecoration(
                labelText: 'Budget Range',
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.attach_money,
                ), // Currency is usually handled by text
              ),
            ),
            const SizedBox(height: 24),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Find Perfect Gift'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _getRecommendations,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "AI Recommendations",
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._recommendations.map(
          (gift) => Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: gift.imageUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              gift.imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.error),
                            ),
                          )
                        : CircleAvatar(
                            backgroundColor: Colors.purple.shade50,
                            radius: 25,
                            child: Icon(
                              _getIconForCategory(gift.category),
                              color: Colors.purple,
                            ),
                          ),
                    title: Text(
                      gift.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          "Category: ${gift.category}",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Text(
                          "Price: ${gift.priceRange}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Why: ${gift.reason}",
                      style: TextStyle(
                        color: Colors.blue.shade900,
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text("Buy on Amazon"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _launchAmazonUrl(gift.amazonUrl),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      icon: const Icon(Icons.share),
                      label: const Text("Share Idea"),
                      onPressed: () => _shareGift(gift),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.favorite_border),
                      label: const Text("Add to Wishlist"),
                      onPressed: () => _addToWishlist(gift),
                    ),
                  ),
                  if (widget.event != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text("Save to Event"),
                        onPressed: () => _saveGiftToEvent(gift),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _shareGift(Gift gift) {
    // ignore: deprecated_member_use
    Share.share(
      'Check out this gift idea: ${gift.name}\n\nPrice: ${gift.priceRange}\nWhy: ${gift.reason}\n\nLink: ${gift.amazonUrl ?? "Search on Amazon"}',
      subject: 'Gift Idea: ${gift.name}',
    );
  }

  void _launchAmazonUrl(String? url) async {
    if (url != null) {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          UIUtils.showSnackBar(
            context,
            'Could not launch Amazon URL',
            isError: true,
          );
        }
      }
    }
  }

  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Icons.devices;
      case 'books':
        return Icons.menu_book;
      case 'wellness':
        return Icons.spa;
      case 'fitness':
        return Icons.fitness_center;
      case 'food':
        return Icons.restaurant;
      case 'travel':
        return Icons.flight;
      case 'fashion':
        return Icons.checkroom;
      case 'decor':
        return Icons.home;
      case 'art':
        return Icons.palette;
      default:
        return Icons.card_giftcard;
    }
  }

  Future<void> _getRecommendations() async {
    // Validation
    if (_ageController.text.isEmpty ||
        _selectedRelationship == null ||
        _selectedBudgetRange == null) {
      UIUtils.showSnackBar(
        context,
        'Please fill in Age, Relationship and Budget.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _recommendations = [];
    });

    final int age = int.tryParse(_ageController.text) ?? 25;

    // Parse Budget
    // Format: ₹500-₹1000 or ₹5000+
    double minBudget = 0;
    double maxBudget = 100000;

    String cleanRange = _selectedBudgetRange!.replaceAll('₹', '').trim();
    if (cleanRange.contains('+')) {
      minBudget = double.parse(cleanRange.replaceAll('+', ''));
    } else {
      final parts = cleanRange.split('-');
      if (parts.length == 2) {
        minBudget = double.parse(parts[0]);
        maxBudget = double.parse(parts[1]);
      }
    }

    try {
      final result = await _recommendationService.getRecommendations(
        age: age,
        relationship: _selectedRelationship!,
        interests: _selectedInterests,
        minBudget: minBudget,
        maxBudget: maxBudget,
      );

      if (mounted) {
        setState(() {
          _recommendations = result.gifts;
          _isLoading = false;
        });

        if (result.error != null) {
          UIUtils.showSnackBar(context, result.error!, isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UIUtils.showErrorDialog(context, 'Recommendation Error', e.toString());
      }
    }
  }

  Future<void> _addToWishlist(Gift gift) async {
    final wishlistItem = WishListItem(
      id: const Uuid().v4(),
      name: gift.name,
      price: gift.price,
      amazonUrl: gift.amazonUrl,
      category: gift.category,
      addedDate: DateTime.now(),
      status: 'wishlisted',
      contactId: widget.event?.contactId,
      eventId: widget.event?.id,
    );

    try {
      await context.read<DataProvider>().addToWishList(wishlistItem);
      if (mounted) {
        UIUtils.showSnackBar(context, 'Added to Wishlist!');
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showSnackBar(
          context,
          'Failed to add to wishlist',
          isError: true,
        );
      }
    }
  }

  Future<void> _saveGiftToEvent(Gift gift) async {
    if (widget.event == null) return;

    final updatedEvent = Event(
      id: widget.event!.id,
      contactId: widget.event!.contactId,
      title: widget.event!.title,
      date: widget.event!.date,
      type: widget.event!.type,
      budget: widget.event!.budget,
      amountSpent: gift.priceRange.contains('-')
          ? double.tryParse(
                  gift.priceRange
                      .split('-')[0]
                      .replaceAll(RegExp(r'[^0-9.]'), ''),
                ) ??
                0.0
          : double.tryParse(
                  gift.priceRange.replaceAll(RegExp(r'[^0-9.]'), ''),
                ) ??
                0.0, // Rough estimate from range
      selectedGift: gift,
    );

    try {
      await Provider.of<DataProvider>(
        context,
        listen: false,
      ).updateEvent(updatedEvent);
      if (mounted) {
        UIUtils.showSnackBar(context, 'Gift saved to ${widget.event!.title}!');
        Navigator.pop(context); // Return to previous screen
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showSnackBar(context, 'Failed to save gift', isError: true);
      }
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }
}
