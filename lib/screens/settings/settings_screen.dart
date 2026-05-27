import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/data_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final themeMode = dataProvider.themeMode;
    final currency = dataProvider.userProfile?.currency ?? 'INR';

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader("Appearance"),
          _buildThemeSelector(context, dataProvider, themeMode),
          const SizedBox(height: 24),
          _buildSectionHeader("Preferences"),
          _buildCurrencySelector(context, dataProvider, currency),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildThemeSelector(
    BuildContext context,
    DataProvider dataProvider,
    String currentTheme,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Column(
        children: [
          _buildRadioTile(
            title: "System Default",
            value: "system",
            groupValue: currentTheme,
            onChanged: (val) => _updateTheme(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "Light Mode",
            value: "light",
            groupValue: currentTheme,
            onChanged: (val) => _updateTheme(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "Dark Mode",
            value: "dark",
            groupValue: currentTheme,
            onChanged: (val) => _updateTheme(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "Festive (Gold/Red)",
            value: "festive",
            groupValue: currentTheme,
            onChanged: (val) => _updateTheme(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "Corporate (Blue/Grey)",
            value: "corporate",
            groupValue: currentTheme,
            onChanged: (val) => _updateTheme(dataProvider, val),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencySelector(
    BuildContext context,
    DataProvider dataProvider,
    String currentCurrency,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Column(
        children: [
          _buildRadioTile(
            title: "Indian Rupee (INR)",
            value: "INR",
            groupValue: currentCurrency,
            onChanged: (val) => _updateCurrency(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "US Dollar (USD)",
            value: "USD",
            groupValue: currentCurrency,
            onChanged: (val) => _updateCurrency(dataProvider, val),
          ),
          const Divider(height: 1),
          _buildRadioTile(
            title: "Euro (EUR)",
            value: "EUR",
            groupValue: currentCurrency,
            onChanged: (val) => _updateCurrency(dataProvider, val),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String value,
    required String groupValue,
    required Function(String?) onChanged,
  }) {
    return RadioListTile<String>(
      title: Text(title),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      activeColor: Theme.of(context).primaryColor,
    );
  }

  Future<void> _updateTheme(DataProvider provider, String? theme) async {
    if (theme != null) {
      await provider.updateUserProfile(themeMode: theme);
    }
  }

  Future<void> _updateCurrency(DataProvider provider, String? currency) async {
    if (currency != null) {
      await provider.updateUserProfile(currency: currency);
    }
  }
}
