import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import 'package:artesanias_andinas/features/auth/presentation/widgets/biometric_button.dart';
import 'package:artesanias_andinas/features/auth/presentation/controllers/biometric_controller.dart';

Widget buildButton(BiometricState initialState) {
  return ProviderScope(
    overrides: [
      biometricProvider.overrideWith((ref) {
        final notifier = BiometricNotifierForTesting();
        notifier.state = initialState;
        return notifier;
      }),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: BiometricButton(onSuccess: () {}),
      ),
    ),
  );
}

class BiometricNotifierForTesting extends BiometricNotifier {
  BiometricNotifierForTesting() : super(null);

  @override
  void checkAvailability() {}
}
void main() {
  group('BiometricButton - estados y comportamiento', () {
    testWidgets('G9-T1: se oculta cuando biometría no está disponible', (tester) async {
      final unavailable = BiometricState(
        status: BiometricStatus.unavailable,
      );
      await tester.pumpWidget(buildButton(unavailable));
      await tester.pump();
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('G9-T2: muestra icono fingerprint en Android', (tester) async {
      final withFingerprint = BiometricState(
        status: BiometricStatus.available,
        availableTypes: [BiometricType.fingerprint],
      );
      await tester.pumpWidget(buildButton(withFingerprint));
      await tester.pump();
      expect(find.byIcon(Icons.fingerprint), findsOneWidget);
    });

    testWidgets('G9-T3: muestra icono face cuando Face ID disponible', (tester) async {
      final withFace = BiometricState(
        status: BiometricStatus.available,
        availableTypes: [BiometricType.face],
      );
      await tester.pumpWidget(buildButton(withFace));
      await tester.pump();
      expect(find.byIcon(Icons.face), findsOneWidget);
    });

    testWidgets('G9-T4: muestra CircularProgressIndicator durante autenticación', (tester) async {
      final authenticating = BiometricState(
        status: BiometricStatus.authenticating,
        availableTypes: [BiometricType.fingerprint],
      );
      await tester.pumpWidget(buildButton(authenticating));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}