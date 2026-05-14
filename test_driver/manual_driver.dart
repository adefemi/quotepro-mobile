import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

Future<void> main(List<String> args) async {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run test_driver/manual_driver.dart <vm-service-url> <tap|enter|enterType|wait> <text-or-type> [value]',
    );
    exit(64);
  }

  final driver = await FlutterDriver.connect(dartVmServiceUrl: args[0]);
  final command = args[1];
  final text = args.length > 2 ? args[2] : '';

  try {
    await driver.runUnsynchronized(() async {
      final finder = find.text(text);

      switch (command) {
        case 'tap':
          await driver.waitFor(finder, timeout: const Duration(seconds: 20));
          await driver.tap(finder, timeout: const Duration(seconds: 20));
        case 'tapType':
          final typeFinder = find.byType(text);
          await driver.waitFor(
            typeFinder,
            timeout: const Duration(seconds: 20),
          );
          await driver.tap(typeFinder, timeout: const Duration(seconds: 20));
        case 'enter':
          await driver.waitFor(finder, timeout: const Duration(seconds: 20));
          if (args.length < 4) {
            throw ArgumentError('enter requires a value argument');
          }
          await driver.tap(finder, timeout: const Duration(seconds: 20));
          await driver.enterText(args[3], timeout: const Duration(seconds: 20));
        case 'enterType':
          if (args.length < 4) {
            throw ArgumentError('enterType requires a value argument');
          }
          final typeFinder = find.byType(text);
          await driver.waitFor(
            typeFinder,
            timeout: const Duration(seconds: 20),
          );
          await driver.tap(typeFinder, timeout: const Duration(seconds: 20));
          await driver.enterText(args[3], timeout: const Duration(seconds: 20));
        case 'wait':
          await driver.waitFor(finder, timeout: const Duration(seconds: 20));
          break;
        default:
          throw ArgumentError('Unsupported command: $command');
      }
    });
  } finally {
    await driver.close();
  }
}
