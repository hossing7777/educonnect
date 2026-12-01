import 'package:flutter/material.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/services/backend_service.dart';
import 'package:educonnect/services/notification_service.dart';

class AppState extends ChangeNotifier {
  AppState({BackendService? backend, NotificationService? notifications})
      : backend = backend ?? InMemoryBackend(),
        notificationService = notifications ?? NotificationService();

  final BackendService backend;
  final NotificationService notificationService;

  final Map<String, AppUser> _users = {};
  final Map<String, SchoolClass> _classes = {};
  final List<Assignment> _assignments = [];
  final List<Grade> _grades = [];
  final List<AttendanceRecord> _attendance = [];
  final List<Announcement> _announcements = [];
  final List<Message> _messages = [];
  final List<MessageThread> _threads = [];
  final List<AppNotification> _notifications = [];

  AppUser? currentUser;
  bool cloudSyncEnabled = false;

  static AppStateScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.state;
  }

  AppUser? userById(String id) => _users[id];
  List<SchoolClass> get classes => _classes.values.toList();
  List<Assignment> get assignments => List.unmodifiable(_assignments);
  List<Grade> get grades => List.unmodifiable(_grades);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  List<MessageThread> get threads => List.unmodifiable(_threads);
  List<AppNotification> notificationsFor(String userId) =>
      _notifications.where((n) => n.userId == userId).toList();

  SchoolClass classById(String id) => _classes[id]!;

  List<Assignment> assignmentsForUser(AppUser user) {
    if (user.role == UserRole.teacher) {
      return _assignments.where((a) => a.teacherId == user.id).toList();
    }
    final classIds = user.role == UserRole.student ? user.classIds : _childClassIds(user);
    return _assignments.where((a) => classIds.contains(a.classId)).toList();
  }

  List<Grade> gradesForUser(AppUser user) {
    if (user.role == UserRole.teacher) {
      return _grades.where((g) => g.teacherId == user.id).toList();
    }
    final ids = user.role == UserRole.student ? [user.id] : user.childIds;
    return _grades.where((g) => ids.contains(g.studentId)).toList();
  }

  List<AttendanceRecord> attendanceForUser(AppUser user) {
    if (user.role == UserRole.teacher) {
      return _attendance.where((a) => a.classId == (user.classIds.firstOrNull ?? '')).toList();
    }
    final ids = user.role == UserRole.student ? [user.id] : user.childIds;
    return _attendance.where((a) => ids.contains(a.studentId)).toList();
  }

  List<Announcement> announcementsForUser(AppUser user) {
    final classIds = user.role == UserRole.teacher
        ? user.classIds
        : user.role == UserRole.student
            ? user.classIds
            : _childClassIds(user);
    return _announcements.where((a) => classIds.contains(a.classId)).toList();
  }

  List<MessageThread> threadsForUser(AppUser user) {
    return _threads.where((t) => t.participantIds.contains(user.id)).toList();
  }

  List<Message> messagesInThread(String threadId) {
    return _messages.where((m) => m.threadId == threadId).toList();
  }

  List<String> _childClassIds(AppUser parent) {
    return parent.childIds
        .expand((childId) => _users[childId]?.classIds ?? <String>[])
        .toSet()
        .toList();
  }

  Future<bool> login(String email, String password) async {
    if (!cloudSyncEnabled) {
      if (password != '123456') return false;
      final user = _users.values.where((u) => u.email == email).firstOrNull;
      if (user == null) return false;
      currentUser = user;
      notifyListeners();
      return true;
    }
    final user = await backend.signIn(email: email, password: password);
    if (user == null) return false;
    currentUser = user;
    await notificationService.initialize();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    if (cloudSyncEnabled) await backend.signOut();
    currentUser = null;
    notifyListeners();
  }

  String createAssignment({
    required String classId,
    required String title,
    required String description,
    required DateTime dueDate,
    String resourceUrl = '',
  }) {
    final id = 'a${_assignments.length + 1}';
    final assignment = Assignment(
      id: id,
      classId: classId,
      teacherId: currentUser!.id,
      title: title,
      description: description,
      dueDate: dueDate,
      resourceUrl: resourceUrl,
    );
    _assignments.add(assignment);
    if (cloudSyncEnabled) {
      backend.createAssignment(assignment);
    }
    final schoolClass = _classes[classId]!;
    for (final studentId in schoolClass.studentIds) {
      _pushNotification(studentId, 'تکلیف جدید', title);
      final parent = _users.values.where((u) => u.childIds.contains(studentId)).firstOrNull;
      if (parent != null) _pushNotification(parent.id, 'تکلیف جدید', title);
    }
    notifyListeners();
    return id;
  }

  void submitAssignment(String assignmentId, String answer) {
    final index = _assignments.indexWhere((a) => a.id == assignmentId);
    if (index < 0 || currentUser == null) return;
    final old = _assignments[index];
    final submission = AssignmentSubmission(
      studentId: currentUser!.id,
      answer: answer,
      submittedAt: DateTime.now(),
    );
    final submissions = {...old.submissions, currentUser!.id: submission};
    _assignments[index] = Assignment(
      id: old.id,
      classId: old.classId,
      teacherId: old.teacherId,
      title: old.title,
      description: old.description,
      dueDate: old.dueDate,
      resourceUrl: old.resourceUrl,
      submissions: submissions,
    );
    if (cloudSyncEnabled) {
      backend.submitAssignment(assignmentId: assignmentId, answer: answer);
    }
    _pushNotification(old.teacherId, 'پاسخ تکلیف', 'پاسخ «${old.title}» ثبت شد.');
    notifyListeners();
  }

  void addGrade({
    required String classId,
    required String studentId,
    required String subject,
    required double score,
    required double maxScore,
  }) {
    final grade = Grade(
      id: 'g${_grades.length + 1}',
      classId: classId,
      studentId: studentId,
      subject: subject,
      score: score,
      maxScore: maxScore,
      teacherId: currentUser!.id,
      createdAt: DateTime.now(),
    );
    _grades.add(grade);
    if (cloudSyncEnabled) backend.addGrade(grade);
    _pushNotification(studentId, 'نمرهٔ جدید', '$subject: $score از $maxScore');
    final parent = _users.values.where((u) => u.childIds.contains(studentId)).firstOrNull;
    if (parent != null) _pushNotification(parent.id, 'نمرهٔ جدید', '$subject: $score از $maxScore');
    notifyListeners();
  }

  void saveAttendance({
    required String classId,
    required String studentId,
    required AttendanceStatus status,
    String note = '',
  }) {
    final existing = _attendance.indexWhere(
      (a) => a.studentId == studentId && _sameDay(a.date, DateTime.now()),
    );
    final record = AttendanceRecord(
      id: existing >= 0 ? _attendance[existing].id : 'at${_attendance.length + 1}',
      classId: classId,
      studentId: studentId,
      date: DateTime.now(),
      status: status,
      note: note,
    );
    if (existing >= 0) {
      _attendance[existing] = record;
    } else {
      _attendance.add(record);
    }
    if (cloudSyncEnabled) backend.saveAttendance(record);
    notifyListeners();
  }

  void createAnnouncement({
    required String classId,
    required String title,
    required String body,
    String audience = 'همه',
  }) {
    final announcement = Announcement(
      id: 'an${_announcements.length + 1}',
      classId: classId,
      teacherId: currentUser!.id,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      audience: audience,
    );
    _announcements.add(announcement);
    if (cloudSyncEnabled) backend.createAnnouncement(announcement);
    final schoolClass = _classes[classId]!;
    for (final studentId in schoolClass.studentIds) {
      if (audience == 'همه' || audience == 'دانش‌آموزان') {
        _pushNotification(studentId, 'اطلاعیه', title);
      }
      final parent = _users.values.where((u) => u.childIds.contains(studentId)).firstOrNull;
      if (parent != null && (audience == 'همه' || audience == 'والدین')) {
        _pushNotification(parent.id, 'اطلاعیه', title);
      }
    }
    notifyListeners();
  }

  String openThreadWith(String otherUserId) {
    final current = currentUser!;
    final existing = _threads.where((t) =>
        t.participantIds.contains(current.id) && t.participantIds.contains(otherUserId)).firstOrNull;
    if (existing != null) return existing.id;
    final id = 't${_threads.length + 1}';
    _threads.add(MessageThread(
      id: id,
      participantIds: [current.id, otherUserId],
      title: _users[otherUserId]?.name ?? 'گفتگو',
    ));
    notifyListeners();
    return id;
  }

  void sendMessage(String threadId, String text) {
    if (text.trim().isEmpty || currentUser == null) return;
    final message = Message(
      id: 'm${_messages.length + 1}',
      threadId: threadId,
      senderId: currentUser!.id,
      text: text.trim(),
      createdAt: DateTime.now(),
    );
    _messages.add(message);
    if (cloudSyncEnabled) backend.sendMessage(message);
    final thread = _threads.firstWhere((t) => t.id == threadId);
    for (final participant in thread.participantIds) {
      if (participant != currentUser!.id) {
        _pushNotification(participant, 'پیام جدید', text.trim());
      }
    }
    notifyListeners();
  }

  void _pushNotification(String userId, String title, String body) {
    _notifications.add(AppNotification(
      id: 'n${_notifications.length + 1}',
      userId: userId,
      title: title,
      body: body,
      createdAt: DateTime.now(),
    ));
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _seed() {
    const teacher = AppUser(
      id: 'u1',
      name: 'خانم رضایی',
      email: 'teacher@edu.ir',
      role: UserRole.teacher,
      classIds: ['c1'],
    );
    const student = AppUser(
      id: 'u2',
      name: 'علی محمدی',
      email: 'student@edu.ir',
      role: UserRole.student,
      classIds: ['c1'],
    );
    const parent = AppUser(
      id: 'u3',
      name: 'آقای محمدی',
      email: 'parent@edu.ir',
      role: UserRole.parent,
      childIds: ['u2', 'u4'],
    );
    const student2 = AppUser(
      id: 'u4',
      name: 'سارا محمدی',
      email: 'student2@edu.ir',
      role: UserRole.student,
      classIds: ['c1'],
    );
    const school = AppUser(
      id: 'u5',
      name: 'اداره مدرسه',
      email: 'school@edu.ir',
      role: UserRole.school,
    );
    _users.addAll({
      teacher.id: teacher,
      student.id: student,
      parent.id: parent,
      student2.id: student2,
      school.id: school,
    });
    _classes['c1'] = const SchoolClass(
      id: 'c1',
      name: 'پایهٔ هفتم - کلاس A',
      grade: 'هفتم',
      teacherId: 'u1',
      studentIds: ['u2'],
    );
    _assignments.add(Assignment(
      id: 'a1',
      classId: 'c1',
      teacherId: 'u1',
      title: 'تمرین ریاضی فصل ۳',
      description: 'تمرین‌های ۱ تا ۱۰ صفحهٔ ۴۵ را حل کنید.',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      resourceUrl: 'https://example.com/math.pdf',
    ));
    _grades.add(const Grade(
      id: 'g1',
      classId: 'c1',
      studentId: 'u2',
      subject: 'ریاضی',
      score: 18,
      maxScore: 20,
      teacherId: 'u1',
      createdAt: DateTime.now(),
    ));
    _attendance.add(AttendanceRecord(
      id: 'at1',
      classId: 'c1',
      studentId: 'u2',
      date: DateTime.now(),
      status: AttendanceStatus.present,
    ));
    _announcements.add(Announcement(
      id: 'an1',
      classId: 'c1',
      teacherId: 'u1',
      title: 'جلسهٔ اولیا و مربیان',
      body: 'جلسهٔ اولیا روز پنجشنبه ساعت ۱۷ برگزار می‌شود.',
      createdAt: DateTime.now(),
    ));
    const threadId = 't1';
    _threads.add(const MessageThread(
      id: threadId,
      participantIds: ['u1', 'u2'],
      title: 'گفتگو با خانم رضایی',
    ));
    _messages.add(Message(
      id: 'm1',
      threadId: threadId,
      senderId: 'u1',
      text: 'سلام علی، تکلیف ریاضی را فراموش نکن.',
      createdAt: DateTime.now(),
    ));
  }

  AppState() {
    _seed();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  AppState get state => notifier!;
}
