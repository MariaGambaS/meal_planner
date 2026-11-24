import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/household/data/household_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFirebaseAuth auth;
  late _MockUser user;

  void signInAs(String uid, String name) {
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn(uid);
    when(() => user.displayName).thenReturn(name);
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    auth = _MockFirebaseAuth();
    user = _MockUser();
  });

  test('createHousehold writes the household, invite code and user link',
      () async {
    signInAs('u1', 'Maria');
    await firestore.collection('users').doc('u1').set({
      'displayName': 'Maria',
      'householdId': null,
    });

    final repo = HouseholdRepositoryImpl(auth, firestore);
    final hid = await repo.createHousehold('Casa Gamba');

    final hh = await firestore.collection('households').doc(hid).get();
    expect(hh.data()!['name'], 'Casa Gamba');
    expect(hh.data()!['ownerId'], 'u1');
    expect(hh.data()!['memberIds'], ['u1']);
    expect(hh.data()!['members'], {'u1': 'Maria'});

    final code = hh.data()!['inviteCode'] as String;
    final codeDoc = await firestore.collection('inviteCodes').doc(code).get();
    expect(codeDoc.data()!['householdId'], hid);

    final userDoc = await firestore.collection('users').doc('u1').get();
    expect(userDoc.data()!['householdId'], hid);
  });

  test('joinHousehold adds the user to the household and links their profile',
      () async {
    // Existing household owned by u1 with code ABC234.
    await firestore.collection('households').doc('h1').set({
      'name': 'Casa',
      'ownerId': 'u1',
      'inviteCode': 'ABC234',
      'memberIds': ['u1'],
      'members': {'u1': 'Maria'},
    });
    await firestore
        .collection('inviteCodes')
        .doc('ABC234')
        .set({'householdId': 'h1'});
    await firestore
        .collection('users')
        .doc('u2')
        .set({'displayName': 'Luis', 'householdId': null});

    signInAs('u2', 'Luis');
    final repo = HouseholdRepositoryImpl(auth, firestore);
    await repo.joinHousehold('abc234'); // lowercased on purpose

    final hh = await firestore.collection('households').doc('h1').get();
    expect(hh.data()!['memberIds'], containsAll(['u1', 'u2']));
    expect((hh.data()!['members'] as Map)['u2'], 'Luis');

    final userDoc = await firestore.collection('users').doc('u2').get();
    expect(userDoc.data()!['householdId'], 'h1');
  });

  test('joinHousehold with an unknown code throws', () async {
    await firestore
        .collection('users')
        .doc('u2')
        .set({'displayName': 'Luis'});
    signInAs('u2', 'Luis');
    final repo = HouseholdRepositoryImpl(auth, firestore);

    expect(() => repo.joinHousehold('ZZZ999'), throwsA(isA<Object>()));
  });

  test('leaveHousehold removes the user and clears their link', () async {
    await firestore.collection('households').doc('h1').set({
      'name': 'Casa',
      'ownerId': 'u1',
      'inviteCode': 'ABC234',
      'memberIds': ['u1', 'u2'],
      'members': {'u1': 'Maria', 'u2': 'Luis'},
    });
    await firestore
        .collection('users')
        .doc('u2')
        .set({'displayName': 'Luis', 'householdId': 'h1'});

    signInAs('u2', 'Luis');
    final repo = HouseholdRepositoryImpl(auth, firestore);
    await repo.leaveHousehold();

    final hh = await firestore.collection('households').doc('h1').get();
    expect(hh.data()!['memberIds'], ['u1']);
    expect((hh.data()!['members'] as Map).containsKey('u2'), isFalse);

    final userDoc = await firestore.collection('users').doc('u2').get();
    expect(userDoc.data()!['householdId'], isNull);
  });
}
