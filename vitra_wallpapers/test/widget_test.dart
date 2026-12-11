import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitra_wallpapers/main.dart';
import 'package:vitra_wallpapers/services/app_state_service.dart';

void main() {
  testWidgets('VitraApp renders splash screen cleanly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppStateService();
    await appState.init();

    await tester.pumpWidget(VitraApp(appState: appState));
    await tester.pump();

    expect(find.text('Vitra'), findsOneWidget);
  });
}