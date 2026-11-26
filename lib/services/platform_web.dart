import 'dart:js_interop';

@JS('silangJawi.load')
external JSString? _load();
@JS('silangJawi.save')
external JSBoolean _save(JSString data);
@JS('silangJawi.speak')
external JSBoolean _speak(JSString text);
@JS('silangJawi.music')
external void _music(JSNumber volume);
@JS('silangJawi.effect')
external void _effect(JSBoolean correct, JSNumber volume);
@JS('silangJawi.stopSpeech')
external void _stopSpeech();

class PlatformBridge {
  Future<String?> load() async {
    try {
      return _load()?.toDart;
    } catch (_) {
      return null;
    }
  }

  Future<bool> save(String data) async {
    try {
      return _save(data.toJS).toDart;
    } catch (_) {
      return false;
    }
  }

  Future<bool> speak(String text) async {
    try {
      return _speak(text.toJS).toDart;
    } catch (_) {
      return false;
    }
  }

  Future<void> music(double volume) async {
    try {
      _music(volume.toJS);
    } catch (_) {}
  }

  Future<void> effect(bool correct, double volume) async {
    try {
      _effect(correct.toJS, volume.toJS);
    } catch (_) {}
  }

  Future<void> stopSpeech() async {
    try {
      _stopSpeech();
    } catch (_) {}
  }
}
