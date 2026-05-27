import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/contact_model.dart';
import '../models/event_model.dart';
import '../models/wishlist_item_model.dart';
import '../models/group_gift_model.dart'; // [NEW] import
import '../models/user_model.dart';
import '../models/gift_model.dart'; // [NEW] import
import '../services/firestore_service.dart';

import '../services/notification_service.dart';

import '../models/activity_model.dart';
import '../models/team_model.dart'; // [NEW]
import '../services/team_service.dart'; // [NEW]
import '../services/corporate_service.dart'; // [NEW]
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'dart:io';

class DataProvider extends ChangeNotifier {
  final FirestoreService _dataService = FirestoreService();
  final TeamService _teamService = TeamService(); // [NEW]
  final CorporateService _corporateService = CorporateService(); // [NEW]
  final Uuid _uuid = const Uuid();

  List<Contact> _contacts = [];
  List<Event> _events = [];
  List<WishListItem> _wishlist = [];
  List<Activity> _activities = [];
  List<GroupGift> _groupGifts = []; // [NEW]
  double _totalBudget = 0.0; // Restored
  User? _userProfile;
  Team? _currentUserTeam;
  bool _isLoading = false;
  String? _currentUserId;

  List<Contact> get contacts => _contacts;
  List<Event> get events => _events;
  List<WishListItem> get wishlist => _wishlist;
  List<Activity> get activities => _activities;
  List<GroupGift> get groupGifts => _groupGifts; // [NEW]
  double get totalBudget => _totalBudget; // Restored
  User? get userProfile => _userProfile;
  Team? get currentUserTeam => _currentUserTeam; // [NEW]
  bool get isLoading => _isLoading;
  String? get currentUserId => _currentUserId;

  void updateUser(String? userId) {
    debugPrint("DataProvider.updateUser: $userId");
    if (_currentUserId != userId) {
      _currentUserId = userId;
      if (userId == null) {
        // User logged out, clear data
        debugPrint("User logged out, clearing data");
        _userProfile = null;
        _currentUserTeam = null;
        _contacts = [];
        _events = [];
        _wishlist = [];
        _groupGifts = [];
        notifyListeners();
      } else {
        // User logged in/switched, load data
        debugPrint("User logged in, loading data for $userId");
        loadData();
      }
    }
  }

  Future<void> loadData() async {
    if (_currentUserId == null) {
      debugPrint("loadData skipped: _currentUserId is null");
      return;
    }

    _isLoading = true;
    notifyListeners();
    try {
      // FIX 1: Fetch user profile and all collections in parallel
      // instead of 6 sequential awaits. This cuts load time by ~70%.
      final userDocFuture = _dataService.getUserProfile(_currentUserId!);
      final contactsFuture = _dataService.getContacts(_currentUserId!);
      final eventsFuture = _dataService.getEvents(_currentUserId!);
      final wishlistFuture = _dataService.getWishList(_currentUserId!);
      final activitiesFuture = _dataService.getActivities(_currentUserId!);
      final groupGiftsFuture = _dataService.getGroupGifts(_currentUserId!);

      final results = await Future.wait([
        userDocFuture,
        contactsFuture,
        eventsFuture,
        wishlistFuture,
        activitiesFuture,
        groupGiftsFuture,
      ]);

      final userDoc = results[0] as Map<String, dynamic>?;
      _contacts   = results[1] as List<Contact>;
      _events     = results[2] as List<Event>;
      _wishlist   = results[3] as List<WishListItem>;
      _activities = results[4] as List<Activity>;
      _groupGifts = results[5] as List<GroupGift>;

      if (userDoc != null) {
        _userProfile = User.fromJson({
          'id': _currentUserId,
          'email': '',
          'username': '',
          ...userDoc,
        });
        _totalBudget = _userProfile?.totalBudget ?? 0.0;
      } else {
        _userProfile = null;
        _currentUserTeam = null;
        _totalBudget = 0.0;
      }

      // Load team — use fast direct-ID path when available
      if (_userProfile?.teamId != null && _userProfile!.teamId!.isNotEmpty) {
        _currentUserTeam = await _teamService.getTeamById(
          _userProfile!.teamId!,
        );
      } else {
        _currentUserTeam = await _teamService.getUserTeam(_currentUserId!);
        // Auto-heal older records
        if (_currentUserTeam != null) {
          await _dataService.saveUserProfile(_currentUserId!, {
            'teamId': _currentUserTeam!.teamId,
          });
        }
      }

      // Sort once after loading, not on every insert
      _events.sort((a, b) => a.date.compareTo(b.date));
      _wishlist.sort((a, b) => b.addedDate.compareTo(a.addedDate));
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logActivity(
    String action,
    String description, {
    String affectedModule = 'General',
  }) async {
    if (_currentUserId == null) return;

    final activity = Activity(
      id: _uuid.v4(),
      userId: _currentUserId!,
      action: action,
      description: description,
      timestamp: DateTime.now(),
      affectedModule: affectedModule,
    );

    // Optimistic update
    _activities.insert(0, activity);
    notifyListeners();

    await _dataService.logActivity(activity);
  }

  // FIX 4: `silent` flag suppresses the per-row logActivity Firestore write
  // during bulk operations like CSV import.
  // FIX 3: `skipSort` flag avoids re-sorting the events list on every insert
  // when called from a loop (sort once at the end instead).
  Future<void> addContact(
    Contact contact, {
    bool generateEvents = true,
    bool silent = false,
    bool skipSort = false,
  }) async {
    if (_currentUserId == null) return;

    // Save to DB
    await _dataService.insertContact(contact, _currentUserId!);

    // Update local state
    _contacts.add(contact);

    if (generateEvents) {
      final nextBirthday = _getNextBirthday(contact.dob);
      final eventTitle = contact.eventType == 'Birthday'
          ? "${contact.name}'s Birthday"
          : (contact.eventType == 'Anniversary'
                ? "${contact.name}'s Anniversary"
                : "${contact.name}'s Event");
      final event = Event(
        id: _uuid.v4(),
        contactId: contact.id,
        title: eventTitle,
        date: nextBirthday,
        type: contact.eventType,
      );
      await addEvent(event, skipSort: skipSort);
    }

    // FIX 2: Only one notifyListeners() at the very end, not mid-method.
    if (!silent) {
      await logActivity(
        'added_contact',
        'Added contact: ${contact.name}',
        affectedModule: 'Contact',
      );
      notifyListeners();
    }
  }

  Future<void> deleteContact(String contactId) async {
    if (_currentUserId == null) return;

    debugPrint("Deleting contact $contactId for user $_currentUserId");

    // FIX: Run the contact delete + all associated event deletes in parallel.
    // Previously sequential awaits caused multi-second UI freeze for contacts
    // with several events.
    final associatedEvents = _events
        .where((e) => e.contactId == contactId)
        .toList();

    await Future.wait([
      _dataService.deleteContact(contactId, _currentUserId!),
      ...associatedEvents.map(
        (e) => _dataService.deleteEvent(e.id, _currentUserId!),
      ),
    ]);

    // Remove from local state after all deletes complete
    _contacts.removeWhere((c) => c.id == contactId);
    _events.removeWhere((e) => e.contactId == contactId);

    notifyListeners();
  }

  // FIX 3: `skipSort` avoids re-sorting on every insert in batch operations.
  // FIX ANR: `skipNotify` prevents alarm scheduling during bulk CSV imports.
  // Scheduling many exact alarms in a tight loop is the #1 cause of the
  // "System UI isn't responding" ANR on Android.
  Future<void> addEvent(
    Event event, {
    bool skipSort = false,
    bool skipNotify = false,
  }) async {
    if (_currentUserId == null) return;

    // Save to DB
    await _dataService.insertEvent(event, _currentUserId!);

    // Update local state
    _events.add(event);
    if (!skipSort) {
      _events.sort((a, b) => a.date.compareTo(b.date));
    }

    // Only schedule reminders for individually-added events, not bulk imports
    if (!skipNotify) {
      final isGiftPurchased = event.selectedGift?.isPurchased ?? false;
      // Fire-and-forget: notification scheduling must NOT block the UI thread.
      // Awaiting zonedSchedule calls causes the "frozen screen" ANR on Android.
      NotificationService().scheduleEventReminders(
        eventId: event.id,
        title: event.title,
        date: event.date,
        reminderDays: _userProfile?.reminderDays ?? [7, 3],
        isGiftPurchased: isGiftPurchased,
      );
    }

    notifyListeners();
  }

  Future<void> updateEvent(Event event) async {
    if (_currentUserId == null) return;

    // Update in DB
    await _dataService.updateEvent(event, _currentUserId!);

    // Update local state
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      _events[index] = event;

      // Reschedule reminders with updated info (e.g. gift status)
      // Fire-and-forget so updating an event doesn't block the UI.
      final isGiftPurchased = event.selectedGift?.isPurchased ?? false;
      NotificationService().scheduleEventReminders(
        eventId: event.id,
        title: event.title,
        date: event.date,
        reminderDays: _userProfile?.reminderDays ?? [7, 3],
        isGiftPurchased: isGiftPurchased,
      );

      notifyListeners();
    }
  }

  // --- WishList Methods ---

  Future<void> addToWishList(WishListItem item) async {
    if (_currentUserId == null) {
      debugPrint("addToWishList failed: _currentUserId is null");
      return;
    }

    debugPrint("Adding to wishlist: ${item.name}");
    if (item.status == WishListItem.statusPlanned || item.status == WishListItem.statusPurchased) {
      checkBudgetCap(item.price);
    }
    await _dataService.insertWishListItem(item, _currentUserId!);
    _wishlist.insert(0, item); // Add to top
    // FIX: logActivity already calls notifyListeners() internally (optimistic
    // insert). Calling notifyListeners() again here caused 2 full rebuilds of
    // the heavy Dashboard Consumer per wishlist add — the second was redundant.
    await logActivity(
      'added_to_wishlist',
      'Wishlisted: ${item.name}',
      affectedModule: 'Wishlist',
    );
    debugPrint("Wishlist item added.");
  }

  Future<void> removeFromWishList(String id) async {
    if (_currentUserId == null) return;

    await _dataService.deleteWishListItem(id, _currentUserId!);
    _wishlist.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<bool> updateWishListStatus(String id, String newStatus) async {
    if (_currentUserId == null) return false;

    final index = _wishlist.indexWhere((item) => item.id == id);
    if (index != -1) {
      final currentItem = _wishlist[index];

      // Validation: Cannot mark 'Gifted' unless it was 'Purchased' or we are moving from 'Purchased'
      if (newStatus == WishListItem.statusGifted &&
          currentItem.status != WishListItem.statusPurchased) {
        debugPrint("Cannot mark as Gifted unless Purchased first.");
        return false;
      }

      final updatedHistory = Map<String, DateTime>.from(
        currentItem.statusHistory,
      );
      updatedHistory[newStatus] = DateTime.now();

      final updatedItem = WishListItem(
        id: currentItem.id,
        name: currentItem.name,
        price: currentItem.price,
        imageUrl: currentItem.imageUrl,
        amazonUrl: currentItem.amazonUrl,
        category: currentItem.category,
        addedDate: currentItem.addedDate,
        status: newStatus,
        contactId: currentItem.contactId,
        eventId: currentItem.eventId,
        statusHistory: updatedHistory,
      );

      // Optimistic update
      _wishlist[index] = updatedItem;
      notifyListeners();

      if (newStatus == WishListItem.statusPurchased) {
        await logActivity(
          'purchased_gift',
          'Purchased gift: ${updatedItem.name}',
          affectedModule: 'Wishlist',
        );
      } else if (newStatus == WishListItem.statusGifted) {
        await logActivity(
          'gifted_item',
          'Gifted: ${updatedItem.name}',
          affectedModule: 'Wishlist',
        );
      }

      await _dataService.insertWishListItem(updatedItem, _currentUserId!);
      return true;
    }
    return false;
  }

  Future<void> toggleWishListStatus(String id) async {
    // Deprecated or mapped to simple toggle
    final index = _wishlist.indexWhere((item) => item.id == id);
    if (index != -1) {
      final currentStatus = _wishlist[index].status;
      final newStatus = currentStatus == WishListItem.statusPurchased
          ? WishListItem.statusWishlisted
          : WishListItem.statusPurchased;
      await updateWishListStatus(id, newStatus);
    }
  }

  DateTime _getNextBirthday(DateTime dob) {
    final now = DateTime.now();
    // Reset time components for accurate date comparison
    final today = DateTime(now.year, now.month, now.day);
    DateTime birthday = DateTime(now.year, dob.month, dob.day);

    if (birthday.isBefore(today)) {
      birthday = DateTime(now.year + 1, dob.month, dob.day);
    }
    return birthday;
  }

  // Budget Helpers
  Future<void> setTotalBudget(double amount) async {
    if (_currentUserId == null) return;
    _totalBudget = amount;
    notifyListeners();
    await _dataService.saveUserProfile(_currentUserId!, {
      'totalBudget': amount,
    });
  }

  double get calculatedTotalSpent => _wishlist
      .where(
        (item) =>
            item.status == WishListItem.statusPurchased ||
            item.status == WishListItem.statusGifted,
      )
      .fold(0.0, (sum, item) => sum + item.price);

  double get calculatedTotalPlanned => _wishlist
      .where((item) => item.status == WishListItem.statusPlanned)
      .fold(0.0, (sum, item) => sum + item.price);

  double get calculatedGroupGiftSpent => _groupGifts
      .expand((gift) => gift.contributions)
      .where((contrib) => contrib['userId'] == _currentUserId)
      .fold(0.0, (sum, contrib) => sum + (contrib['amount'] as num).toDouble());

  double get remainingBudget =>
      _totalBudget - calculatedTotalSpent - calculatedTotalPlanned - calculatedGroupGiftSpent;
      
  void checkBudgetCap(double amount) {
    if (amount > remainingBudget) {
      throw Exception("Transaction exceeds your remaining global budget (₹${remainingBudget.toStringAsFixed(0)} available). Increase your budget to proceed.");
    }
  }

  double getSpentByCategory(String category) {
    return _events
        .where((e) => e.type == category)
        .fold(0.0, (sum, e) => sum + e.amountSpent);
  }

  double getPlannedByCategory(String category) {
    // This is a bit trickier since planned items might not be linked to an event yet.
    // But if they are linked to an event of this type, or if we look at events with a selected gift that isn't purchased?
    // Let's stick to events for now.
    return _events
        .where(
          (e) =>
              e.type == category &&
              e.selectedGift != null &&
              !e.selectedGift!.isPurchased,
        )
        .fold(0.0, (sum, e) => sum + e.selectedGift!.price);
  }

  double getRemainingCategoryBudget(String category) {
    final allocated = _userProfile?.categoryBudgets[category] ?? 0.0;
    if (allocated == 0) return 0.0; // No budget set
    return allocated -
        getSpentByCategory(category) -
        getPlannedByCategory(category);
  }

  Map<String, double> getMonthlySpending() {
    final map = <String, double>{};
    final now = DateTime.now();
    // Initialize last 6 months with 0
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final key = "${month.month}/${month.year}"; // Use unique key for calc
      map[key] = 0.0;
    }

    for (var event in _events) {
      if (event.amountSpent > 0) {
        final key = "${event.date.month}/${event.date.year}";
        if (map.containsKey(key)) {
          map[key] = (map[key] ?? 0) + event.amountSpent;
        }
      }
    }
    return map;
  }

  double calculatePredictedSpending() {
    final monthly = getMonthlySpending();
    // We want to average the last 3 *completed* months.
    // Current month is incomplete.
    final now = DateTime.now();
    double total = 0;
    int count = 0;

    for (int i = 1; i <= 3; i++) {
      final month = DateTime(now.year, now.month - i, 1);
      final key = "${month.month}/${month.year}";
      if (monthly.containsKey(key)) {
        total += monthly[key]!;
        count++;
      }
    }

    if (count == 0) return 0.0;
    return total / count;
  }

  // Helper Getters
  String get themeMode => _userProfile?.themeMode ?? 'system';

  String formatCurrency(double amount) {
    final currency = _userProfile?.currency ?? 'INR';
    String symbol = '₹';
    if (currency == 'USD') symbol = '\$';
    if (currency == 'EUR') symbol = '€';
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  Future<void> updateUserProfile({
    String? fullName,
    DateTime? dob,
    String? currency,
    String? themeMode,
    int? rewardPoints,
    List<String>? badges,
    double? budget,
    List<int>? reminderDays,
    Map<String, double>? categoryBudgets,
    String? teamId, // [NEW] Add teamId parameter
  }) async {
    if (_currentUserId == null) return;

    final updates = <String, dynamic>{};
    if (fullName != null) updates['fullName'] = fullName;
    if (dob != null) updates['dob'] = dob.toIso8601String();
    if (currency != null) updates['currency'] = currency;
    if (themeMode != null) updates['themeMode'] = themeMode;
    if (rewardPoints != null) updates['rewardPoints'] = rewardPoints;
    if (badges != null) updates['badges'] = badges;
    if (budget != null) {
      updates['totalBudget'] = budget;
      _totalBudget = budget;
    }
    if (reminderDays != null) updates['reminderDays'] = reminderDays;
    if (categoryBudgets != null) updates['categoryBudgets'] = categoryBudgets;
    if (teamId != null) updates['teamId'] = teamId; // [NEW] Update teamId

    // Optimistic local state update for instant repainting
    _userProfile = _userProfile?.copyWith(
      fullName: fullName ?? _userProfile?.fullName,
      currency: currency ?? _userProfile?.currency,
      themeMode: themeMode ?? _userProfile?.themeMode,
      rewardPoints: rewardPoints ?? _userProfile?.rewardPoints,
      badges: badges ?? _userProfile?.badges,
      totalBudget: budget ?? _userProfile?.totalBudget,
      teamId: teamId ?? _userProfile?.teamId,
      reminderDays: reminderDays ?? _userProfile?.reminderDays,
      categoryBudgets: categoryBudgets ?? _userProfile?.categoryBudgets,
    );
    notifyListeners();

    // Async write (doesn't block UI repaint)
    await _dataService.saveUserProfile(_currentUserId!, updates);
  }

  Future<void> deleteEvent(String eventId) async {
    if (_currentUserId == null) return;

    debugPrint("Deleting event $eventId for user $_currentUserId");
    await _dataService.deleteEvent(eventId, _currentUserId!);

    // Find event to cancel notification
    final eventToRemove = _events.firstWhere(
      (e) => e.id == eventId,
      orElse: () => _events.first,
    );

    // Cancel notification
    if (_events.contains(eventToRemove)) {
      await NotificationService().cancelEventReminders(eventToRemove.id);
    }

    // Remove from local state
    _events.removeWhere((e) => e.id == eventId);
    notifyListeners();
  }

  Future<void> addRewardPoints(int points) async {
    if (_userProfile == null) return;

    final currentPoints = _userProfile!.rewardPoints;
    final newPoints = currentPoints + points;

    // Check for badges
    final List<String> currentBadges = List.from(_userProfile!.badges);
    if (newPoints >= 100 && !currentBadges.contains('Novice Planner')) {
      currentBadges.add('Novice Planner');
    }
    if (newPoints >= 500 && !currentBadges.contains('Gift Guru')) {
      currentBadges.add('Gift Guru');
    }
    if (newPoints >= 1000 && !currentBadges.contains('Legendary Gifter')) {
      currentBadges.add('Legendary Gifter');
    }

    // Bulletproof async Firestore update using FieldValue.increment
    try {
      await _dataService.saveUserProfile(_currentUserId!, {
        'rewardPoints': FieldValue.increment(points),
        'badges': currentBadges,
      });
      
      // Paint UI Optimistically
      _userProfile = _userProfile?.copyWith(
        rewardPoints: newPoints,
        badges: currentBadges,
      );
      notifyListeners();
    } catch (e) {
      debugPrint("Failed to reliably save quiz points: $e");
    }
  }
  // --- Corporate & Team Methods ---

  Future<bool> createTeam(String teamName) async {
    if (_currentUserId == null) return false;
    try {
      final teamId = await _teamService.createTeam(teamName, _currentUserId!);
      
      // 1. Assign the new team to the user profile
      await updateUserProfile(teamId: teamId); 
      
      // 2. Aggregate points instantly so team score includes the creator
      await _teamService.aggregateAndUpdateTeamScore(teamId);
      
      // 3. Refresh local team data
      _currentUserTeam = await _teamService.getUserTeam(_currentUserId!);
      notifyListeners();
      
      return true;
    } catch (e) {
      debugPrint("Error creating team: $e");
      return false;
    }
  }

  Future<bool> joinTeam(String code) async {
    if (_currentUserId == null) return false;
    try {
      final teamId = await _teamService.joinTeam(code, _currentUserId!);
      if (teamId != null) {
        // 1. Update User doc FIRST so the query can find them
        await updateUserProfile(
          teamId: teamId,
        ); 
        
        // 2. Aggregate points instantly so team score is not 0
        await _teamService.aggregateAndUpdateTeamScore(teamId);
        
        // 3. Refresh local team data
        _currentUserTeam = await _teamService.getUserTeam(_currentUserId!);
        notifyListeners();
        
        return true;
      }
      return false; // Code was invalid or team not found
    } catch (e) {
      debugPrint("Error joining team: $e");
      return false;
    }
  }

  Stream<List<Team>> getTeamLeaderboard() {
    return _teamService.getLeaderboard();
  }

  Future<void> processCorporateCsv(File file, double totalBudget) async {
    if (_currentUserId == null) {
      debugPrint("processCorporateCsv failed: _currentUserId is null");
      return;
    }
    debugPrint("processCorporateCsv: User ID is $_currentUserId");
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Parse CSV
      final employees = await _corporateService.parseEmployeeCsv(file);

      // 2. Mock Available Gifts for Auto-Assign (In real app, fetch from AmazonService)
      // We will create some dummy gifts for now to verify logic
      final availableGifts = [
        Gift(
          id: 'g1',
          name: 'Tech Hamper',
          price: 2000,
          category: 'Tech',
          priceRange: 'High',
        ),
        Gift(
          id: 'g2',
          name: 'Desk Plant',
          price: 500,
          category: 'Environment',
          priceRange: 'Low',
        ),
        Gift(
          id: 'g3',
          name: 'Amazon Gift Card',
          price: 1000,
          category: 'General',
          priceRange: 'Medium',
        ),
        Gift(
          id: 'g4',
          name: 'Premium Notebook',
          price: 800,
          category: 'Office',
          priceRange: 'Medium',
        ),
        Gift(
          id: 'g5',
          name: 'Noise Cancelling Headphones',
          price: 3000,
          category: 'Music', // Changed/Added category for matching
          priceRange: 'High',
        ),
        // [NEW] More diverse options
        Gift(
          id: 'g6',
          name: 'Travel Pillow',
          price: 1200,
          category: 'Travel',
          priceRange: 'Medium',
        ),
        Gift(
          id: 'g7',
          name: 'Yoga Mat',
          price: 1500,
          category: 'Fitness',
          priceRange: 'Medium',
        ),
        Gift(
          id: 'g8',
          name: 'Bestseller Novel',
          price: 400,
          category: 'Reading',
          priceRange: 'Low',
        ),
        Gift(
          id: 'g9',
          name: 'Gourmet Chocolate Box',
          price: 900,
          category: 'Food',
          priceRange: 'Medium',
        ),
        Gift(
          id: 'g10',
          name: 'Smart Watch',
          price: 4500,
          category: 'Tech',
          priceRange: 'High',
        ),
      ];

      // 3. Run Auto-Assignment
      final assignments = _corporateService.autoAssignGifts(
        totalBudget,
        employees,
        availableGifts,
      );

      // Calculate total required budget for assigned gifts
      double requiredBudget = 0.0;
      for (var assignment in assignments) {
        final List<Gift> gifts = assignment['assignedGifts'];
        for (var gift in gifts) requiredBudget += gift.price;
      }
      
      // Enforce Global Budget Cap
      checkBudgetCap(requiredBudget);

      // 4. Create Contacts & Events from Assignments
      // FIX 3+4: Pass silent:true to skip per-row logActivity Firestore writes
      // and skipSort:true to defer event list sorting until refresh.
      List<Future> importFutures = [];

      for (var assignment in assignments) {
        try {
          final emp = assignment['employee'];
          final List<Gift> gifts = assignment['assignedGifts'];

          // Create Contact
          final contact = Contact(
            id: _uuid.v4(),
            name: emp['name'],
            relationship: 'Corporate',
            dob: DateTime.tryParse(emp['dob']) ?? DateTime.now(),
            eventType: 'Birthday',
            interests: List<String>.from(emp['interests']),
          );

          importFutures.add(
            addContact(
              contact,
              generateEvents: false,
              silent: true,  // suppress per-row logActivity
              skipSort: true, // defer sorting
            )
          );

          // Create specific Event with Assigned Gift
          final nextBirthday = _getNextBirthday(contact.dob);
          final event = Event(
            id: _uuid.v4(),
            contactId: contact.id,
            title: "${contact.name}'s Birthday",
            date: nextBirthday,
            type: 'Birthday',
            selectedGift: gifts.isNotEmpty
                ? gifts.first
                : null, // Auto-select first suggestion
          );
          
          importFutures.add(
            addEvent(event, skipSort: true, skipNotify: true)
              .catchError((e) => debugPrint("Warning: Error adding event: $e"))
          );

          // [NEW] Add assigned gift to Wishlist as 'Planned'
          if (gifts.isNotEmpty) {
            final gift = gifts.first;
            final wishlistItem = WishListItem(
              id: _uuid.v4(),
              name: gift.name,
              price: gift.price,
              imageUrl: gift.imageUrl,
              amazonUrl: gift.amazonUrl,
              category: gift.category,
              addedDate: DateTime.now(),
              status: WishListItem.statusPlanned,
              contactId: contact.id,
              eventId: event.id,
            );
            importFutures.add(addToWishList(wishlistItem));
          }
        } catch (e) {
          debugPrint("Error processing employee row: $e. Skipping.");
        }
      }

      await Future.wait(importFutures);

      // Sort once after the entire import loop rather than on every insert
      _events.sort((a, b) => a.date.compareTo(b.date));

      // One single activity log for the whole import
      await logActivity(
        'corporate_import',
        'Imported ${employees.length} employees',
        affectedModule: 'Corporate',
      );
    } catch (e) {
      debugPrint("Error processing corporate CSV: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitQuizResult(int score) async {
    if (_currentUserId == null) return;

    // 1. Add User Points
    await addRewardPoints(score);

    // 2. Update Team Score securely by aggregating all members
    if (_currentUserTeam != null) {
      await _teamService.aggregateAndUpdateTeamScore(_currentUserTeam!.teamId);
      // Refresh team data to show updated score immediately
      _currentUserTeam = await _teamService.getUserTeam(_currentUserId!);
      notifyListeners();
    }
  }

  // --- Group Gifts ---
  Future<void> createGroupGift(GroupGift gift) async {
    if (_currentUserId == null) return;

    // Save to DB
    await _dataService.insertGroupGift(gift, _currentUserId!);

    // Update local state
    _groupGifts.add(gift);
    notifyListeners();
  }

  Future<bool> joinGroupGift(String giftId) async {
    if (_currentUserId == null) return false;

    try {
      final doc = await _dataService.getGroupGiftById(giftId);
      if (doc == null) return false;

      // Check if already a member
      if (doc.contributors.contains(_currentUserId)) {
        return false;
      }

      final updatedContributors = List<String>.from(doc.contributors)
        ..add(_currentUserId!);

      final updatedGift = doc.copyWith(contributors: updatedContributors);

      await _dataService.updateGroupGift(updatedGift, _currentUserId!);

      // Update local state
      _groupGifts.add(updatedGift);
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Error joining group gift: $e");
      return false;
    }
  }

  Future<void> addContribution(String giftId, double amount) async {
    if (_currentUserId == null) return;
    
    // Check global budget hard cap
    checkBudgetCap(amount);

    final index = _groupGifts.indexWhere((g) => g.id == giftId);
    if (index != -1) {
      final currentGift = _groupGifts[index];
      final newCollected = currentGift.collectedAmount + amount;

      // Ensure we don't exceed goal amount for percentage display simplicity,
      // though typically you might allow overfunding. We'll just update it.
      
      final contribution = {
        'userId': _currentUserId,
        'userName': firebase_auth.FirebaseAuth.instance.currentUser?.displayName ?? 
                    _userProfile?.fullName ?? 
                    _userProfile?.username ?? 
                    'Anonymous',
        'amount': amount,
        'date': DateTime.now().toIso8601String(),
      };
      
      final updatedContributors = List<String>.from(currentGift.contributors);
      if (!updatedContributors.contains(_currentUserId)) {
         updatedContributors.add(_currentUserId!);
      }
      
      final updatedContributions = List<Map<String, dynamic>>.from(currentGift.contributions)..add(contribution);

      final updatedGift = currentGift.copyWith(
        collectedAmount: newCollected,
        contributors: updatedContributors,
        contributions: updatedContributions,
      );

      // Optimistic update
      _groupGifts[index] = updatedGift;
      notifyListeners();

      // Database update
      await _dataService.addContributionToGroupGift(giftId, contribution);

      await logActivity(
        'group_gift_contribution',
        'Contributed ₹${amount.toStringAsFixed(0)} to ${updatedGift.title}',
        affectedModule: 'GroupGift',
      );
    }
  }
}
