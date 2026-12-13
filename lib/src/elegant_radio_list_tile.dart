import 'package:material_ui/material_ui.dart';

import 'callback_registry.dart';
import 'elegant_radio_button.dart';
import 'elegant_radio_style.dart';

/// A [ListTile] with an [ElegantRadioButton]. Tapping anywhere on the row
/// selects it.
///
/// Like the button, it works best under a [RadioGroup]:
///
/// ```dart
/// RadioGroup<int>(
///   groupValue: selected,
///   onChanged: (int? value) => setState(() => selected = value),
///   child: const Column(
///     children: <Widget>[
///       ElegantRadioListTile<int>(value: 1, title: Text('One')),
///       ElegantRadioListTile<int>(value: 2, title: Text('Two')),
///     ],
///   ),
/// )
/// ```
///
/// Needs a [Material] above it, such as the one in a [Scaffold].
class ElegantRadioListTile<T> extends StatefulWidget {
  /// Creates a list tile with an elegant radio button.
  const ElegantRadioListTile({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.title,
    this.subtitle,
    this.secondary,
    this.controlAffinity,
    this.toggleable = false,
    this.enabled,
    this.activeColor,
    this.fillColor,
    this.style = ElegantRadioStyle.standard,
    this.selected = false,
    this.isThreeLine,
    this.dense,
    this.visualDensity,
    this.contentPadding,
    this.shape,
    this.tileColor,
    this.selectedTileColor,
    this.focusNode,
    this.autofocus = false,
  }) : assert(isThreeLine != true || subtitle != null);

  /// The value represented by this row.
  final T value;

  /// The currently selected value of the group.
  ///
  /// Ignored when there is a [RadioGroup] of the same type above this row.
  final T? groupValue;

  /// Called with [value] when the user selects this row, or with null when they
  /// clear it (see [toggleable]).
  ///
  /// Ignored when there is a [RadioGroup] of the same type above this row. If
  /// this is null and there is no [RadioGroup], the row is disabled.
  final ValueChanged<T?>? onChanged;

  /// The main text of the row.
  final Widget? title;

  /// The text below the [title].
  final Widget? subtitle;

  /// A widget on the other side of the row from the radio button.
  final Widget? secondary;

  /// Which side of the row the radio button is on.
  ///
  /// Defaults to [ListTileThemeData.controlAffinity], then to the leading side.
  final ListTileControlAffinity? controlAffinity;

  /// Whether selecting this row again clears the selection.
  final bool toggleable;

  /// Whether the user can interact with this row.
  ///
  /// Defaults to true when there is a [RadioGroup] above or an [onChanged]
  /// callback.
  final bool? enabled;

  /// The color of the radio button when it is selected, and of the text when
  /// [selected] is true.
  final Color? activeColor;

  /// The color of the radio button in each [WidgetState].
  final WidgetStateProperty<Color?>? fillColor;

  /// The shape and animation of the radio button.
  final ElegantRadioStyle style;

  /// Whether the text is drawn in the active color.
  ///
  /// This does not follow the radio button by itself.
  final bool selected;

  /// Whether the row has space for three lines of text.
  final bool? isThreeLine;

  /// Whether the row uses less height and smaller text.
  final bool? dense;

  /// How compact the layout of the row is.
  final VisualDensity? visualDensity;

  /// The padding around the content of the row.
  final EdgeInsetsGeometry? contentPadding;

  /// The shape of the row.
  final ShapeBorder? shape;

  /// The background color of the row when [selected] is false.
  final Color? tileColor;

  /// The background color of the row when [selected] is true.
  final Color? selectedTileColor;

  /// The focus node of the row. One is created if this is null.
  final FocusNode? focusNode;

  /// Whether this row takes the focus when nothing else in its scope has it.
  final bool autofocus;

  @override
  State<ElegantRadioListTile<T>> createState() =>
      _ElegantRadioListTileState<T>();
}

// The whole row is the group's client, not the button inside it, so that the
// arrow keys move the focus from row to row.
class _ElegantRadioListTileState<T> extends State<ElegantRadioListTile<T>>
    with RadioClient<T> {
  FocusNode? _internalFocusNode;
  late final CallbackRegistry<T> _buttonRegistry = CallbackRegistry<T>(
    groupValue: () => _groupValue,
    onChanged: () => _change,
  );

  @override
  FocusNode get focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  T get radioValue => widget.value;

  @override
  bool get tristate => widget.toggleable;

  bool get _canChange => registry != null || widget.onChanged != null;

  @override
  bool get enabled => widget.enabled ?? _canChange;

  T? get _groupValue =>
      registry != null ? registry!.groupValue : widget.groupValue;

  void _change(T? value) => (registry?.onChanged ?? widget.onChanged!)(value);

  void _handleTap() {
    if (widget.value != _groupValue) {
      _change(widget.value);
    } else if (widget.toggleable) {
      _change(null);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    registry = RadioGroup.maybeOf<T>(context);
  }

  @override
  void dispose() {
    registry = null;
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.enabled != true || _canChange,
      'An enabled ElegantRadioListTile<$T> needs a RadioGroup<$T> above it or '
      'an onChanged callback.',
    );
    final Widget button = ExcludeFocus(
      child: ElegantRadioButton<T>(
        value: widget.value,
        groupRegistry: _buttonRegistry,
        enabled: enabled,
        toggleable: widget.toggleable,
        activeColor: widget.activeColor,
        fillColor: widget.fillColor,
        style: widget.style,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
    final bool trailing =
        (widget.controlAffinity ?? ListTileTheme.of(context).controlAffinity) ==
        ListTileControlAffinity.trailing;

    return MergeSemantics(
      child: ListTile(
        leading: trailing ? widget.secondary : button,
        trailing: trailing ? button : widget.secondary,
        title: widget.title,
        subtitle: widget.subtitle,
        onTap: enabled ? _handleTap : null,
        enabled: enabled,
        selected: widget.selected,
        selectedColor:
            widget.activeColor ?? Theme.of(context).colorScheme.primary,
        isThreeLine: widget.isThreeLine,
        dense: widget.dense,
        visualDensity: widget.visualDensity,
        contentPadding: widget.contentPadding,
        shape: widget.shape,
        tileColor: widget.tileColor,
        selectedTileColor: widget.selectedTileColor,
        focusNode: focusNode,
        autofocus: widget.autofocus,
      ),
    );
  }
}
