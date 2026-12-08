import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/core/utils/debouncer.dart';

void main() {
  group('Debouncer Testleri', () {
    late Debouncer debouncer;

    setUp(() {
      debouncer = Debouncer();
    });

    tearDown(() {
      debouncer.dispose();
    });

    testWidgets('İşlem hemen çalıştırılmamalı', (tester) async {
      bool isExecuted = false;

      debouncer.run(() {
        isExecuted = true;
      });

      expect(isExecuted, isFalse);

      await tester.pump(const Duration(milliseconds: 399));

      expect(isExecuted, isFalse);

      await tester.pump(const Duration(milliseconds: 1));

      expect(isExecuted, isTrue);
    });

    testWidgets('Sadece son işlem çalıştırılmalı', (tester) async {
      final results = <String>[];

      debouncer.run(() {
        results.add('p');
      });

      await tester.pump(const Duration(milliseconds: 100));

      debouncer.run(() {
        results.add('ph');
      });

      await tester.pump(const Duration(milliseconds: 100));

      debouncer.run(() {
        results.add('phone');
      });

      await tester.pump(const Duration(milliseconds: 400));

      expect(results, ['phone']);
    });

    testWidgets('Dispose çağrıldığında bekleyen işlem iptal edilmeli', (
      tester,
    ) async {
      bool isExecuted = false;

      debouncer.run(() {
        isExecuted = true;
      });

      debouncer.dispose();

      await tester.pump(const Duration(milliseconds: 500));

      expect(isExecuted, isFalse);
    });

    testWidgets(
      'Bekleme süresi tamamlandığında işlem yalnızca bir kez çalışmalı',
      (tester) async {
        int executionCount = 0;

        debouncer.run(() {
          executionCount++;
        });

        await tester.pump(const Duration(milliseconds: 400));

        expect(executionCount, 1);

        await tester.pump(const Duration(seconds: 2));

        expect(executionCount, 1);
      },
    );
  });
}
