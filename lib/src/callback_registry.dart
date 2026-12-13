import 'package:flutter/widgets.dart';

/// Feeds a group value and a callback to a single button, in place of a
/// [RadioGroup].
class CallbackRegistry<T> extends RadioGroupRegistry<T> {
  /// Creates a registry that reads the current values from the two getters.
  CallbackRegistry({required this._groupValue, required this._onChanged});

  final ValueGetter<T?> _groupValue;
  final ValueGetter<ValueChanged<T?>> _onChanged;

  @override
  T? get groupValue => _groupValue();

  @override
  ValueChanged<T?> get onChanged => _onChanged();

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}
