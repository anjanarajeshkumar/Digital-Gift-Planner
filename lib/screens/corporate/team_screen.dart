import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../providers/data_provider.dart';
import '../../models/team_model.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Corporate Challenge"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "My Team"),
            Tab(text: "Join / Create"),
            Tab(text: "Leaderboard"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyTeamTab(context),
          _buildJoinCreateTab(context),
          _buildLeaderboardTab(context),
        ],
      ),
    );
  }

  Widget _buildMyTeamTab(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, provider, _) {
        final team = provider.currentUserTeam;
        if (team == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.group_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  "You are not in a team yet.",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => _tabController.animateTo(1),
                  child: const Text("Join or Create a Team"),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        team.teamName,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Total Score: ${team.totalScore}",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Join Code: "),
                          SelectableText(
                            team.joinCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: team.joinCode),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Join code copied!"),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Team Members",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: team.memberIds.length,
                  itemBuilder: (context, index) {
                    final memberId = team.memberIds[index];
                    // In a real app, we would fetch user details here.
                    // For now, simple list item
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(memberId.substring(0, 1).toUpperCase()),
                      ),
                      title: Text(
                        memberId == provider.userProfile?.id
                            ? "You"
                            : "Member $index",
                      ),
                      subtitle: const Text("Contributor"),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildJoinCreateTab(BuildContext context) {
    if (Provider.of<DataProvider>(context).currentUserTeam != null) {
      return const Center(child: Text("You are already in a team!"));
    }

    final nameController = TextEditingController();
    final codeController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Create a New Team",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Team Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.isEmpty) return;
                        final success = await Provider.of<DataProvider>(
                          context,
                          listen: false,
                        ).createTeam(nameController.text);
                        if (success) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Team Created!")),
                            );
                            _tabController.animateTo(0);
                          }
                        }
                      },
                      child: const Text("Create Team"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(padding: EdgeInsets.all(8), child: Text("OR")),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Join Existing Team",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: codeController,
                      decoration: const InputDecoration(
                        labelText: "Enter Join Code",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () async {
                        if (codeController.text.isEmpty) return;
                        final success = await Provider.of<DataProvider>(
                          context,
                          listen: false,
                        ).joinTeam(codeController.text);
                        if (success) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Joined Team!")),
                            );
                            _tabController.animateTo(0);
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Invalid Join Code"),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text("Join Team"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardTab(BuildContext context) {
    return StreamBuilder<List<Team>>(
      stream: Provider.of<DataProvider>(
        context,
        listen: false,
      ).getTeamLeaderboard(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No teams on the leaderboard yet."));
        }

        final teams = snapshot.data!;

        return ListView.separated(
          itemCount: teams.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final team = teams[index];
            Widget? badge;
            if (index == 0)
              badge = const Icon(Icons.emoji_events, color: Colors.amber);
            else if (index == 1)
              badge = const Icon(Icons.emoji_events, color: Colors.grey);
            else if (index == 2)
              badge = const Icon(Icons.emoji_events, color: Colors.brown);

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(
                  context,
                ).primaryColor.withValues(alpha: 0.1),
                child: Text("#${index + 1}"),
              ),
              title: Text(
                team.teamName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${team.memberIds.length} members"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${team.totalScore} pts",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (badge != null) ...[const SizedBox(width: 8), badge],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
