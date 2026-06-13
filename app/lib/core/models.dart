class Paged<T> {
  const Paged({required this.items, required this.meta});

  final List<T> items;
  final PageMeta meta;
}

class PageMeta {
  const PageMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PageMeta.fromJson(Map<String, dynamic>? json) {
    return PageMeta(
      page: json?['page'] as int? ?? 1,
      limit: json?['limit'] as int? ?? 20,
      total: json?['total'] as int? ?? 0,
      totalPages: json?['total_pages'] as int? ?? 0,
    );
  }

  final int page;
  final int limit;
  final int total;
  final int totalPages;
}

class Profile {
  const Profile({required this.id, required this.email, this.displayName});

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      displayName: json['display_name'] as String?,
    );
  }

  final String id;
  final String email;
  final String? displayName;
}

class Course {
  const Course({
    required this.id,
    required this.courseName,
    this.courseCode,
    this.semester,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      courseName: json['course_name'] as String? ?? '',
      courseCode: json['course_code'] as String?,
      semester: json['semester'] as String?,
    );
  }

  final String id;
  final String courseName;
  final String? courseCode;
  final String? semester;
}

class Deadline {
  const Deadline({
    required this.id,
    required this.courseId,
    required this.title,
    required this.dueDate,
    required this.status,
    required this.priority,
    this.description,
    this.submissionLink,
    this.course,
  });

  factory Deadline.fromJson(Map<String, dynamic> json) {
    return Deadline(
      id: json['id'] as String,
      courseId: json['course_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      dueDate: DateTime.parse(json['due_date'] as String),
      status: json['status'] as String? ?? 'Not Started',
      priority: json['priority'] as String? ?? 'Medium',
      description: json['description'] as String?,
      submissionLink: json['submission_link'] as String?,
      course: json['course'] == null
          ? null
          : Course.fromJson(json['course'] as Map<String, dynamic>),
    );
  }

  final String id;
  final String courseId;
  final String title;
  final DateTime dueDate;
  final String status;
  final String priority;
  final String? description;
  final String? submissionLink;
  final Course? course;
}

class Reminder {
  const Reminder({
    required this.id,
    required this.deadlineId,
    required this.reminderTime,
    required this.sentStatus,
    this.deadline,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      deadlineId: json['deadline_id'] as String,
      reminderTime: DateTime.parse(json['reminder_time'] as String),
      sentStatus: json['sent_status'] as String? ?? 'pending',
      deadline: json['deadline'] == null
          ? null
          : DeadlineSummary.fromJson(json['deadline'] as Map<String, dynamic>),
    );
  }

  final String id;
  final String deadlineId;
  final DateTime reminderTime;
  final String sentStatus;
  final DeadlineSummary? deadline;
}

class DeadlineSummary {
  const DeadlineSummary({
    required this.id,
    required this.title,
    required this.dueDate,
  });

  factory DeadlineSummary.fromJson(Map<String, dynamic> json) {
    return DeadlineSummary(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      dueDate: DateTime.parse(json['due_date'] as String),
    );
  }

  final String id;
  final String title;
  final DateTime dueDate;
}

class WeeklyDashboard {
  const WeeklyDashboard({
    required this.weekStart,
    required this.weekEnd,
    required this.summary,
    required this.deadlines,
  });

  factory WeeklyDashboard.fromJson(Map<String, dynamic> json) {
    return WeeklyDashboard(
      weekStart: json['week_start'] as String,
      weekEnd: json['week_end'] as String,
      summary: DashboardSummary.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      deadlines: (json['deadlines'] as List<dynamic>? ?? [])
          .map((item) => Deadline.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final String weekStart;
  final String weekEnd;
  final DashboardSummary summary;
  final List<Deadline> deadlines;
}

class DashboardSummary {
  const DashboardSummary({
    required this.total,
    required this.notStarted,
    required this.inProgress,
    required this.submitted,
    required this.overdue,
    required this.highPriority,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      total: json['total'] as int? ?? 0,
      notStarted: json['not_started'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      submitted: json['submitted'] as int? ?? 0,
      overdue: json['overdue'] as int? ?? 0,
      highPriority: json['high_priority'] as int? ?? 0,
    );
  }

  final int total;
  final int notStarted;
  final int inProgress;
  final int submitted;
  final int overdue;
  final int highPriority;
}
