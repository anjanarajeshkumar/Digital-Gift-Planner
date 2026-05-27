import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_gift_model.dart';
import '../../providers/data_provider.dart';
import '../../core/constants/app_colors.dart';

class GroupGiftScreen extends StatelessWidget {
  const GroupGiftScreen({super.key});

  void _showCreateDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Group Gift"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Gift Title"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: "Goal Amount (₹)"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty || amountController.text.isEmpty)
                return;

              final provider = Provider.of<DataProvider>(
                context,
                listen: false,
              );

              final newGift = GroupGift(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text,
                description: descController.text,
                goalAmount: double.tryParse(amountController.text) ?? 5000,
                collectedAmount: 0,
                creatorId: provider.currentUserId ?? 'unknown',
                contributors: [provider.currentUserId ?? 'unknown'],
                deadline: DateTime.now().add(const Duration(days: 30)),
              );

              await provider.createGroupGift(newGift);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Group Gift Created!")),
                );
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  void _showJoinDialog(BuildContext context) {
    final codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Join Group Gift"),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(
            labelText: "Gift Code (ID)",
            hintText: "Enter the code shared with you",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (codeController.text.trim().isEmpty) return;

              final provider = Provider.of<DataProvider>(
                context,
                listen: false,
              );

              final success = await provider.joinGroupGift(
                codeController.text.trim(),
              );

              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Joined group gift successfully!"),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Invalid code or you are already a member.",
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }

  void _showContributionSheet(BuildContext context, GroupGift gift) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _ContributionSheetContent(gift: gift),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // FIX: context.watch<DataProvider>() at the top of build() rebuilt the
    // entire screen on every DataProvider change (contacts, wishlist, activity
    // logs, etc.). Selector narrows rebuilds to only when groupGifts or
    // isLoading actually changes.
    return Selector<DataProvider, ({List<GroupGift> gifts, bool isLoading})>(
      selector: (_, p) => (gifts: p.groupGifts, isLoading: p.isLoading),
      builder: (context, state, _) {
        final gifts = state.gifts;
        final isLoading = state.isLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Group Gifting"),
            actions: [
              IconButton(
                icon: const Icon(Icons.group_add),
                tooltip: 'Join via Code',
                onPressed: () => _showJoinDialog(context),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showCreateDialog(context),
            icon: const Icon(Icons.add),
            label: const Text("New Group Gift"),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : gifts.isEmpty
              ? const Center(child: Text("No active group gifts."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: gifts.length,
                  itemBuilder: (context, index) {
                    final gift = gifts[index];
                    final progress = gift.goalAmount > 0
                        ? (gift.collectedAmount / gift.goalAmount).clamp(0.0, 1.0)
                        : 0.0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    gift.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "${(progress * 100).toStringAsFixed(0)}%",
                                    style: TextStyle(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              gift.description,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 16),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey[200],
                              color: AppColors.primary,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Raised: ₹${gift.collectedAmount.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "Goal: ₹${gift.goalAmount.toStringAsFixed(0)}",
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.people,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text("${gift.contributors.length} Contributors"),
                                const Spacer(),
                                TextButton(
                                  onPressed: () =>
                                      _showContributionSheet(context, gift),
                                  child: const Text("Contribute"),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Invite link copied!"),
                                      ),
                                    );
                                  },
                                  child: const Text("Invite"),
                                ),
                              ],
                            ),
                            if (gift.contributions.isNotEmpty) ...[
                              const Divider(height: 24),
                              const Text("Contributions:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 8),
                              ...gift.contributions.map((c) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("• ${c['userName'] ?? 'Anonymous'}", style: const TextStyle(color: Colors.black87)),
                                        Text("₹${(c['amount'] as num).toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                      ],
                                    ),
                                  )),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _ContributionSheetContent extends StatefulWidget {
  final GroupGift gift;
  const _ContributionSheetContent({required this.gift});

  @override
  State<_ContributionSheetContent> createState() =>
      _ContributionSheetContentState();
}

class _ContributionSheetContentState extends State<_ContributionSheetContent> {
  final _amountController = TextEditingController();
  bool _isProcessing = false;
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitContribution() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      setState(() => _errorText = 'Please enter an amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Enter a valid amount > 0');
      return;
    }

    setState(() {
      _errorText = null;
      _isProcessing = true;
    });

    try {
      final provider = Provider.of<DataProvider>(context, listen: false);

      // Simulate network context/processing delay
      await Future.delayed(const Duration(seconds: 1));

      await provider.addContribution(widget.gift.id, amount);

      if (mounted) {
        Navigator.pop(context); // Close sheet
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Successfully contributed ₹${amount.toStringAsFixed(0)}!",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = 'Failed to process. Try again.';
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Contribute to ${widget.gift.title}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            enabled: !_isProcessing,
            decoration: InputDecoration(
              labelText: "Contribution Amount (₹)",
              prefixIcon: const Icon(Icons.currency_rupee),
              border: const OutlineInputBorder(),
              errorText: _errorText,
            ),
            autofocus: true,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isProcessing ? null : _submitContribution,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: _isProcessing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text("Confirm Contribution"),
          ),
        ],
      ),
    );
  }
}
