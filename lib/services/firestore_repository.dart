import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:educonnect/data/models.dart';

class FirestoreRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get classes => _db.collection('classes');
  CollectionReference<Map<String, dynamic>> get assignments => _db.collection('assignments');
  CollectionReference<Map<String, dynamic>> get grades => _db.collection('grades');
  CollectionReference<Map<String, dynamic>> get attendance => _db.collection('attendance');
  CollectionReference<Map<String, dynamic>> get announcements => _db.collection('announcements');
  CollectionReference<Map<String, dynamic>> get messages => _db.collection('messages');
  CollectionReference<Map<String, dynamic>> get threads => _db.collection('threads');

  Future<void> saveFcmToken(String userId, String token) async {
    await users.doc(userId).set({'fcmToken': token}, SetOptions(merge: true));
  }

  Stream<List<Assignment>> assignmentsForClass(String classId) {
    return assignments
        .where('classId', isEqualTo: classId)
        .orderBy('dueDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return Assignment(
                id: doc.id,
                classId: data['classId'] ?? classId,
                teacherId: data['teacherId'] ?? '',
                title: data['title'] ?? '',
                description: data['description'] ?? '',
                dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
                resourceUrl: data['resourceUrl'] ?? '',
              );
            }).toList());
  }

  Future<void> createAssignment(Assignment assignment) async {
    await assignments.doc(assignment.id).set({
      'classId': assignment.classId,
      'teacherId': assignment.teacherId,
      'title': assignment.title,
      'description': assignment.description,
      'dueDate': Timestamp.fromDate(assignment.dueDate),
      'resourceUrl': assignment.resourceUrl,
      'submissions': assignment.submissions.map(
        (key, value) => MapEntry(key, {
          'studentId': value.studentId,
          'answer': value.answer,
          'submittedAt': Timestamp.fromDate(value.submittedAt),
          'status': value.status,
        }),
      ),
    });
  }

  Future<void> submitAssignment(String assignmentId, String studentId, String answer) async {
    await assignments.doc(assignmentId).set({
      'submissions.$studentId': {
        'studentId': studentId,
        'answer': answer,
        'submittedAt': Timestamp.fromDate(DateTime.now()),
        'status': 'ارسال‌شده',
      }
    }, SetOptions(merge: true));
  }

  Future<void> addGrade(Grade grade) async {
    await grades.doc(grade.id).set({
      'classId': grade.classId,
      'studentId': grade.studentId,
      'subject': grade.subject,
      'score': grade.score,
      'maxScore': grade.maxScore,
      'teacherId': grade.teacherId,
      'createdAt': Timestamp.fromDate(grade.createdAt),
    });
  }

  Future<void> saveAttendance(AttendanceRecord record) async {
    await attendance.doc(record.id).set({
      'classId': record.classId,
      'studentId': record.studentId,
      'date': Timestamp.fromDate(record.date),
      'status': record.status.name,
      'note': record.note,
    });
  }

  Future<void> createAnnouncement(Announcement announcement) async {
    await announcements.doc(announcement.id).set({
      'classId': announcement.classId,
      'teacherId': announcement.teacherId,
      'title': announcement.title,
      'body': announcement.body,
      'createdAt': Timestamp.fromDate(announcement.createdAt),
      'audience': announcement.audience,
    });
  }

  Future<void> sendMessage(Message message) async {
    await messages.doc(message.id).set({
      'threadId': message.threadId,
      'senderId': message.senderId,
      'text': message.text,
      'createdAt': Timestamp.fromDate(message.createdAt),
    });
  }
}
