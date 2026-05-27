import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/data_provider.dart';
import '../../providers/auth_provider.dart';
import '../contacts/add_contact_screen.dart';
import '../planner/gift_planner_screen.dart';
import '../history/activity_log_screen.dart';
import '../engagement/quiz_screen.dart';
import '../engagement/group_gift_screen.dart';
import '../corporate/team_screen.dart';
import '../corporate/corporate_dashboard_screen.dart';
import 'insights_screen.dart';

// FIX: DashboardTab now only guards against isLoading, delegating the real
// body to _DashboardBody. _DashboardBody uses its own Consumer so it only
// rebuilds when data it actually uses changes, not on every notifyListeners().
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, data, _) {
        if (data.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return const _DashboardBody();
      },
    );
  }
}

/// Extracted as a separate const widget so Flutter can skip rebuilding it when
/// the parent Consumer fires but the data hasn't changed.
class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final auth = context.watch<AuthProvider>();

    // Prepare events
    final upcomingEvents = data.events
        .where((e) => e.date.isAfter(DateTime.now()))
        .take(3)
        .toList();

    // Prepare Pie Chart Data
    final totalBudget = data.totalBudget;
    final totalSpent = data.calculatedTotalSpent;
    final totalPlanned = data.calculatedTotalPlanned;
    final groupGiftsSpent = data.calculatedGroupGiftSpent;
    final remaining = data.remainingBudget;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome / Points header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome, ${auth.user?.username ?? 'User'}!",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      "${data.userProfile?.rewardPoints ?? 0} Points",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade900,
                      ),
                    ),
                    if (data.userProfile?.badges.isNotEmpty ?? false) ...[
                      const SizedBox(width: 8),
                      const Text("|", style: TextStyle(color: Colors.grey)),
                      const SizedBox(width: 8),
                      const Icon(Icons.workspace_premium, color: Colors.purple, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        data.userProfile!.badges.last,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Quick Actions'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionButton(
                context, Icons.person_add, 'Add Contact',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddContactScreen())),
              ),
              _buildQuickActionButton(
                context, Icons.card_giftcard, 'Plan Gift',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GiftPlannerScreen())),
              ),
              _buildQuickActionButton(
                context, Icons.people_alt, 'Group Gift',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupGiftScreen())),
              ),
              _buildQuickActionButton(
                context, Icons.quiz, 'Play Quiz',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen())),
              ),
              _buildQuickActionButton(
                context, Icons.history, 'History',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityLogScreen())),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionButton(
                context, Icons.emoji_events, 'Team Challenge',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamScreen())),
              ),
              _buildQuickActionButton(
                context, Icons.business_center, 'HR Mode',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CorporateDashboardScreen())),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Upcoming Events'),
          const SizedBox(height: 8),
          if (upcomingEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("No upcoming events"),
              ),
            ),
          ...upcomingEvents.map(
            (e) => _buildEventCard(
              context,
              e.title,
              DateFormat('MMM dd').format(e.date),
              Colors.purpleAccent,
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Budget Summary'),
          const SizedBox(height: 8),
          if (totalBudget > 0)
            AspectRatio(
              aspectRatio: 1.5,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      color: AppColors.primary,
                      value: totalSpent < 0 ? 0 : totalSpent,
                      title: '${(totalSpent > 0 ? (totalSpent / totalBudget * 100) : 0).toStringAsFixed(0)}%',
                      radius: 50,
                      titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    if (totalPlanned > 0)
                      PieChartSectionData(
                        color: AppColors.warning,
                        value: totalPlanned,
                        title: '${(totalPlanned / totalBudget * 100).toStringAsFixed(0)}%',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    if (groupGiftsSpent > 0)
                      PieChartSectionData(
                        color: Colors.deepPurpleAccent,
                        value: groupGiftsSpent,
                        title: '${(groupGiftsSpent / totalBudget * 100).toStringAsFixed(0)}%',
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    PieChartSectionData(
                      color: AppColors.secondary,
                      value: remaining > 0 ? remaining : 0.001,
                      title: '${(remaining > 0 ? (remaining / totalBudget * 100) : 0).toStringAsFixed(0)}%',
                      radius: 50,
                      titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("No budget data set"),
              ),
            ),

          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InsightsScreen()),
              ),
              icon: const Icon(Icons.analytics),
              label: const Text("View Detailed Insights"),
            ),
          ),

          if (totalBudget > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(AppColors.primary, 'Spent'),
                const SizedBox(width: 8),
                _buildLegendItem(AppColors.warning, 'Planned'),
                const SizedBox(width: 8),
                _buildLegendItem(Colors.deepPurpleAccent, 'Group Gifts'),
                const SizedBox(width: 8),
                _buildLegendItem(AppColors.secondary, 'Remaining'),
              ],
            ),

          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Reminders'),
          const SizedBox(height: 8),
          ...upcomingEvents
              .where((e) {
                final days = e.date.difference(DateTime.now()).inDays;
                return days <= 7 && days >= 0;
              })
              .map(
                (e) => _buildReminderTile(
                  context,
                  'Upcoming: ${e.title} is in ${e.date.difference(DateTime.now()).inDays + 1} days!',
                ),
              ),
          if (upcomingEvents
              .where((e) {
                final days = e.date.difference(DateTime.now()).inDays;
                return days <= 7 && days >= 0;
              })
              .isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("No immediate reminders"),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(16),
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            foregroundColor: AppColors.primary,
            elevation: 0,
          ),
          child: Icon(icon, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildEventCard(BuildContext context, String title, String date, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(Icons.event, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(date),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildReminderTile(BuildContext context, String text) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.grey, width: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.notifications_active, color: AppColors.warning),
        title: Text(text),
      ),
    );
  }
}
