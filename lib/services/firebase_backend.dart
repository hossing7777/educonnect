import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/services/backend_service.dart';

class FirebaseBackend implements BackendService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Future<AppUser?> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _db.collection('users').doc(credential.user!.uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      email: email,
      role: roleFromString(data['role'] ?? 'student'),
      classIds: List<String>.from(data['classIds'] ?? []),
      childIds: List<String>.from(data['childIds'] ?? []),
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<List<SchoolClass>> loadClasses(String userId, UserRole role) async {
    final snapshot = await _db.collection('classes').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SchoolClass(
        id: doc.id,
        name: data['name'] ?? '',
        grade: data['grade'] ?? '',
        teacherId: data['teacherId'] ?? '',
        studentIds: List<String>.from(data['studentIds'] ?? []),
      );
    }).toList();
  }

  @override
  Future<List<Assignment>> loadAssignments({required String classId}) async {
    final snapshot = await _db
        .collection('classes')
        .doc(classId)
        .collection('assignments')
        .orderBy('dueDate', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Assignment(
        id: doc.id,
        classId: classId,
        teacherId: data['teacherId'] ?? '',
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        dueDate: (data['dueDate'] as Timestamp).toDate(),
        resourceUrl: data['resourceUrl'] ?? '',
      );
    }).toList();
  }

  @override
  Future<String> createAssignment(Assignment assignment) async {
    final ref = _db.collection('classes').doc(assignment.classId).collection('assignments').doc();
    await ref.set({
      'teacherId': assignment.teacherId,
      'title': assignment.title,
      'description': assignment.description,
      'dueDate': Timestamp.fromDate(assignment.dueDate),
      'resourceUrl': assignment.resourceUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<void> submitAssignment({required String assignmentId, required String answer}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    // Resolve the class ID from the assignment document in production.
    throw UnimplementedError('Implement class lookup and submission write.');
  }

  @override
  Future<void> addGrade(Grade grade) async {
    await _db.collection('grades').add({
      'classId': grade.classId,
      'studentId': grade.studentId,
      'subject': grade.subject,
      'score': grade.score,
      'maxScore': grade.maxScore,
      'teacherId': grade.teacherId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> saveAttendance(AttendanceRecord record) async {
    await _db.collection('attendance').add({
      'classId': record.classId,
      'studentId': record.studentId,
      'date': Timestamp.fromDate(record.date),
      'status': record.status.name,
      'note': record.note,
    });
  }

  @override
  Future<String> createAnnouncement(Announcement announcement) async {
    final ref = _db.collection('announcements').doc();
    await ref.set({
      'classId': announcement.classId,
      'teacherId': announcement.teacherId,
      'title': announcement.title,
      'body': announcement.body,
      'audience': announcement.audience,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<List<Announcement>> loadAnnouncements({required String classId}) async {
    final snapshot = await _db
        .collection('announcements')
        .where('classId', isEqualTo: classId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Announcement(
        id: doc.id,
        classId: classId,
        teacherId: data['teacherId'] ?? '',
        title: data['title'] ?? '',
        body: data['body'] ?? '',
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        audience: data['audience'] ?? 'همه',
      );
    }).toList();
  }

  @override
  Future<List<Message>> loadMessages({required String threadId}) async {
    final snapshot = await _db
        .collection('threads')
        .doc(threadId)
        .collection('messages')
        .orderBy('createdAt')
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Message(
        id: doc.id,
        threadId: threadId,
        senderId: data['senderId'] ?? '',
        text: data['text'] ?? '',
        createdAt: (data['createdAt'] as Timestamp).toDate(),
      );
    }).toList();
  }

  @override
  Future<void> sendMessage(Message message) async {
    await _db
        .collection('threads')
        .doc(message.threadId)
        .collection('messages')
        .add({
      'senderId': message.senderId,
      'text': message.text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<String> uploadFile({required String path, required List<int> bytes}) async {
    final ref = _storage.ref().child(path);
    await ref.putData(bytes);
    return await ref.getDownloadURL();
  }
}
