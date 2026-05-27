import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact_model.dart';
import '../models/event_model.dart';
import '../models/group_gift_model.dart';
import '../models/wishlist_item_model.dart';
import '../models/activity_model.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Activities
  Future<void> logActivity(Activity activity) async {
    try {
      await _db
          .collection('users')
          .doc(activity.userId)
          .collection('activities')
          .doc(activity.id)
          .set(activity.toJson());
    } catch (e) {
      debugPrint("Error logging activity: $e");
    }
  }

  Future<List<Activity>> getActivities(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(50) // Limit to last 50 actions
          .get();
      return snapshot.docs.map((doc) => Activity.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint("Error fetching activities: $e");
      return [];
    }
  }

  // --- User Profile ---
  Future<void> saveUserProfile(String userId, Map<String, dynamic> data) async {
    await _db
        .collection('users')
        .doc(userId)
        .set(data, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    return doc.data();
  }

  // --- Contacts ---
  Future<List<Contact>> getContacts(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('contacts')
          .get();
      return snapshot.docs.map((doc) => Contact.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint("Error getting contacts: $e");
      return [];
    }
  }

  Future<void> insertContact(Contact contact, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('contacts')
        .doc(contact.id)
        .set(contact.toJson());
  }

  Future<void> deleteContact(String id, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('contacts')
        .doc(id)
        .delete();
  }

  // --- Events ---
  Future<List<Event>> getEvents(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('events')
          .get();
      return snapshot.docs.map((doc) => Event.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint("Error getting events: $e");
      return [];
    }
  }

  Future<void> insertEvent(Event event, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('events')
        .doc(event.id)
        .set(event.toJson());
  }

  Future<void> updateEvent(Event event, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('events')
        .doc(event.id)
        .update(event.toJson());
  }

  Future<void> deleteEvent(String id, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('events')
        .doc(id)
        .delete();
  }

  // --- WishList ---
  Future<List<WishListItem>> getWishList(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('wishlist')
          .get();
      return snapshot.docs
          .map((doc) => WishListItem.fromJson(doc.data()))
          .toList();
    } catch (e) {
      debugPrint("Error getting wishlist: $e");
      return [];
    }
  }

  Future<void> insertWishListItem(WishListItem item, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(item.id)
        .set(item.toJson());
  }

  Future<void> deleteWishListItem(String id, String userId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(id)
        .delete();
  }

  // --- Group Gifts ---
  Future<List<GroupGift>> getGroupGifts(String userId) async {
    try {
      final snapshot = await _db
          .collection('groupGifts')
          .where('contributors', arrayContains: userId)
          .get();
      return snapshot.docs
          .map((doc) => GroupGift.fromJson(doc.data()))
          .toList();
    } catch (e) {
      debugPrint("Error getting group gifts: $e");
      return [];
    }
  }

  Future<GroupGift?> getGroupGiftById(String giftId) async {
    try {
      final doc = await _db.collection('groupGifts').doc(giftId).get();
      if (doc.exists && doc.data() != null) {
        return GroupGift.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint("Error getting group gift by ID: $e");
      return null;
    }
  }

  Future<void> insertGroupGift(GroupGift gift, String userId) async {
    await _db.collection('groupGifts').doc(gift.id).set(gift.toJson());
  }

  Future<void> updateGroupGift(GroupGift gift, String userId) async {
    await _db.collection('groupGifts').doc(gift.id).update(gift.toJson());
  }

  Future<void> addContributionToGroupGift(String giftId, Map<String, dynamic> contribution) async {
    final docRef = _db.collection('groupGifts').doc(giftId);
    await docRef.update({
      'contributors': FieldValue.arrayUnion([contribution['userId']]),
      'contributions': FieldValue.arrayUnion([contribution]),
      'collectedAmount': FieldValue.increment(contribution['amount']),
    });
  }
}
