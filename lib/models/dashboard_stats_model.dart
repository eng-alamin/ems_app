/// ── Safe parsing helpers ──────────────────────────────────────────────
/// Laravel/MySQL theke `decimal` column gulo (jemon total_amount, amount)
/// JSON e majhe majhe String hisebe ashe (e.g. "2500.00"), majhe majhe
/// num hisebe ashe. Sob shomoy `.toDouble()` / direct int cast direct
/// call korle `NoSuchMethodError` hote pare jodi value String hoy.
/// Tai ei duita helper diye SOB numeric field safely parse kora hocche.
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  return 0;
}

String _toStr(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

bool _toBool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return false;
}

/// Trend data (% change + up/down direction) - protytek stat-er sathe thake
class TrendData {
  final double percent;
  final String direction; // 'up' or 'down'

  TrendData({required this.percent, required this.direction});

  factory TrendData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TrendData(percent: 0, direction: 'up');
    return TrendData(
      percent: _toDouble(json['percent']),
      direction: json['direction'] ?? 'up',
    );
  }

  bool get isUp => direction == 'up';
}

class DashboardTotals {
  final int students;
  final int teachers;
  final int employees;
  final int classes;
  final int activeNotices;
  final int unreadMessages;

  DashboardTotals({
    required this.students,
    required this.teachers,
    required this.employees,
    required this.classes,
    required this.activeNotices,
    required this.unreadMessages,
  });

  factory DashboardTotals.fromJson(Map<String, dynamic> json) {
    return DashboardTotals(
      students: _toInt(json['students']),
      teachers: _toInt(json['teachers']),
      employees: _toInt(json['employees']),
      classes: _toInt(json['classes']),
      activeNotices: _toInt(json['active_notices']),
      unreadMessages: _toInt(json['unread_messages']),
    );
  }
}

class DashboardFinance {
  final double totalFeeCollected;
  final double totalFeeDue;
  final double totalFeeToday;
  final double totalDeposits;
  final double totalExpenses;
  final double accountBalance;

  DashboardFinance({
    required this.totalFeeCollected,
    required this.totalFeeDue,
    required this.totalFeeToday,
    required this.totalDeposits,
    required this.totalExpenses,
    required this.accountBalance,
  });

  factory DashboardFinance.fromJson(Map<String, dynamic> json) {
    return DashboardFinance(
      totalFeeCollected: _toDouble(json['total_fee_collected']),
      totalFeeDue: _toDouble(json['total_fee_due']),
      totalFeeToday: _toDouble(json['total_fee_today']),
      totalDeposits: _toDouble(json['total_deposits']),
      totalExpenses: _toDouble(json['total_expenses']),
      accountBalance: _toDouble(json['account_balance']),
    );
  }
}

class DashboardSalary {
  final double paidThisMonth;
  final double unpaidThisMonth;

  DashboardSalary({required this.paidThisMonth, required this.unpaidThisMonth});

  factory DashboardSalary.fromJson(Map<String, dynamic> json) {
    return DashboardSalary(
      paidThisMonth: _toDouble(json['paid_this_month']),
      unpaidThisMonth: _toDouble(json['unpaid_this_month']),
    );
  }
}

class DashboardAttendance {
  final int studentsPresentToday;
  final int studentsAbsentToday;
  final int employeesPresentToday;
  final double attendancePercent;

  DashboardAttendance({
    required this.studentsPresentToday,
    required this.studentsAbsentToday,
    required this.employeesPresentToday,
    required this.attendancePercent,
  });

  factory DashboardAttendance.fromJson(Map<String, dynamic> json) {
    return DashboardAttendance(
      studentsPresentToday: _toInt(json['students_present_today']),
      studentsAbsentToday: _toInt(json['students_absent_today']),
      employeesPresentToday: _toInt(json['employees_present_today']),
      attendancePercent: _toDouble(json['attendance_percent']),
    );
  }
}

class DashboardExams {
  final int upcoming;
  final int today;
  final int completed;

  DashboardExams({required this.upcoming, required this.today, required this.completed});

  factory DashboardExams.fromJson(Map<String, dynamic> json) {
    return DashboardExams(
      upcoming: _toInt(json['upcoming']),
      today: _toInt(json['today']),
      completed: _toInt(json['completed']),
    );
  }
}

class DashboardTrends {
  final TrendData students;
  final TrendData staffs;
  final TrendData teachers;
  final TrendData attendance;
  final TrendData admissions;
  final TrendData homework;
  final TrendData feeCollected;
  final TrendData feeToday;
  final TrendData feeDue;

  DashboardTrends({
    required this.students,
    required this.staffs,
    required this.teachers,
    required this.attendance,
    required this.admissions,
    required this.homework,
    required this.feeCollected,
    required this.feeToday,
    required this.feeDue,
  });

  factory DashboardTrends.fromJson(Map<String, dynamic> json) {
    return DashboardTrends(
      students: TrendData.fromJson(json['students']),
      staffs: TrendData.fromJson(json['staffs']),
      teachers: TrendData.fromJson(json['teachers']),
      attendance: TrendData.fromJson(json['attendance']),
      admissions: TrendData.fromJson(json['admissions']),
      homework: TrendData.fromJson(json['homework']),
      feeCollected: TrendData.fromJson(json['fee_collected']),
      feeToday: TrendData.fromJson(json['fee_today']),
      feeDue: TrendData.fromJson(json['fee_due']),
    );
  }
}

class RecentInvoice {
  final int id;
  final String invoiceNo;
  final String studentName;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String paymentStatus;
  final String invoiceDate;

  RecentInvoice({
    required this.id,
    required this.invoiceNo,
    required this.studentName,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueAmount,
    required this.paymentStatus,
    required this.invoiceDate,
  });

  factory RecentInvoice.fromJson(Map<String, dynamic> json) {
    return RecentInvoice(
      id: _toInt(json['id']),
      invoiceNo: _toStr(json['invoice_no']),
      studentName: _toStr(json['student_name']),
      totalAmount: _toDouble(json['total_amount']),
      paidAmount: _toDouble(json['paid_amount']),
      dueAmount: _toDouble(json['due_amount']),
      paymentStatus: _toStr(json['payment_status']),
      invoiceDate: _toStr(json['invoice_date']),
    );
  }
}

class RecentPayment {
  final int id;
  final String studentName;
  final double amount;
  final String paymentMethod;
  final String paymentDate;
  final String? paymentStatus;

  RecentPayment({
    required this.id,
    required this.studentName,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDate,
    this.paymentStatus,
  });

  factory RecentPayment.fromJson(Map<String, dynamic> json) {
    return RecentPayment(
      id: _toInt(json['id']),
      studentName: _toStr(json['student_name']),
      amount: _toDouble(json['amount']),
      paymentMethod: _toStr(json['payment_method']),
      paymentDate: _toStr(json['payment_date']),
      paymentStatus: json['payment_status'] == null ? null : _toStr(json['payment_status']),
    );
  }
}

class RecentNotice {
  final int id;
  final String title;
  final String audience;
  final String priority;
  final String publishedAt;

  RecentNotice({
    required this.id,
    required this.title,
    required this.audience,
    required this.priority,
    required this.publishedAt,
  });

  factory RecentNotice.fromJson(Map<String, dynamic> json) {
    return RecentNotice(
      id: _toInt(json['id']),
      title: _toStr(json['title']),
      audience: _toStr(json['audience']),
      priority: _toStr(json['priority']),
      publishedAt: _toStr(json['published_at']),
    );
  }
}

class RecentMessage {
  final int id;
  final String senderName;
  final String subject;
  final bool isRead;
  final String createdAt;

  RecentMessage({
    required this.id,
    required this.senderName,
    required this.subject,
    required this.isRead,
    required this.createdAt,
  });

  factory RecentMessage.fromJson(Map<String, dynamic> json) {
    return RecentMessage(
      id: _toInt(json['id']),
      senderName: _toStr(json['sender_name']),
      subject: _toStr(json['subject']),
      isRead: _toBool(json['is_read']),
      createdAt: _toStr(json['created_at']),
    );
  }
}

class RecentActivity {
  final int id;
  final String description;
  final String icon;
  final String createdAt;

  RecentActivity({
    required this.id,
    required this.description,
    required this.icon,
    required this.createdAt,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      id: _toInt(json['id']),
      description: _toStr(json['description']),
      icon: json['icon'] == null || _toStr(json['icon']).isEmpty
          ? 'notifications'
          : _toStr(json['icon']),
      createdAt: _toStr(json['created_at']),
    );
  }
}

class Birthday {
  final String name;
  final String role;

  Birthday({required this.name, required this.role});

  factory Birthday.fromJson(Map<String, dynamic> json) {
    return Birthday(
      name: _toStr(json['name']),
      role: _toStr(json['role']),
    );
  }
}

class MonthlyFeePoint {
  final String month;
  final double total;

  MonthlyFeePoint({required this.month, required this.total});

  factory MonthlyFeePoint.fromJson(Map<String, dynamic> json) {
    return MonthlyFeePoint(
      month: _toStr(json['month']),
      total: _toDouble(json['total']),
    );
  }
}

class DashboardStats {
  final DashboardTotals totals;
  final DashboardFinance finance;
  final DashboardSalary salary;
  final DashboardAttendance attendance;
  final int newAdmissionsThisMonth;
  final int pendingHomework;
  final DashboardExams exams;
  final double inventorySalesToday;
  final DashboardTrends trends;
  final List<RecentInvoice> recentInvoices;
  final List<RecentPayment> recentPayments;
  final List<RecentNotice> recentNotices;
  final List<RecentMessage> recentMessages;
  final List<RecentActivity> recentActivities;
  final List<Birthday> todayBirthdays;
  final List<MonthlyFeePoint> monthlyFeeChart;

  DashboardStats({
    required this.totals,
    required this.finance,
    required this.salary,
    required this.attendance,
    required this.newAdmissionsThisMonth,
    required this.pendingHomework,
    required this.exams,
    required this.inventorySalesToday,
    required this.trends,
    required this.recentInvoices,
    required this.recentPayments,
    required this.recentNotices,
    required this.recentMessages,
    required this.recentActivities,
    required this.todayBirthdays,
    required this.monthlyFeeChart,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totals: DashboardTotals.fromJson(json['totals'] ?? {}),
      finance: DashboardFinance.fromJson(json['finance'] ?? {}),
      salary: DashboardSalary.fromJson(json['salary'] ?? {}),
      attendance: DashboardAttendance.fromJson(json['attendance'] ?? {}),
      newAdmissionsThisMonth: _toInt(json['new_admissions_this_month']),
      pendingHomework: _toInt(json['pending_homework']),
      exams: DashboardExams.fromJson(json['exams'] ?? {}),
      inventorySalesToday: _toDouble(json['inventory_sales_today']),
      trends: DashboardTrends.fromJson(json['trends'] ?? {}),
      recentInvoices: (json['recent_invoices'] as List? ?? [])
          .map((e) => RecentInvoice.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentPayments: (json['recent_payments'] as List? ?? [])
          .map((e) => RecentPayment.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentNotices: (json['recent_notices'] as List? ?? [])
          .map((e) => RecentNotice.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentMessages: (json['recent_messages'] as List? ?? [])
          .map((e) => RecentMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentActivities: (json['recent_activities'] as List? ?? [])
          .map((e) => RecentActivity.fromJson(e as Map<String, dynamic>))
          .toList(),
      todayBirthdays: (json['today_birthdays'] as List? ?? [])
          .map((e) => Birthday.fromJson(e as Map<String, dynamic>))
          .toList(),
      monthlyFeeChart: (json['monthly_fee_chart'] as List? ?? [])
          .map((e) => MonthlyFeePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Sob module e mile kono data ache kina check kore (Empty state-er jonno)
  bool get isEmpty {
    return totals.students == 0 &&
        totals.teachers == 0 &&
        totals.employees == 0 &&
        totals.classes == 0 &&
        finance.totalFeeCollected == 0 &&
        finance.totalFeeDue == 0 &&
        recentInvoices.isEmpty &&
        recentPayments.isEmpty &&
        recentNotices.isEmpty;
  }
}