import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/l10n/app_localizations.dart';
import 'package:urun_listeleme/widgets/error_widget.dart';

void main() {
  group('AppErrorWidget Testleri', () {
    Widget buildTestWidget({
      String? message,
      required VoidCallback onRetry,
      Locale locale = const Locale('tr'),
    }) {
      return MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppErrorWidget(message: message, onRetry: onRetry),
        ),
      );
    }

    testWidgets('Özel hata mesajı ekranda gösterilmeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'Bağlantı hatası oluştu', onRetry: () {}),
      );

      await tester.pumpAndSettle();

      expect(find.text('Bağlantı hatası oluştu'), findsOneWidget);
    });

    testWidgets('Varsayılan hata mesajı gösterilmeli', (tester) async {
      await tester.pumpWidget(buildTestWidget(onRetry: () {}));

      await tester.pumpAndSettle();

      final context = tester.element(find.byType(AppErrorWidget));

      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.errorMessage), findsOneWidget);
    });

    testWidgets('Tekrar dene butonu gösterilmeli', (tester) async {
      await tester.pumpWidget(buildTestWidget(onRetry: () {}));

      await tester.pumpAndSettle();

      final context = tester.element(find.byType(AppErrorWidget));

      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.retry), findsOneWidget);
    });

    testWidgets('Tekrar dene butonuna basıldığında işlem çalışmalı', (
      tester,
    ) async {
      int retryCount = 0;

      await tester.pumpWidget(
        buildTestWidget(
          onRetry: () {
            retryCount++;
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(retryCount, 1);
    });

    testWidgets('İngilizce dil desteği doğru çalışmalı', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(locale: const Locale('en'), onRetry: () {}),
      );

      await tester.pumpAndSettle();

      final context = tester.element(find.byType(AppErrorWidget));

      final l10n = AppLocalizations.of(context)!;

      // Aktif dilin İngilizce olduğunu doğrula.
      expect(Localizations.localeOf(context).languageCode, 'en');

      // İngilizce hata mesajını kontrol et.
      expect(find.text(l10n.errorMessage), findsOneWidget);

      // İngilizce tekrar dene metnini kontrol et.
      expect(find.text(l10n.retry), findsOneWidget);
    });
  });
}
