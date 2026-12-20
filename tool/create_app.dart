import 'dart:io';

/// Generate an independent app from the tracked template, without its Git history.
Future<void> main(List<String> args) async {
  if (args.length != 3) {
    return fail(
      'Usage: dart tool/create_app.dart ../my_app com.company.myapp "My App"',
    );
  }
  final output = Directory(args[0]).absolute;
  final package = output.uri.pathSegments
      .where((part) => part.isNotEmpty)
      .lastOrNull;
  final appId = args[1];
  final title = args[2].trim();
  if (package == null ||
      !RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$').hasMatch(package)) {
    return fail('Use a lower_snake_case directory name for the Dart package.');
  }
  if (!RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$').hasMatch(appId)) {
    return fail('Use a reverse domain identifier such as com.company.myapp.');
  }
  if (!RegExp(r'^[\p{L}\p{M}\p{N} ._-]+$', unicode: true).hasMatch(title)) {
    return fail(
      'Use letters, digits, spaces, dots, underscores or hyphens for the title.',
    );
  }
  if (FileSystemEntity.typeSync(output.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    return fail('The destination already exists. Choose a new directory.');
  }

  final root = File.fromUri(Platform.script).parent.parent;
  final tracked = await Process.run('git', [
    'ls-files',
    '-z',
  ], workingDirectory: root.path);
  final paths = (tracked.stdout as String).split('\x00');
  if (tracked.exitCode != 0 || !paths.contains('lib/main.dart')) {
    return fail('Run this tool from a Git checkout of flutter_base.');
  }

  // Only tracked source files are copied. Local keys and build folders stay behind.
  await output.create(recursive: true);
  for (final path in paths) {
    if (path.isEmpty ||
        path.startsWith('docs/') ||
        path == 'tool/create_app.dart' ||
        path == 'README.md') {
      continue;
    }
    final source = File.fromUri(root.uri.resolve(path));
    final target = File.fromUri(
      output.uri.resolve(
        path.replaceFirst(
          'kotlin/com/example/flutter_base/',
          'kotlin/${appId.replaceAll('.', '/')}/',
        ),
      ),
    );
    await target.parent.create(recursive: true);
    if (path.endsWith('.dart') ||
        path.endsWith('.kt') ||
        path.endsWith('.kts') ||
        path == 'pubspec.yaml' ||
        path == 'ios/Runner/Info.plist' ||
        path.endsWith('.pbxproj')) {
      final content = await source.readAsString();
      await target.writeAsString(
        content
            .replaceAll('com.example.flutter_base', appId)
            .replaceAll('com.example.flutterBase', appId)
            .replaceAll('flutter_base', package)
            .replaceAll('Flutter Base', title),
      );
    } else {
      await source.copy(target.path);
    }
  }
  final instructions = await File.fromUri(
    root.uri.resolve('README.md'),
  ).readAsString();
  await File.fromUri(output.uri.resolve('README.md')).writeAsString(
    '# $title\n\n## Chạy ứng dụng${instructions.split('## Chạy ứng dụng').last}'
        .replaceAll('package:flutter_base/', 'package:$package/'),
  );
  stdout.writeln(
    'Created $package at ${output.path}. Run flutter pub get there.',
  );
}

void fail(String message) {
  stderr.writeln(message);
  exitCode = 1;
}
