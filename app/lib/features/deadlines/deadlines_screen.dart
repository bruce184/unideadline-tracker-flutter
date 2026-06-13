import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models.dart';
import '../../core/providers.dart';

const _statuses = ['All', 'Not Started', 'In Progress', 'Submitted', 'Overdue'];
const _editableStatuses = ['Not Started', 'In Progress', 'Submitted'];
const _priorities = ['All', 'High', 'Medium', 'Low'];

class DeadlinesScreen extends ConsumerStatefulWidget {
  const DeadlinesScreen({super.key});

  @override
  ConsumerState<DeadlinesScreen> createState() => _DeadlinesScreenState();
}

class _DeadlinesScreenState extends ConsumerState<DeadlinesScreen> {
  final _search = TextEditingController();
  String _status = 'All';
  String _priority = 'All';
  String _courseId = 'All';
  late Future<_DeadlineData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<_DeadlineData> _load() async {
    final api = ref.read(apiProvider);
    final results = await Future.wait([
      api.courses(),
      api.deadlines(
        q: _search.text,
        status: _status,
        priority: _priority,
        courseId: _courseId,
      ),
    ]);
    return _DeadlineData(
      courses: (results[0] as Paged<Course>).items,
      deadlines: (results[1] as Paged<Deadline>).items,
    );
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  Future<void> _edit(List<Course> courses, [Deadline? deadline]) async {
    if (courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a course before adding deadlines'),
        ),
      );
      return;
    }
    final result = await showDialog<_DeadlineFormResult>(
      context: context,
      builder: (context) =>
          _DeadlineDialog(courses: courses, deadline: deadline),
    );
    if (result == null) return;
    try {
      final saved = await ref
          .read(apiProvider)
          .saveDeadline(existing: deadline, body: result.body);
      await ref.read(apiProvider).setReminder(saved.id, result.reminderOffsets);
      _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deadline == null ? 'Deadline created' : 'Deadline updated',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _delete(Deadline deadline) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete deadline'),
        content: Text('Delete ${deadline.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(apiProvider).deleteDeadline(deadline.id);
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DeadlineData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final courses = data?.courses ?? const <Course>[];
        final deadlines = data?.deadlines ?? const <Deadline>[];

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _edit(courses),
            icon: const Icon(Icons.add),
            label: const Text('Deadline'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Deadlines', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  labelText: 'Search deadlines',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    onPressed: _refresh,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ),
                onSubmitted: (_) => _refresh(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: _statuses
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        _status = value ?? 'All';
                        _refresh();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: DropdownButtonFormField<String>(
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: _priorities
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        _priority = value ?? 'All';
                        _refresh();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: DropdownButtonFormField<String>(
                      initialValue: _courseId,
                      decoration: const InputDecoration(labelText: 'Course'),
                      items: [
                        const DropdownMenuItem(
                          value: 'All',
                          child: Text('All courses'),
                        ),
                        for (final course in courses)
                          DropdownMenuItem(
                            value: course.id,
                            child: Text(course.courseName),
                          ),
                      ],
                      onChanged: (value) {
                        _courseId = value ?? 'All';
                        _refresh();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (snapshot.connectionState != ConnectionState.done)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (snapshot.hasError)
                _StateMessage(
                  title: 'Could not load deadlines',
                  message: snapshot.error.toString(),
                )
              else if (deadlines.isEmpty)
                const _StateMessage(
                  title: 'No deadlines found',
                  message: 'Add one from the button below.',
                )
              else
                for (final deadline in deadlines)
                  _DeadlineCard(
                    deadline: deadline,
                    onEdit: () => _edit(courses, deadline),
                    onDelete: () => _delete(deadline),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _DeadlineData {
  const _DeadlineData({required this.courses, required this.deadlines});

  final List<Course> courses;
  final List<Deadline> deadlines;
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({
    required this.deadline,
    required this.onEdit,
    required this.onDelete,
  });

  final Deadline deadline;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final due = DateFormat.yMMMd().add_Hm().format(deadline.dueDate.toLocal());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ListTile(
          leading: Icon(
            deadline.priority == 'High'
                ? Icons.priority_high
                : Icons.event_note_outlined,
          ),
          title: Text(deadline.title),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${deadline.course?.courseName ?? 'No course'} - $due'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text(deadline.status)),
                    Chip(label: Text(deadline.priority)),
                    if (deadline.submissionLink?.isNotEmpty == true)
                      ActionChip(
                        avatar: const Icon(Icons.link, size: 18),
                        label: const Text('Submission'),
                        onPressed: () =>
                            launchUrl(Uri.parse(deadline.submissionLink!)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          trailing: Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'Edit',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeadlineDialog extends StatefulWidget {
  const _DeadlineDialog({required this.courses, this.deadline});

  final List<Course> courses;
  final Deadline? deadline;

  @override
  State<_DeadlineDialog> createState() => _DeadlineDialogState();
}

class _DeadlineDialogState extends State<_DeadlineDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _submissionLink;
  late Course _course;
  late String _status;
  late String _priority;
  late DateTime _dueDate;
  final Set<int> _offsets = {};

  @override
  void initState() {
    super.initState();
    final deadline = widget.deadline;
    _title = TextEditingController(text: deadline?.title);
    _description = TextEditingController(text: deadline?.description);
    _submissionLink = TextEditingController(text: deadline?.submissionLink);
    _course = widget.courses.firstWhere(
      (course) => course.id == deadline?.courseId,
      orElse: () => widget.courses.first,
    );
    _status = _editableStatuses.contains(deadline?.status)
        ? deadline!.status
        : 'Not Started';
    _priority = deadline?.priority ?? 'Medium';
    _dueDate =
        deadline?.dueDate.toLocal() ??
        DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _submissionLink.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (time == null) return;
    setState(() {
      _dueDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.deadline == null ? 'Add deadline' : 'Edit deadline'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Course>(
                  initialValue: _course,
                  decoration: const InputDecoration(labelText: 'Course'),
                  items: widget.courses
                      .map(
                        (course) => DropdownMenuItem(
                          value: course,
                          child: Text(course.courseName),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _course = value ?? _course),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickDueDate,
                  icon: const Icon(Icons.schedule),
                  label: Text(DateFormat.yMMMd().add_Hm().format(_dueDate)),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: _editableStatuses
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _status = value ?? _status),
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: DropdownButtonFormField<String>(
                        initialValue: _priority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                        ),
                        items: _priorities
                            .skip(1)
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _priority = value ?? _priority),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _submissionLink,
                  decoration: const InputDecoration(
                    labelText: 'Submission link',
                    prefixIcon: Icon(Icons.link),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'In-app reminders',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final offset in [7, 3, 1, 0])
                      FilterChip(
                        label: Text(offset == 0 ? 'Due time' : '$offset days'),
                        selected: _offsets.contains(offset),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _offsets.add(offset);
                            } else {
                              _offsets.remove(offset);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _DeadlineFormResult(
                body: {
                  'course_id': _course.id,
                  'title': _title.text.trim(),
                  'due_date': _dueDate.toIso8601String(),
                  'status': _status,
                  'priority': _priority,
                  'description': _description.text.trim(),
                  'submission_link': _submissionLink.text.trim(),
                },
                reminderOffsets: _offsets.toList()..sort(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _DeadlineFormResult {
  const _DeadlineFormResult({
    required this.body,
    required this.reminderOffsets,
  });

  final Map<String, dynamic> body;
  final List<int> reminderOffsets;
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.info_outline, size: 32),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
