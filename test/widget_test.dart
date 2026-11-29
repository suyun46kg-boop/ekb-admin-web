import 'package:flutter_test/flutter_test.dart';
import 'package:ekb_admin/main.dart';

void main() {
  testWidgets('App builds login when no key', (tester) async {
    await tester.pumpWidget(const EkbAdminApp());
    expect(find.text('EKB Admin'), findsOneWidget);
  });
}
