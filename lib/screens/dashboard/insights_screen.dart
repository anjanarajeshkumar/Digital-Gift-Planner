import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/data_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics & Insights')),
      body: Consumer<DataProvider>(
        builder: (context, data, child) {
          if (data.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final totalSpent = data.calculatedTotalSpent;
          final totalBudget = data.totalBudget;

          // Process Data for Charts
          final categorySpending = _calculateCategorySpending(data);
          final monthlySpending = _calculateMonthlySpending(data);
          final topContacts = _calculateTopContacts(data);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overview Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        'Total Spent',
                        '₹${totalSpent.toStringAsFixed(0)}',
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        'Budget Used',
                        totalBudget > 0
                            ? '${(totalSpent / totalBudget * 100).toStringAsFixed(1)}%'
                            : '0%',
                        AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Category Spending (Pie Chart)
                _buildSectionTitle(context, 'Spending by Category'),
                const SizedBox(height: 16),
                if (categorySpending.isEmpty || totalSpent == 0)
                  const Center(child: Text("No spending data yet"))
                else
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: categorySpending.entries.map((e) {
                          return PieChartSectionData(
                            color: _getCategoryColor(e.key),
                            value: e.value,
                            title:
                                '${(e.value / totalSpent * 100).toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                if (categorySpending.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: categorySpending.keys.map((cat) {
                      return _buildLegendItem(_getCategoryColor(cat), cat);
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 24),

                // Monthly Spending (Bar Chart)
                _buildSectionTitle(context, 'Monthly Trend'),
                const SizedBox(height: 16),
                if (monthlySpending.isEmpty)
                  const Center(child: Text("No spending history"))
                else
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY:
                            monthlySpending.values.reduce(
                              (a, b) => a > b ? a : b,
                            ) *
                            1.2,
                        barTouchData: BarTouchData(enabled: true),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                final keys = monthlySpending.keys.toList();
                                if (index >= 0 && index < keys.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      keys[index],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: monthlySpending.entries
                            .toList()
                            .asMap()
                            .entries
                            .map((entry) {
                              return BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.value,
                                    color: AppColors.primary,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            })
                            .toList(),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Top Contacts
                _buildSectionTitle(context, 'Top Contacts'),
                const SizedBox(height: 8),
                if (topContacts.isEmpty)
                  const Text("No data available")
                else
                  ...topContacts.map(
                    (c) => ListTile(
                      leading: CircleAvatar(child: Text(c.key[0])),
                      title: Text(c.key),
                      trailing: Text(
                        '₹${c.value.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Map<String, double> _calculateCategorySpending(DataProvider data) {
    final map = <String, double>{};
    // Include all wishlist items that are purchased/gifted
    for (var item in data.wishlist) {
      if (item.status == 'purchased' || item.status == 'gifted') {
        final cat = item.category ?? 'Other';
        map[cat] = (map[cat] ?? 0) + item.price;
      }
    }
    // Also include events if we track spending directly there (which we do via amountSpent)
    // But DataProvider.getSpentByCategory uses events.
    // Let's use events for categories like Birthday/Anniversary/etc.
    // And wishlist items might be linked to events.
    // To avoid double counting, let's rely on Events for "Occasion Type" spending.
    // Wait, wishlist items HAVE categories like Electronics, Books etc.
    // The requirement says "Occasion type" (Birthday Budget etc.)
    // So let's use Events.
    map.clear();
    for (var event in data.events) {
      if (event.amountSpent > 0) {
        map[event.type] = (map[event.type] ?? 0) + event.amountSpent;
      }
    }
    return map;
  }

  Map<String, double> _calculateMonthlySpending(DataProvider data) {
    // Convert 'month/year' keys back to 'MMM' for display
    final raw = data.getMonthlySpending();
    final displayMap = <String, double>{};

    // Sort keys to ensure chronological order if needed, but the loop in provider did 5..0
    // We just need to map them.
    raw.forEach((key, value) {
      final parts = key.split('/');
      final date = DateTime(int.parse(parts[1]), int.parse(parts[0]));
      final displayKey = DateFormat('MMM').format(date);
      displayMap[displayKey] = value;
    });
    return displayMap;
  }

  List<MapEntry<String, double>> _calculateTopContacts(DataProvider data) {
    final map = <String, double>{};
    for (var event in data.events) {
      if (event.amountSpent > 0) {
        // Find contact name
        try {
          final contact = data.contacts.firstWhere(
            (c) => c.id == event.contactId,
          );
          map[contact.name] = (map[contact.name] ?? 0) + event.amountSpent;
        } catch (e) {
          // ignore
        }
      }
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).toList();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Birthday':
        return Colors.purple;
      case 'Anniversary':
        return Colors.pink;
      case 'Festival':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}
