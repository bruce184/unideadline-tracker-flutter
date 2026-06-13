import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models.dart';
import '../../core/providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_dashboardProvider),
      child: FutureBuilder<WeeklyDashboard>(
        future: ref.watch(_dashboardProvider.future),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _MessageState(
              icon: Icons.error_outline,
              title: 'Could not load dashboard',
              message: snapshot.error.toString(),
            );
          }

          final dashboard = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Week ${dashboard.weekStart} to ${dashboard.weekEnd}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Metric(
                    'Total',
                    dashboard.summary.total,
                    Icons.event_note_outlined,
                  ),
                  _Metric(
                    'In progress',
                    dashboard.summary.inProgress,
                    Icons.timelapse,
                  ),
                  _Metric(
                    'Overdue',
                    dashboard.summary.overdue,
                    Icons.warning_amber_outlined,
                  ),
                  _Metric(
                    'High priority',
                    dashboard.summary.highPriority,
                    Icons.priority_high,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('This week', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (dashboard.deadlines.isEmpty)
                const _MessageState(
                  icon: Icons.check_circle_outline,
                  title: 'No deadlines this week',
                  message: 'Your week is clear.',
                )
              else
                for (final deadline in dashboard.deadlines)
                  _DeadlineTile(deadline: deadline),
            ],
          );
        },
      ),
    );
  }
}

final _dashboardProvider = FutureProvider<WeeklyDashboard>((ref) {
  return ref.watch(apiProvider).weeklyDashboard();
});

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.icon);

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 10),
              Text('$value', style: Theme.of(context).textTheme.headlineMedium),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeadlineTile extends StatelessWidget {
  const _DeadlineTile({required this.deadline});

  final Deadline deadline;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event_available_outlined),
        title: Text(deadline.title),
        subtitle: Text(
          '${deadline.course?.courseName ?? 'No course'} - ${DateFormat.yMMMd().add_Hm().format(deadline.dueDate.toLocal())}',
        ),
        trailing: Chip(label: Text(deadline.status)),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
