import 'dart:async';

class Debouncer {
  Debouncer({this.duration = const Duration(seconds: 1)});

  final Duration duration;

  Timer? _timer;

  void run<T>(T Function() callback) {
    _timer?.cancel();

    _timer = Timer(duration, () => callback());
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    cancel();
  }

  bool get isActive => _timer?.isActive ?? false;
}
