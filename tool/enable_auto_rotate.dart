// Run from the project root: dart tool/enable_auto_rotate.dart
import 'dart:io';

String attribute(String tag, String name, String value) {
  final pattern = RegExp('$name\\s*=\\s*["\\\'][^"\\\']*["\\\']');
  if (pattern.hasMatch(tag)) {
    return tag.replaceFirst(pattern, '$name="$value"');
  }
  final end = tag.endsWith('/>') ? tag.length - 2 : tag.length - 1;
  return '${tag.substring(0, end)} $name="$value"${tag.substring(end)}';
}

String configureManifest(String source) {
  if (!source.contains(
          'xmlns:android="http://schemas.android.com/apk/res/android"') &&
      !source.contains(
          "xmlns:android='http://schemas.android.com/apk/res/android'")) {
    throw const FormatException(
        'Namespace Android tidak dijumpai. Fail tidak diubah.');
  }
  final application = RegExp(r'<application\b[^>]*>').firstMatch(source);
  if (application == null)
    throw const FormatException('Tag application tiada.');
  final activities = RegExp(r'<activity\b[^>]*>')
      .allMatches(source)
      .where((m) =>
          RegExp(r'''android:name\s*=\s*["'][^"']*\bMainActivity["']''')
              .hasMatch(m.group(0)!))
      .toList();
  if (activities.length != 1) {
    throw const FormatException('MainActivity tidak unik. Fail tidak diubah.');
  }
  final activity = activities.single;
  // Apply from the end so earlier source offsets remain valid.
  final replacements = [
    (
      start: application.start,
      end: application.end,
      text: attribute(application.group(0)!, 'android:appCategory', 'game')
    ),
    (
      start: activity.start,
      end: activity.end,
      text:
          attribute(activity.group(0)!, 'android:screenOrientation', 'fullUser')
    ),
  ]..sort((a, b) => b.start.compareTo(a.start));
  var result = source;
  for (final r in replacements) {
    result = result.replaceRange(r.start, r.end, r.text);
  }
  return result;
}

void main() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!File('pubspec.yaml').existsSync() || !file.existsSync()) {
    stderr.writeln(
        'Buka terminal dalam folder projek asal yang ada pubspec.yaml dan android/.');
    exitCode = 1;
    return;
  }
  try {
    final original = file.readAsStringSync();
    final updated = configureManifest(original);
    if (updated == original) {
      stdout.writeln('Tetapan auto-rotate sudah aktif.');
      return;
    }
    final backup = File('${file.path}.before_auto_rotate');
    if (!backup.existsSync()) backup.writeAsStringSync(original, flush: true);
    file.writeAsStringSync(updated, flush: true);
    stdout.writeln(
        'Siap: Android menyokong potret dan melintang. Jalankan flutter run semula.');
    stdout.writeln('Sandaran: ${backup.path}');
  } catch (error) {
    stderr.writeln('Tidak berjaya: $error');
    exitCode = 1;
  }
}
