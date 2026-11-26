import 'package:flutter/services.dart';

class PlatformBridge {
  static const _channel = MethodChannel('my.edu.silangjawi/platform');
  Future<String?> load() async {
    try {
      return await _channel.invokeMethod<String>('load');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> save(String data) async {
    try {
      await _channel.invokeMethod<void>('save', data);
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> speak(String text) async {
    try {
      return await _channel.invokeMethod<bool>('speak', text) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> music(double volume) async {
    try {
      await _channel.invokeMethod<void>('music', volume);
    } on PlatformException {
      /* Optional audio. */
    } on MissingPluginException {
      /* Other platforms. */
    }
  }

  Future<void> effect(bool correct, double volume) async {
    try {
      await _channel.invokeMethod<void>('effect', {
        'correct': correct,
        'volume': volume,
      });
    } on PlatformException {
    } on MissingPluginException {}
  }

  Future<void> stopSpeech() async {
    try {
      await _channel.invokeMethod<void>('stopSpeech');
    } on PlatformException {
    } on MissingPluginException {}
  }
}
