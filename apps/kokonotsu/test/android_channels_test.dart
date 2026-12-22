import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/links/link_opener.dart';
import 'package:kokonotsu/widget/home_widget_publisher.dart';
import 'package:kokonotsu/widget/widget_project.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('le widget cible la classe Kotlin même avec le suffixe .dev', () async {
    const channel = MethodChannel('home_widget');
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    const project = WidgetProject(
      id: 'jardin',
      name: 'Jardin',
      progress: 0.5,
      tasksDone: 1,
      tasksTotal: 2,
    );
    await const HomeWidgetPublisher().publish([project]);

    expect(calls.first.method, 'saveWidgetData');
    expect(calls.first.arguments, {
      'id': 'kokonotsu_projects',
      'data': jsonEncode([project.toJson()]),
    });
    expect(calls.last.method, 'updateWidget');
    expect(
      (calls.last.arguments as Map)['qualifiedAndroidName'],
      'com.familytsuki.kokonotsu.ProjectWidgetProvider',
    );
  });

  test('Android reçoit le lien complet sur le canal de MainActivity', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('kokonotsu/links');
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    const url = 'https://example.org/jardin?q=thym#semis';
    await const SystemLinkOpener().open(url);
    expect(calls.single.method, 'openUrl');
    expect(calls.single.arguments, {'url': url});
  });
}
