import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/features/splash/screens/splash_screen.dart';
import 'package:blockmagic/main.dart';

void main() {
  testWidgets('Block Nova smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final audio = AudioService(storage);

    // Build our app and trigger a frame.
    await tester.pumpWidget(BlockNovaApp(audio: audio));

    // Verify that splash screen appears.
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
