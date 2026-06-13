import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models.dart';
import '../../core/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        FutureBuilder<Profile>(
          future: ref.watch(apiProvider).me(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (snapshot.hasError) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: const Text('Could not load profile'),
                  subtitle: Text(snapshot.error.toString()),
                ),
              );
            }
            final profile = snapshot.data!;
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  profile.displayName?.isNotEmpty == true
                      ? profile.displayName!
                      : profile.email,
                ),
                subtitle: Text(profile.email),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'In-app reminders',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        FutureBuilder<Paged<Reminder>>(
          future: ref.watch(apiProvider).reminders(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: const Text('Could not load reminders'),
                  subtitle: Text(snapshot.error.toString()),
                ),
              );
            }
            final reminders = snapshot.data?.items ?? const <Reminder>[];
            if (reminders.isEmpty) {
              return const Card(
                child: ListTile(
                  leading: Icon(Icons.notifications_none),
                  title: Text('No reminders yet'),
                  subtitle: Text('Enable reminders from a deadline form.'),
                ),
              );
            }
            return Column(
              children: [
                for (final reminder in reminders)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(
                        reminder.deadline?.title ?? 'Deadline reminder',
                      ),
                      subtitle: Text(
                        DateFormat.yMMMd().add_Hm().format(
                          reminder.reminderTime.toLocal(),
                        ),
                      ),
                      trailing: Chip(label: Text(reminder.sentStatus)),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => ref.read(supabaseProvider).auth.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}
