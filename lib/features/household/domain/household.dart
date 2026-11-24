import 'package:cloud_firestore/cloud_firestore.dart';

/// A household: the group of people who share one meal plan.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.inviteCode,
    required this.memberIds,
    required this.members,
  });

  final String id;
  final String name;
  final String ownerId;
  final String inviteCode;
  final List<String> memberIds;

  /// uid -> display name.
  final Map<String, String> members;

  bool isOwner(String uid) => uid == ownerId;

  /// Members as a list of (uid, name) pairs for display.
  List<MapEntry<String, String>> get memberList => members.entries.toList();

  factory Household.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Household(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      ownerId: (data['ownerId'] ?? '') as String,
      inviteCode: (data['inviteCode'] ?? '') as String,
      memberIds: List<String>.from(data['memberIds'] as List? ?? const []),
      members: Map<String, String>.from(data['members'] as Map? ?? const {}),
    );
  }
}
