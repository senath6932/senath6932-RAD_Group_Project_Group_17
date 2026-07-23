import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show Supabase, SupabaseClient, FileOptions;

import '../models/user_profile.dart';

class ProfileService {
  ProfileService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final SupabaseClient _supabase = Supabase.instance.client;

  DocumentReference<Map<String, dynamic>> _profileDoc() {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use profile data.');
    }

    return _firestore.collection('users').doc(user.uid);
  }

  Stream<UserProfile> watchProfile() async* {
    await getOrCreateProfile();

    yield* _profileDoc().snapshots().map((snapshot) {
      final User? user = _auth.currentUser;
      if (user == null) {
        throw StateError('You must be logged in to use profile data.');
      }

      return UserProfile.fromMap(
        uid: user.uid,
        map: snapshot.data() ?? <String, dynamic>{},
        fallbackEmail: user.email ?? '',
      );
    });
  }

  Future<UserProfile> getOrCreateProfile({String displayName = ''}) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use profile data.');
    }

    final DocumentReference<Map<String, dynamic>> doc =
        _firestore.collection('users').doc(user.uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await doc.get();

    if (snapshot.exists) {
      final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
      final Map<String, dynamic> updates = <String, dynamic>{};

      if (!data.containsKey('email') && user.email != null) {
        updates['email'] = user.email;
      }
      if (!data.containsKey('monthlyBudget')) {
        updates['monthlyBudget'] = UserProfile.defaultMonthlyBudget;
      }
      if (!data.containsKey('currency')) {
        updates['currency'] = UserProfile.defaultCurrency;
      }
      if (!data.containsKey('photoUrl')) {
        updates['photoUrl'] = '';
      }
      if (!data.containsKey('themeMode')) {
        updates['themeMode'] = UserProfile.defaultThemeMode;
      }
      if (!data.containsKey('createdAt')) {
        updates['createdAt'] = DateTime.now().toIso8601String();
      }
      if (updates.isNotEmpty) {
        updates['updatedAt'] = DateTime.now().toIso8601String();
        await doc.set(updates, SetOptions(merge: true));
      }

      return UserProfile.fromMap(
        uid: user.uid,
        map: <String, dynamic>{...data, ...updates},
        fallbackEmail: user.email ?? '',
      );
    }

    final UserProfile profile = UserProfile.defaults(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName.trim(),
    );
    await doc.set(profile.toMap());
    if (displayName.trim().isNotEmpty) {
      await user.updateDisplayName(displayName.trim());
    }
    return profile;
  }

  Future<void> updateProfile({
    required String displayName,
    required double monthlyBudget,
    required String currency,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to update profile data.');
    }

    final String cleanName = displayName.trim();
    final String cleanCurrency =
        currency.trim().isEmpty ? UserProfile.defaultCurrency : currency.trim();

    await _profileDoc().set(
      {
        'displayName': cleanName,
        'email': user.email ?? '',
        'monthlyBudget': monthlyBudget,
        'currency': cleanCurrency,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );

    if (user.displayName != cleanName) {
      await user.updateDisplayName(cleanName);
    }
  }

  Future<String> uploadProfilePicture(File imageFile) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to upload a profile picture.');
    }

    final String filePath =
        '${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _supabase.storage
        .from('profiles')
        .upload(
          filePath,
          imageFile,
          fileOptions: const FileOptions(
            upsert: true,
          ),
        );

    final String photoUrl =
        _supabase.storage
            .from('profiles')
            .getPublicUrl(filePath);

    await _profileDoc().set(
      {
        'photoUrl': photoUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );

    return photoUrl;
  }

  Future<void> removeProfilePicture() async {
    await _profileDoc().set(
      {
        'photoUrl': '',
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateThemeMode(String themeMode) async {
    final String cleanThemeMode = themeMode == 'light' ? 'light' : 'dark';

    await _profileDoc().set(
      {
        'themeMode': cleanThemeMode,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final User? user = _auth.currentUser;
    final String? email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      throw StateError('A signed-in email account is required.');
    }

    final AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> reauthenticate(String password) async {
    final User? user = _auth.currentUser;
    final String? email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      throw Exception('No user logged in');
    }

    final AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await user.reauthenticateWithCredential(credential);
  }

  Future<void> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('No user logged in');
    }

    final String uid = user.uid;

    // 1. Delete all expenses subcollection
    final QuerySnapshot expensesSnapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .get();

    final WriteBatch batch = _firestore.batch();
    for (final doc in expensesSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // 2. Delete user document
    await _firestore.collection('users').doc(uid).delete();

    // 3. Delete Firebase Auth user
    await user.delete();
  }
}
