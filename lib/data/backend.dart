import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../models/visit.dart';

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

  CollectionReference<Map<String, dynamic>> _visits(VisitKind kind) => _db.collection(switch (kind) {
    VisitKind.visit => 'visits',
    VisitKind.projectView => 'projectViews',
  });

  // --- Site ---

  Stream<List<Project>> watchPublishedProjects() =>
      _projects.where('published', isEqualTo: true).snapshots().where((snapshot) => !snapshot.metadata.isFromCache).map(_toProjects);

  /// Uses a transaction because plain writes wait silently while offline; this one fails instead.
  Future<void> sendLead(LeadDraft draft) => _db.runTransaction((transaction) async {
    transaction.set(_leads.doc(), {...draft.toJson(), 'status': LeadStatus.fresh.value, 'createdAt': FieldValue.serverTimestamp()});
  }, maxAttempts: 1);

  /// A plain write: it is sent in the background and needs no answer.
  Future<void> recordVisit(VisitKind kind, Map<String, dynamic> data) =>
      _visits(kind).add({...data, 'createdAt': FieldValue.serverTimestamp()});

  // --- Dashboard ---

  String? get uid => _auth.currentUser?.uid;

  String? get email => _auth.currentUser?.email;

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
      .map((snapshot) => [for (final doc in snapshot.docs) _toLead(doc.id, doc.data())]);

  /// A lead you add yourself, e.g. from a call. Returns its id.
  Future<String> addLead(LeadDraft draft, LeadStatus status) async {
    final doc = _leads.doc();
    await doc.set({...draft.toJson(), 'status': status.value, 'createdAt': FieldValue.serverTimestamp()});
    return doc.id;
  }

  /// Replaces a lead's details; answers left empty are removed. Its date stays.
  Future<void> updateLead(String id, LeadDraft draft, LeadStatus status) {
    final json = draft.toJson();
    const optional = ['need', 'budget', 'timeline', 'phone', 'company', 'projectName', 'source'];
    return _leads.doc(id).update({
      ...json,
      for (final key in optional)
        if (!json.containsKey(key)) key: FieldValue.delete(),
      'status': status.value,
    });
  }

  /// One lead, kept up to date. Null once it is deleted.
  Stream<Lead?> watchLead(String id) => _leads.doc(id).snapshots().map((doc) {
    final data = doc.data();
    if (data == null) return null;
    return _toLead(doc.id, data);
  });

  static DateTime? _readTime(Object? value) => value is Timestamp ? value.toDate() : null;

  static Lead _toLead(String id, Map<String, dynamic> data) =>
      Lead.fromJson(id, data, _readTime(data['createdAt']) ?? DateTime.now(), readTime: _readTime);

  /// Moving into a stage like "Contacted" also records when you were last in touch.
  Future<void> setLeadStatus(String id, LeadStatus status) =>
      _leads.doc(id).update({'status': status.value, if (status.meansContact) 'lastContactAt': FieldValue.serverTimestamp()});

  /// Records that you were in touch today, without changing the stage.
  Future<void> logLeadContact(String id) => _leads.doc(id).update({'lastContactAt': FieldValue.serverTimestamp()});

  /// Saves the plan for a lead; anything left empty is removed.
  Future<void> setLeadFollowUp(String id, LeadFollowUp followUp) => _leads.doc(id).update({
    'priority': followUp.priority.value,
    'nextAction': followUp.nextAction ?? FieldValue.delete(),
    'followUpAt': switch (followUp.dueOn) {
      final DateTime day => Timestamp.fromDate(day),
      null => FieldValue.delete(),
    },
    'notes': followUp.notes ?? FieldValue.delete(),
    'lostReason': followUp.lostReason ?? FieldValue.delete(),
  });

  Future<void> deleteLead(String id) => _leads.doc(id).delete();

  Future<void> saveProject(Project project) => _projects.doc(project.id).set(project.toJson());

  Future<void> setPublished(String id, bool published) => _projects.doc(id).update({'published': published});

  /// Also sets the older in-progress flag, so the two never disagree.
  Future<void> setProjectStatus(String id, ProjectStatus status) =>
      _projects.doc(id).update({'status': status.value, 'inProgress': status == ProjectStatus.inProgress});

  Future<void> deleteProject(String id) => _projects.doc(id).delete();

  Future<void> importProjects(List<Project> projects) {
    final batch = _db.batch();
    for (final project in projects) {
      batch.set(_projects.doc(project.id), project.toJson());
    }
    return batch.commit();
  }

  /// Copies the summary, description, links, screenshots and tech stack of each of [projects] onto the
  /// record with the same id, keeping its name, order, status, visibility and featured flag.
  Future<void> updateProjectDetails(Iterable<Project> projects) {
    final batch = _db.batch();
    for (final project in projects) {
      batch.update(_projects.doc(project.id), {
        'summary': project.summary,
        'description': project.description,
        'links': project.links,
        'screenshots': project.screenshots,
        'techStack': project.techStack,
      });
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

  /// Newest first. Single-field queries, so no index is needed.
  Stream<List<Visit>> watchVisits(VisitKind kind, DateTime since, {int limit = 5000}) => _visits(kind)
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            Visit.fromJson(doc.id, kind, doc.data(), (doc.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()),
        ],
      );

  /// Deletes up to [limit] records older than [before] and returns how many went.
  Future<int> deleteVisitsBefore(VisitKind kind, DateTime before, {int limit = 400}) async {
    final old = await _visits(kind).where('createdAt', isLessThan: Timestamp.fromDate(before)).limit(limit).get();
    final batch = _db.batch();
    for (final doc in old.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    return old.size;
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
