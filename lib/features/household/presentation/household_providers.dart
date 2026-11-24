import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/household_repository_impl.dart';
import '../domain/household.dart';
import '../domain/household_repository.dart';

final householdRepositoryProvider = Provider<HouseholdRepository>(
  (ref) => HouseholdRepositoryImpl(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  ),
);

/// The current user's household (null when they have none).
final currentHouseholdProvider = StreamProvider<Household?>(
  (ref) => ref.watch(householdRepositoryProvider).watchCurrentHousehold(),
);
