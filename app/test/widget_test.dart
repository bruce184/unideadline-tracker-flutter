import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uni_deadline_tracker/main.dart';

void main() {
  testWidgets('shows configuration message when env is missing', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UniDeadlineApp()));

    expect(
      find.textContaining('Missing Flutter environment values'),
      findsOneWidget,
    );
  });
}
