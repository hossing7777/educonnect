import 'package:educonnect/data/models.dart';

/// Contract for the production backend.
///
/// The current app uses [InMemoryBackend] so it runs without cloud setup.
/// Replace it with [FirebaseBackend] after adding Firebase configuration.
abstract class BackendService {
  Future<AppUser?> signIn({required String email, required String password});
  Future<void> signOut();
  Future<List<SchoolClass>> loadClasses(String userId, UserRole role);
  Future<List<Assignment>> loadAssignments({required String classId});
  Future<String> createAssignment(Assignment assignment);
  Future<void> submitAssignment({required String assignmentId, required String answer});
  Future<void> addGrade(Grade grade);
  Future<void> saveAttendance(AttendanceRecord record);
  Future<String> createAnnouncement(Announcement announcement);
  Future<List<Announcement>> loadAnnouncements({required String classId});
  Future<List<Message>> loadMessages({required String threadId});
  Future<void> sendMessage(Message message);
  Future<String> uploadFile({required String path, required List<int> bytes});
}

class InMemoryBackend implements BackendService {
  @override
  Future<AppUser?> signIn({required String email, required String password}) async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<List<SchoolClass>> loadClasses(String userId, UserRole role) async => [];

  @override
  Future<List<Assignment>> loadAssignments({required String classId}) async => [];

  @override
  Future<String> createAssignment(Assignment assignment) async => assignment.id;

  @override
  Future<void> submitAssignment({required String assignmentId, required String answer}) async {}

  @override
  Future<void> addGrade(Grade grade) async {}

  @override
  Future<void> saveAttendance(AttendanceRecord record) async {}

  @override
  Future<String> createAnnouncement(Announcement announcement) async => announcement.id;

  @override
  Future<List<Announcement>> loadAnnouncements({required String classId}) async => [];

  @override
  Future<List<Message>> loadMessages({required String threadId}) async => [];

  @override
  Future<void> sendMessage(Message message) async {}

  @override
  Future<String> uploadFile({required String path, required List<int> bytes}) async => '';
}
