import 'package:flutter/foundation.dart';

enum UserRole { teacher, student, parent, school }

UserRole roleFromString(String value) {
  return UserRole.values.firstWhere((r) => r.name == value, orElse: () => UserRole.student);
}

String roleLabel(UserRole role) {
  switch (role) {
    case UserRole.teacher:
      return 'معلم';
    case UserRole.student:
      return 'دانش‌آموز';
    case UserRole.parent:
      return 'والد';
    case UserRole.school:
      return 'مدرسه';
  }
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final List<String> classIds;
  final List<String> childIds;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.classIds = const [],
    this.childIds = const [],
  });
}

class SchoolClass {
  final String id;
  final String name;
  final String grade;
  final String teacherId;
  final List<String> studentIds;

  const SchoolClass({
    required this.id,
    required this.name,
    required this.grade,
    required this.teacherId,
    required this.studentIds,
  });
}

class Assignment {
  final String id;
  final String classId;
  final String teacherId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String resourceUrl;
  final Map<String, AssignmentSubmission> submissions;

  const Assignment({
    required this.id,
    required this.classId,
    required this.teacherId,
    required this.title,
    required this.description,
    required this.dueDate,
    this.resourceUrl = '',
    this.submissions = const {},
  });
}

class AssignmentSubmission {
  final String studentId;
  final String answer;
  final DateTime submittedAt;
  final String status;

  const AssignmentSubmission({
    required this.studentId,
    required this.answer,
    required this.submittedAt,
    this.status = 'ارسال‌شده',
  });
}

class Grade {
  final String id;
  final String classId;
  final String studentId;
  final String subject;
  final double score;
  final double maxScore;
  final String teacherId;
  final DateTime createdAt;

  const Grade({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.teacherId,
    required this.createdAt,
  });

  double get percent => maxScore == 0 ? 0 : (score / maxScore) * 100;
}

enum AttendanceStatus { present, absent, late }

AttendanceStatus attendanceFromString(String value) {
  return AttendanceStatus.values.firstWhere((s) => s.name == value, orElse: () => AttendanceStatus.present);
}

String attendanceLabel(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.present:
      return 'حاضر';
    case AttendanceStatus.absent:
      return 'غایب';
    case AttendanceStatus.late:
      return 'تأخیر';
  }
}

class AttendanceRecord {
  final String id;
  final String classId;
  final String studentId;
  final DateTime date;
  final AttendanceStatus status;
  final String note;

  const AttendanceRecord({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.date,
    required this.status,
    this.note = '',
  });
}

class Announcement {
  final String id;
  final String classId;
  final String teacherId;
  final String title;
  final String body;
  final DateTime createdAt;
  final String audience;

  const Announcement({
    required this.id,
    required this.classId,
    required this.teacherId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.audience = 'همه',
  });
}

class Message {
  final String id;
  final String threadId;
  final String senderId;
  final String text;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });
}

class MessageThread {
  final String id;
  final List<String> participantIds;
  final String title;

  const MessageThread({
    required this.id,
    required this.participantIds,
    required this.title,
  });
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
  });
}
