import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../models/lead.dart';
import '../models/project.dart';

/// Everything the site and the dashboard need from Firebase.
class Backend {
  /// Run with `--dart-define=USE_EMULATORS=true` to work against `firebase emulators:start`.
  static const _useEmulators = bool.fromEnvironment('USE_EMULATORS');

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Backend._(this._db, this._auth);

  static Future<Backend> connect() async {
    final options = DefaultFirebaseOptions.currentPlatform;
    final app = await Firebase.initializeApp(options: _useEmulators ? options.copyWith(projectId: 'demo-portfolio') : options);
    final db = FirebaseFirestore.instanceFor(app: app);
    final auth = FirebaseAuth.instanceFor(app: app);
    if (_useEmulators) {
      // FlutterFire maps localhost to the host machine on the Android emulator
      db.useFirestoreEmulator('localhost', 8085);
      await auth.useAuthEmulator('localhost', 9099);
    }
    return Backend._(db, auth);
  }

  CollectionReference<Map<String, dynamic>> get _projects => _db.collection('projects');

  CollectionReference<Map<String, dynamic>> get _leads => _db.collection('leads');

  // --- Site ---

  Stream<List<Project>> watchPublishedProjects() =>
      _projects.where('published', isEqualTo: true).snapshots().where((snapshot) => !snapshot.metadata.isFromCache).map(_toProjects);

  /// Uses a transaction because plain writes wait silently while offline; this one fails instead.
  Future<void> sendLead(LeadDraft draft) => _db.runTransaction((transaction) async {
    transaction.set(_leads.doc(), {...draft.toJson(), 'status': LeadStatus.fresh.value, 'createdAt': FieldValue.serverTimestamp()});
  }, maxAttempts: 1);

  // --- Dashboard ---

  Stream<User?> get user => _auth.authStateChanges();

  Future<void> signIn(String email, String password) => _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  Future<bool> isAdmin(String uid) async => (await _db.collection('admins').doc(uid).get()).exists;

  Stream<List<Project>> watchAllProjects() => _projects.snapshots().map(_toProjects);

  Stream<List<Lead>> watchLeads() => _leads
      .orderBy('createdAt', descending: true)
      .limit(500)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            Lead.fromJson(doc.id, doc.data(), (doc.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()),
        ],
      );

  Future<void> setLeadStatus(String id, LeadStatus status) => _leads.doc(id).update({'status': status.value});

  Future<void> deleteLead(String id) => _leads.doc(id).delete();

  Future<void> saveProject(Project project) => _projects.doc(project.id).set(project.toJson());

  Future<void> setPublished(String id, bool published) => _projects.doc(id).update({'published': published});

  Future<void> deleteProject(String id) => _projects.doc(id).delete();

  Future<void> importProjects(List<Project> projects) {
    final batch = _db.batch();
    for (final project in projects) {
      batch.set(_projects.doc(project.id), project.toJson());
    }
    return batch.commit();
  }

  /// Stores the position of each project in [ordered], writing only the ones that moved.
  Future<void> reorderProjects(List<Project> ordered) {
    final batch = _db.batch();
    for (final (index, project) in ordered.indexed) {
      if (project.order != index) batch.update(_projects.doc(project.id), {'order': index});
    }
    return batch.commit();
  }

  /// Sorted here rather than in the query, which would need a composite index.
  static List<Project> _toProjects(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final projects = <Project>[];
    for (final doc in snapshot.docs) {
      try {
        projects.add(Project.fromJson(doc.id, doc.data()));
      } catch (error) {
        debugPrint('Skipping malformed project ${doc.id}: $error');
      }
    }
    return projects..sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.name.compareTo(b.name));
  }
}
