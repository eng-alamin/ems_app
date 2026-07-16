import 'package:flutter/material.dart';
import '../../widgets/drawers/admin_drawer.dart';
import '../../widgets/dashboard/stat_card.dart';
import '../../widgets/dashboard/trend_badge.dart';
import '../../widgets/dashboard/section_title.dart';
import '../../widgets/dashboard/monthly_fee_chart.dart';
import '../../models/dashboard_stats_model.dart';
import '../../services/dashboard_service.dart';
import '../../utils/formatters.dart';

enum _DashboardStatus { loading, error, empty, success }

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final DashboardService _service = DashboardService();

  _DashboardStatus _status = _DashboardStatus.loading;
  DashboardStats? _stats;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _status = _DashboardStatus.loading);

    try {
      final stats = await _service.getStats();
      setState(() {
        _stats = stats;
        _status = stats.isEmpty ? _DashboardStatus.empty : _DashboardStatus.success;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _status = _DashboardStatus.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      drawer: const AdminDrawer(currentRoute: 'admin/dashboard'),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_status) {
      case _DashboardStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case _DashboardStatus.error:
        return _ErrorState(message: _errorMessage, onRetry: _loadStats);

      case _DashboardStatus.empty:
        return const _EmptyState();

      case _DashboardStatus.success:
        return _SuccessState(stats: _stats!);
    }
  }
}

class _SuccessState extends StatelessWidget {
  final DashboardStats stats;

  const _SuccessState({required this.stats});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = stats.totals;
    final finance = stats.finance;
    final salary = stats.salary;
    final attendance = stats.attendance;
    final exams = stats.exams;
    final trends = stats.trends;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Welcome, Admin!',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Apnar institution-er overall summary',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),

        // ── Overview ──────────────────────────────────────────────────────
        const SectionTitle(title: 'Overview', icon: Icons.dashboard_outlined),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(
              label: 'Students',
              value: Formatters.number(totals.students),
              icon: Icons.school,
              color: Colors.blue,
              trailing: TrendBadge(trend: trends.students),
            ),
            StatCard(
              label: 'Teachers',
              value: Formatters.number(totals.teachers),
              icon: Icons.person,
              color: Colors.indigo,
              trailing: TrendBadge(trend: trends.teachers),
            ),
            StatCard(
              label: 'Employees',
              value: Formatters.number(totals.employees),
              icon: Icons.badge,
              color: Colors.deepPurple,
              trailing: TrendBadge(trend: trends.staffs),
            ),
            StatCard(
              label: 'Classes',
              value: Formatters.number(totals.classes),
              icon: Icons.class_,
              color: Colors.brown,
            ),
            StatCard(
              label: 'Active Notices',
              value: Formatters.number(totals.activeNotices),
              icon: Icons.campaign,
              color: Colors.orange,
            ),
            StatCard(
              label: 'Unread Messages',
              value: Formatters.number(totals.unreadMessages),
              icon: Icons.mail,
              color: Colors.pink,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Finance ───────────────────────────────────────────────────────
        const SectionTitle(title: 'Finance', icon: Icons.account_balance_wallet_outlined),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(
              label: 'Fee Collected',
              value: Formatters.currency(finance.totalFeeCollected),
              icon: Icons.payments,
              color: Colors.green,
              trailing: TrendBadge(trend: trends.feeCollected),
            ),
            StatCard(
              label: 'Fee Due',
              value: Formatters.currency(finance.totalFeeDue),
              icon: Icons.receipt_long,
              color: Colors.red,
              trailing: TrendBadge(trend: trends.feeDue),
            ),
            StatCard(
              label: 'Collected Today',
              value: Formatters.currency(finance.totalFeeToday),
              icon: Icons.today,
              color: Colors.teal,
              trailing: TrendBadge(trend: trends.feeToday),
            ),
            StatCard(
              label: 'Account Balance',
              value: Formatters.currency(finance.accountBalance),
              icon: Icons.account_balance,
              color: Colors.blueGrey,
            ),
            StatCard(
              label: 'Deposits',
              value: Formatters.currency(finance.totalDeposits),
              icon: Icons.savings,
              color: Colors.cyan,
            ),
            StatCard(
              label: 'Expenses',
              value: Formatters.currency(finance.totalExpenses),
              icon: Icons.money_off,
              color: Colors.deepOrange,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Salary ────────────────────────────────────────────────────────
        const SectionTitle(title: 'Salary (This Month)', icon: Icons.payments_outlined),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Paid',
                value: Formatters.currency(salary.paidThisMonth),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Unpaid',
                value: Formatters.currency(salary.unpaidThisMonth),
                icon: Icons.pending,
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Attendance Today ──────────────────────────────────────────────
        const SectionTitle(title: 'Attendance (Today)', icon: Icons.fingerprint),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(
              label: 'Students Present',
              value: Formatters.number(attendance.studentsPresentToday),
              icon: Icons.how_to_reg,
              color: Colors.green,
            ),
            StatCard(
              label: 'Students Absent',
              value: Formatters.number(attendance.studentsAbsentToday),
              icon: Icons.person_off,
              color: Colors.red,
            ),
            StatCard(
              label: 'Employees Present',
              value: Formatters.number(attendance.employeesPresentToday),
              icon: Icons.badge,
              color: Colors.blue,
            ),
            StatCard(
              label: 'Attendance %',
              value: '${attendance.attendancePercent}%',
              icon: Icons.percent,
              color: Colors.purple,
              trailing: TrendBadge(trend: trends.attendance),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Exams & Homework ──────────────────────────────────────────────
        const SectionTitle(title: 'Exams & Homework', icon: Icons.edit_note),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(
              label: 'Upcoming Exams',
              value: Formatters.number(exams.upcoming),
              icon: Icons.upcoming,
              color: Colors.indigo,
            ),
            StatCard(
              label: 'Today\'s Exams',
              value: Formatters.number(exams.today),
              icon: Icons.today,
              color: Colors.orange,
            ),
            StatCard(
              label: 'Completed Exams',
              value: Formatters.number(exams.completed),
              icon: Icons.task_alt,
              color: Colors.green,
            ),
            StatCard(
              label: 'Pending Homework',
              value: Formatters.number(stats.pendingHomework),
              icon: Icons.assignment_late,
              color: Colors.red,
              trailing: TrendBadge(trend: trends.homework),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Monthly Fee Chart ─────────────────────────────────────────────
        const SectionTitle(title: 'Monthly Fee Collection (Last 6 Months)', icon: Icons.bar_chart),
        _SectionCard(child: MonthlyFeeChart(data: stats.monthlyFeeChart)),
        const SizedBox(height: 24),

        // ── Recent Invoices ───────────────────────────────────────────────
        if (stats.recentInvoices.isNotEmpty) ...[
          const SectionTitle(title: 'Recent Invoices', icon: Icons.receipt),
          _SectionCard(
            child: Column(
              children: stats.recentInvoices
                  .map((invoice) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(invoice.studentName),
                        subtitle: Text('${invoice.invoiceNo} | ${invoice.invoiceDate}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(invoice.totalAmount),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              invoice.paymentStatus,
                              style: TextStyle(
                                fontSize: 12,
                                color: invoice.paymentStatus.toLowerCase() == 'paid'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // ── Recent Notices ────────────────────────────────────────────────
        if (stats.recentNotices.isNotEmpty) ...[
          const SectionTitle(title: 'Recent Notices', icon: Icons.campaign_outlined),
          _SectionCard(
            child: Column(
              children: stats.recentNotices
                  .map((notice) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notifications_outlined),
                        title: Text(notice.title),
                        subtitle: Text('${notice.audience} | ${notice.priority}'),
                        trailing: Text(
                          notice.publishedAt,
                          style: theme.textTheme.bodySmall,
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // ── Today's Birthdays ─────────────────────────────────────────────
        if (stats.todayBirthdays.isNotEmpty) ...[
          const SectionTitle(title: "Today's Birthdays", icon: Icons.cake_outlined),
          _SectionCard(
            child: Column(
              children: stats.todayBirthdays
                  .map((b) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.cake, color: Colors.pink),
                        title: Text(b.name),
                        subtitle: Text(b.role),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

/// Ekek section-er content-ke ekta consistent card-e wrap kore
class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 56,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text('Ekhono kono data nei', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Student, Fee, Attendance data add korle ekhane summary dekhte paben',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
                  const SizedBox(height: 16),
                  Text('Data load korte parlam na', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Abar try koro'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}