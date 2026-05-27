import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';
import '../planner/gift_planner_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Events',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
          ),
        ),
        Expanded(
          child: Consumer<DataProvider>(
            builder: (context, data, child) {
              if (data.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              final allEvents = data.events;
              // Filter logic
              final filteredEvents = allEvents.where((event) {
                return event.title.toLowerCase().contains(_searchQuery) ||
                    event.type.toLowerCase().contains(_searchQuery);
              }).toList();

              if (filteredEvents.isEmpty) {
                return Center(
                  child: Text(
                    _searchQuery.isEmpty
                        ? 'No events found. Add a contact first!'
                        : 'No events match your search.',
                  ),
                );
              }

              return ListView.builder(
                itemCount: filteredEvents.length,
                itemBuilder: (context, index) {
                  final event = filteredEvents[index];
                  final hasGift = event.selectedGift != null;

                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: hasGift
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.purple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('dd').format(event.date),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: hasGift ? Colors.green : null,
                            ),
                          ),
                          Text(
                            DateFormat('MMM').format(event.date),
                            style: TextStyle(
                              fontSize: 12,
                              color: hasGift ? Colors.green : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    title: Text(
                      event.title,
                      style: TextStyle(
                        decoration: hasGift ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: hasGift
                        ? Text(
                            "Gift: ${event.selectedGift!.name}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          )
                        : Text(event.type),
                    trailing: hasGift
                        ? IconButton(
                            icon: const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                            ),
                            onPressed: () {
                              // Link to view gift details could go here
                            },
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.saved_search,
                                  color: Colors.purple,
                                ),
                                tooltip: 'Find Gift',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          GiftPlannerScreen(event: event),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.grey,
                                ),
                                tooltip: 'Delete Event',
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete Event?'),
                                      content: const Text(
                                        'This will remove the event from your calendar and dashboard.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    if (context.mounted) {
                                      await Provider.of<DataProvider>(
                                        context,
                                        listen: false,
                                      ).deleteEvent(event.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Event deleted'),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                    onTap: () {
                      if (!hasGift) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GiftPlannerScreen(event: event),
                          ),
                        );
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
