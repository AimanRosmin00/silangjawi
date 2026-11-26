import 'dart:io';
import 'enable_auto_rotate.dart' as rotation;

const marker = '// SILANGJAWI_FULLSCREEN_V1';
String patchActivity(String source) {
  if (source.contains(marker)) return source;
  if (!source.contains('FlutterActivity') ||
      !source.contains('class MainActivity')) {
    throw const FormatException('MainActivity Flutter tidak dijumpai.');
  }
  if (source.contains('onWindowFocusChanged') ||
      source.contains('onPostResume')) {
    throw const FormatException(
        'MainActivity mempunyai kawalan fokus tersuai; tiada fail diubah. Hantar MainActivity.kt untuk digabungkan.');
  }
  final end = source.lastIndexOf('}');
  if (end < 0) throw const FormatException('MainActivity tidak lengkap.');
  return source.substring(0, end) +
      r'''
    // SILANGJAWI_FULLSCREEN_V1
    @Suppress("DEPRECATION")
    private fun applyJawiFullscreen() {
        if (android.os.Build.VERSION.SDK_INT >= 28) {
            val layout = window.attributes
            layout.layoutInDisplayCutoutMode = android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            window.attributes = layout
        }
        if (android.os.Build.VERSION.SDK_INT >= 30) {
            window.setDecorFitsSystemWindows(false)
            window.insetsController?.let { controller ->
                controller.systemBarsBehavior = android.view.WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                controller.hide(android.view.WindowInsets.Type.systemBars())
            }
        } else {
            window.decorView.systemUiVisibility = android.view.View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or
                android.view.View.SYSTEM_UI_FLAG_FULLSCREEN or android.view.View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
                android.view.View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or android.view.View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION or
                android.view.View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        }
    }
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) window.decorView.postDelayed({ applyJawiFullscreen() }, 250)
    }
    override fun onPostResume() {
        super.onPostResume()
        window.decorView.postDelayed({ applyJawiFullscreen() }, 250)
    }
''' +
      source.substring(end);
}

void main() {
  try {
    if (!File('pubspec.yaml').existsSync())
      throw const FormatException('Jalankan dari folder projek asal.');
    final folder = Directory('android/app/src/main');
    final activities = folder
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('MainActivity.kt'))
        .toList();
    if (activities.length != 1)
      throw const FormatException('Perlu tepat satu fail MainActivity.kt.');
    final activity = activities.single,
        manifest = File('android/app/src/main/AndroidManifest.xml');
    final oldActivity = activity.readAsStringSync(),
        oldManifest = manifest.readAsStringSync();
    final newActivity = patchActivity(oldActivity),
        newManifest = rotation.configureManifest(oldManifest);
    for (final item in [
      (activity, oldActivity, newActivity),
      (manifest, oldManifest, newManifest)
    ]) {
      if (item.$2 == item.$3) continue;
      final backup = File('${item.$1.path}.before_fullscreen');
      if (!backup.existsSync()) backup.writeAsStringSync(item.$2, flush: true);
      item.$1.writeAsStringSync(item.$3, flush: true);
    }
    stdout.writeln(
        'Siap: fullscreen dan auto-rotate. Stop aplikasi dan jalankan flutter run semula.');
  } catch (e) {
    stderr.writeln('Gagal: $e');
    exitCode = 1;
  }
}
