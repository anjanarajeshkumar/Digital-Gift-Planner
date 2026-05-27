import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/ui_utils.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _budgetController = TextEditingController();
  final _reminderController = TextEditingController();
  final Map<String, TextEditingController> _categoryBudgetControllers = {};
  final List<String> _budgetCategories = [
    'Birthday',
    'Anniversary',
    'Festival',
    'Other',
  ];
  DateTime? _dob;
  String _currency = 'INR';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    for (var category in _budgetCategories) {
      _categoryBudgetControllers[category] = TextEditingController();
    }
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _reminderController.dispose();
    for (var controller in _categoryBudgetControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadData() {
    // Fetch latest data (loadData is called in main, but good to ensure)
    // Actually, we can just read from provider since it should be loaded.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dataProvider = context.read<DataProvider>();
      final user = dataProvider.userProfile;

      if (user != null) {
        setState(() {
          _nameController.text = user.fullName ?? '';
          _dob = user.dob;
          _currency = user.currency;
          _budgetController.text = user.totalBudget.toString();
          _reminderController.text = user.reminderDays.join(', ');
          for (var category in _budgetCategories) {
            _categoryBudgetControllers[category]?.text =
                (user.categoryBudgets[category] ?? 0.0).toString();
          }
        });
      } else {
        // Fallback to basic auth info if needed, or wait for load
        // If totalBudget is 0 but we want to show it, handled above.
        _budgetController.text = dataProvider.totalBudget.toString();
        _reminderController.text = '7, 3'; // Default
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // We need to access the user data.
    // Since DataProvider is the one interacting with Firestore for profile,
    // let's consume DataProvider and assume it will eventually hold the User object.
    // But for now, I'll implement the UI structure.

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.account_circle, size: 80, color: Colors.purple),
              const SizedBox(height: 16),

              // Read-only Email
              Consumer<AuthProvider>(
                builder: (context, auth, _) => Text(
                  auth.user?.email ?? '',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 24),

              // Full Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 16),

              // DOB
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _dob ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) setState(() => _dob = date);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date of Birth'),
                  child: Text(
                    _dob == null
                        ? 'Select Date'
                        : DateFormat('yyyy-MM-dd').format(_dob!),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Currency
              DropdownButtonFormField<String>(
                key: ValueKey(_currency),
                initialValue: _currency,
                items: ['INR', 'USD', 'EUR', 'GBP']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => _currency = val!),
                decoration: const InputDecoration(labelText: 'Currency'),
              ),
              const SizedBox(height: 16),

              // Budget
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Monthly Budget'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Category Budgets
              const Divider(),
              Text(
                'Category Budgets',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ..._budgetCategories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: TextFormField(
                    controller: _categoryBudgetControllers[category],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '$category Budget',
                      prefixText: '$_currency ',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                );
              }),
              const Divider(),
              const SizedBox(height: 16),

              // Reminder Preferences
              TextFormField(
                controller: _reminderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reminder Days (comma separated)',
                  helperText: 'E.g. 7, 3, 1 (Days before event)',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  // Simple validation
                  try {
                    final parts = v
                        .split(',')
                        .map((e) => int.parse(e.trim()))
                        .toList();
                    if (parts.any((d) => d < 0)) return 'Days must be positive';
                  } catch (e) {
                    return 'Enter valid numbers separated by comma';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _saveProfile(),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Profile'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _isLoading ? null : () => _confirmLogout(),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      context.read<AuthProvider>().logout();
      // Navigator pop might not be needed if AuthWrapper handles it, but ProfileScreen is pushed on top.
      // We should pop to root or let main.dart rebuild.
      // Actually, since we are using AuthWrapper in main.dart, logging out updates the state
      // and finding the AuthWrapper will switch to LoginScreen.
      // However, ProfileScreen is likely on top of MainScreen in the stack.
      // So we should pop everything until we are back at the root which will be replaced by LoginScreen.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final dataProvider = context.read<DataProvider>();

      final reminderDays = _reminderController.text
          .split(',')
          .map((e) => int.parse(e.trim()))
          .toList();

      await dataProvider.updateUserProfile(
        fullName: _nameController.text,
        dob: _dob,
        currency: _currency,
        budget: double.tryParse(_budgetController.text) ?? 0.0,
        reminderDays: reminderDays,
        categoryBudgets: _categoryBudgetControllers.map(
          (key, value) => MapEntry(key, double.tryParse(value.text) ?? 0.0),
        ),
      );

      if (mounted) {
        UIUtils.showSnackBar(context, 'Profile Updated!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showSnackBar(context, 'Failed to update: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
