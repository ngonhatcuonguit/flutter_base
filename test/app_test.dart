import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_base/app.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/domain/entities/app_settings.dart';
import 'package:flutter_base/presentation/choose_mode/bloc/settings_cubit.dart';
import 'package:flutter_base/services/network_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late MemorySettings repo;
  late StreamController<NetworkStatus> network;

  setUp(() {
    repo = MemorySettings();
    network = StreamController<NetworkStatus>();
  });

  tearDown(() => network.close());

  Future<void> start(
    WidgetTester tester, {
    Environment env = Environment.dev,
  }) async {
    await tester.pumpWidget(
      App(
        environment: env,
        network: network.stream,
        createSettings: () => SettingsCubit(repo, (_, _) {}, repo.value),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    if (target.hitTestable().evaluate().isEmpty) {
      await tester.scrollUntilVisible(target.hitTestable(), 100);
      await tester.pumpAndSettle();
    }
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('updates theme and locale, then confirms or cancels reset', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('DEV'), findsOneWidget);
    await tap(tester, 'Tối');
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tap(tester, 'Ngôn ngữ');
    await tap(tester, 'English');
    expect(find.text('Settings'), findsOneWidget);
    expect(repo.value, (theme: AppThemeMode.dark, language: AppLanguage.en));

    await tap(tester, 'Restore defaults');
    await tap(tester, 'Cancel');
    expect(repo.value.language, AppLanguage.en);
    await tap(tester, 'Restore defaults');
    await tap(tester, 'Restore');
    expect(repo.value, defaultSettings);
    expect(find.text('Cài đặt'), findsOneWidget);
  });

  testWidgets('offline banner preserves the current route in production', (
    tester,
  ) async {
    await start(tester, env: Environment.prod);
    expect(find.text('DEV'), findsNothing);
    await tap(tester, 'Ngôn ngữ');
    network.add(NetworkStatus.offline);
    await tester.pumpAndSettle();
    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    network.add(NetworkStatus.connected);
    await tester.pumpAndSettle();
    expect(find.text('Không có kết nối mạng'), findsNothing);
    await tap(tester, 'English');
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('failed writes remain usable and can be retried', (tester) async {
    repo.fail = true;
    await start(tester);
    await tap(tester, 'Tối');
    expect(find.text('Thử lại'), findsOneWidget);
    expect(repo.value, defaultSettings);
    repo.fail = false;
    await tap(tester, 'Thử lại');
    expect(repo.value.theme, AppThemeMode.dark);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('small screen and large fonts keep settings reachable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await start(tester);
    await tap(tester, 'Ngôn ngữ');
    await tap(tester, 'English');
    expect(tester.takeException(), isNull);
  });
}
