import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/team_model.dart';
import 'dart:math';

class TeamService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  final _random = Random();

  // Create a new team
  Future<String> createTeam(String teamName, String userId) async {
    final String teamId = _uuid.v4();
    final String joinCode = _generateJoinCode();

    final team = Team(
      teamId: teamId,
      teamName: teamName,
      joinCode: joinCode,
      createdBy: userId,
      memberIds: [userId],
      createdAt: DateTime.now(),
    );

    await _firestore.collection('teams').doc(teamId).set(team.toMap());

    // Do NOT update user profile here. Handled by DataProvider.
    return teamId;
  }

  // Join a team
  Future<String?> joinTeam(String joinCode, String userId) async {
    final querySnapshot = await _firestore
        .collection('teams')
        .where('joinCode', isEqualTo: joinCode.toUpperCase())
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null; // Team not found
    }

    final doc = querySnapshot.docs.first;
    final teamId = doc.id;

    // We can use arrayUnion to safely append the user to members
    await _firestore.collection('teams').doc(teamId).update({
      'memberIds': FieldValue.arrayUnion([userId]),
    });

    return teamId; // Let DataProvider manage user profile sync
  }

  // Aggregate points from all members and update team
  Future<void> aggregateAndUpdateTeamScore(String teamId) async {
    try {
      final snapshot = await _firestore.collection('users').where('teamId', isEqualTo: teamId).get();
      int totalScore = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        totalScore += (data['rewardPoints'] as num?)?.toInt() ?? 0;
      }
      await _firestore.collection('teams').doc(teamId).update({
        'totalScore': totalScore,
      });
    } catch (e) {
      print("Error aggregating team score: $e");
    }
  }

  // Get Leaderboard
  Stream<List<Team>> getLeaderboard() {
    return _firestore
        .collection('teams')
        .orderBy('totalScore', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Team.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  // Get User's Team (Legacy, fallback)
  Future<Team?> getUserTeam(String userId) async {
    final querySnapshot = await _firestore
        .collection('teams')
        .where('memberIds', arrayContains: userId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    return Team.fromMap(
      querySnapshot.docs.first.data(),
      querySnapshot.docs.first.id,
    );
  }

  // Get Team By ID (Fast path, cache friendly)
  Future<Team?> getTeamById(String teamId) async {
    final doc = await _firestore.collection('teams').doc(teamId).get();
    if (!doc.exists || doc.data() == null) {
      return null;
    }
    return Team.fromMap(doc.data()!, doc.id);
  }

  String _generateJoinCode() {
    // Generate a 6-character uppercase alphanumeric code
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => chars.codeUnitAt(_random.nextInt(chars.length)),
      ),
    );
  }
}
