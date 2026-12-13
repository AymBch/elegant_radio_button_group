import 'package:material_ui/material_ui.dart';

import 'callback_registry.dart';
import 'elegant_radio_style.dart';
import 'radio_button_painter.dart';

/// A radio button drawn as a solid dot, with a ring that grows around it when
/// it is selected.
///
/// The button does not hold the selection itself. Put it under a [RadioGroup]
/// of the same type, which holds the selected value and reports changes:
///
/// ```dart
/// RadioGroup<int>(
///   groupValue: selected,
///   onChanged: (int? value) => setState(() => selected = value),
///   child: const Row(
///     children: <Widget>[
///       ElegantRadioButton<int>(value: 1),
///       ElegantRadioButton<int>(value: 2),
///     ],
///   ),
/// )
/// ```
///
/// A [RadioGroup] also adds arrow-key navigation and tells screen readers that
/// the buttons belong together. Without one, pass [groupValue] and [onChanged]
/// to every button instead.
///
/// Anything not set here comes from the nearest [RadioTheme], then from the
/// [Theme].
class ElegantRadioButton<T> extends StatefulWidget {
  /// Creates an elegant radio button.
  const ElegantRadioButton({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.mouseCursor,
    this.toggleable = false,
    this.activeColor,
    this.fillColor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.enabled,
    this.groupRegistry,
    this.style = ElegantRadioStyle.standard,
  });

  /// The value represented by this radio button.
  final T value;

  /// The currently selected value of the group.
  ///
  /// This button is selected when [value] equals [groupValue]. Ignored when
  /// there is a [RadioGroup] of the same type above this button.
  final T? groupValue;

  /// Called with [value] when the user selects this button, or with null when
  /// they clear it (see [toggleable]).
  ///
  /// Not called when the button is already selected, unless it is [toggleable].
  /// Ignored when there is a [RadioGroup] of the same type above this button.
  ///
  /// If this is null and there is no [RadioGroup], the button is disabled.
  final ValueChanged<T?>? onChanged;

  /// The cursor shown when a mouse pointer is over this button.
  ///
  /// A [WidgetStateMouseCursor] is resolved for the selected, hovered, focused
  /// and disabled states. Defaults to [RadioThemeData.mouseCursor], then to
  /// [WidgetStateMouseCursor.adaptiveClickable].
  final MouseCursor? mouseCursor;

  /// Whether selecting this button again clears the selection.
  ///
  /// When it does, the group value is reported as null. Defaults to false.
  final bool toggleable;

  /// The color of this button when it is selected and enabled.
  ///
  /// [fillColor] wins over this color when it resolves to a non-null color.
  final Color? activeColor;

  /// The color of this button in each [WidgetState].
  ///
  /// Where this resolves to null, the color comes from [activeColor], then
  /// [RadioThemeData.fillColor], then the [Theme].
  final WidgetStateProperty<Color?>? fillColor;

  /// The size of the tap target.
  ///
  /// Defaults to [RadioThemeData.materialTapTargetSize], then to
  /// [ThemeData.materialTapTargetSize].
  final MaterialTapTargetSize? materialTapTargetSize;

  /// How compact the layout of this button is.
  ///
  /// Defaults to [RadioThemeData.visualDensity], then to
  /// [ThemeData.visualDensity].
  final VisualDensity? visualDensity;

  /// The color of the splash when this button has the keyboard focus.
  ///
  /// [overlayColor] wins over this color in the focused state.
  final Color? focusColor;

  /// The color of the splash when a pointer hovers over this button.
  ///
  /// [overlayColor] wins over this color in the hovered state.
  final Color? hoverColor;

  /// The color of the splash in the pressed, hovered and focused states.
  ///
  /// Where this resolves to null, the color comes from [focusColor] or
  /// [hoverColor], then [RadioThemeData.overlayColor], then a faint version of
  /// the button's color.
  final WidgetStateProperty<Color?>? overlayColor;

  /// The radius of the splash.
  ///
  /// Defaults to [RadioThemeData.splashRadius], then to
  /// [kRadialReactionRadius].
  final double? splashRadius;

  /// The focus node of this button. One is created if this is null.
  final FocusNode? focusNode;

  /// Whether this button takes the focus when nothing else in its scope has it.
  final bool autofocus;

  /// Whether the user can interact with this button.
  ///
  /// Defaults to true when there is a [RadioGroup] above or an [onChanged]
  /// callback. Set it to false to disable one button of a group.
  final bool? enabled;

  /// The group this button belongs to.
  ///
  /// Defaults to the nearest [RadioGroup] of the same type. Only needed by
  /// widgets that manage the group themselves.
  final RadioGroupRegistry<T>? groupRegistry;

  /// The shape and animation of this button.
  final ElegantRadioStyle style;

  @override
  State<ElegantRadioButton<T>> createState() => _ElegantRadioButtonState<T>();
}

class _ElegantRadioButtonState<T> extends State<ElegantRadioButton<T>> {
  FocusNode? _internalFocusNode;
  late final CallbackRegistry<T> _standaloneRegistry = CallbackRegistry<T>(
    groupValue: () => widget.groupValue,
    onChanged: () => widget.onChanged!,
  );

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RadioGroupRegistry<T>? group =
        widget.groupRegistry ?? RadioGroup.maybeOf<T>(context);
    final bool canChange = group != null || widget.onChanged != null;
    assert(
      widget.enabled != true || canChange,
      'An enabled ElegantRadioButton<$T> needs a RadioGroup<$T> above it or an '
      'onChanged callback.',
    );
    final RadioThemeData radioTheme = RadioTheme.of(context);

    return RawRadio<T>(
      value: widget.value,
      groupRegistry: group ?? _standaloneRegistry,
      enabled: widget.enabled ?? canChange,
      toggleable: widget.toggleable,
      focusNode: widget.focusNode ?? (_internalFocusNode ??= FocusNode()),
      autofocus: widget.autofocus,
      mouseCursor: WidgetStateProperty.resolveWith<MouseCursor>(
        (Set<WidgetState> states) =>
            WidgetStateProperty.resolveAs<MouseCursor?>(
              widget.mouseCursor,
              states,
            ) ??
            radioTheme.mouseCursor?.resolve(states) ??
            WidgetStateMouseCursor.adaptiveClickable.resolve(states),
      ),
      builder: (BuildContext context, ToggleableStateMixin state) =>
          _ElegantRadioPaint(button: widget, state: state),
    );
  }
}

class _ElegantRadioPaint extends StatefulWidget {
  const _ElegantRadioPaint({required this.button, required this.state});

  final ElegantRadioButton<Object?> button;
  final ToggleableStateMixin state;

  @override
  State<_ElegantRadioPaint> createState() => _ElegantRadioPaintState();
}

class _ElegantRadioPaintState extends State<_ElegantRadioPaint> {
  final RadioButtonPainter _painter = RadioButtonPainter();

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ElegantRadioButton<Object?> button = widget.button;
    final ToggleableStateMixin toggleable = widget.state;
    final ThemeData theme = Theme.of(context);
    final RadioThemeData radioTheme = RadioTheme.of(context);

    // The painter blends between the selected and unselected colors, so both
    // are resolved whatever the current state is.
    final Set<WidgetState> states = toggleable.states;
    final Set<WidgetState> active = <WidgetState>{
      ...states,
      WidgetState.selected,
    };
    final Set<WidgetState> inactive = <WidgetState>{...states}
      ..remove(WidgetState.selected);

    Color fill(Set<WidgetState> states) {
      final bool usesActiveColor =
          states.contains(WidgetState.selected) &&
          !states.contains(WidgetState.disabled);
      return button.fillColor?.resolve(states) ??
          (usesActiveColor ? button.activeColor : null) ??
          radioTheme.fillColor?.resolve(states) ??
          _defaultFill(theme, states);
    }

    Color overlay(Set<WidgetState> states, {Color? color, Color? fallback}) {
      return button.overlayColor?.resolve(states) ??
          color ??
          radioTheme.overlayColor?.resolve(states) ??
          fallback ??
          fill(states).withAlpha(kRadialReactionAlpha);
    }

    final Color activePressed = overlay(<WidgetState>{
      ...active,
      WidgetState.pressed,
    });
    final Color inactivePressed = overlay(<WidgetState>{
      ...inactive,
      WidgetState.pressed,
    });
    Color hover = overlay(
      <WidgetState>{...states, WidgetState.hovered},
      color: button.hoverColor,
      fallback: theme.hoverColor,
    );
    Color focus = overlay(
      <WidgetState>{...states, WidgetState.focused},
      color: button.focusColor,
      fallback: theme.focusColor,
    );
    if (toggleable.downPosition != null) {
      // While pressed, the press color replaces the hover and focus colors.
      hover = focus = states.contains(WidgetState.selected)
          ? activePressed
          : inactivePressed;
    }

    final MaterialTapTargetSize tapTargetSize =
        button.materialTapTargetSize ??
        radioTheme.materialTapTargetSize ??
        theme.materialTapTargetSize;
    final VisualDensity visualDensity =
        button.visualDensity ?? radioTheme.visualDensity ?? theme.visualDensity;
    final double dimension = switch (tapTargetSize) {
      MaterialTapTargetSize.padded => kMinInteractiveDimension,
      MaterialTapTargetSize.shrinkWrap => kMinInteractiveDimension - 8.0,
    };

    final ElegantRadioStyle style = button.style;
    final Color activeColor = fill(active);
    toggleable.positionController.duration = style.duration;
    toggleable.position
      ..curve = style.curve
      ..reverseCurve = style.curve.flipped;

    return CustomPaint(
      size: Size.square(dimension) + visualDensity.baseSizeAdjustment,
      painter: _painter
        ..position = toggleable.position
        ..reaction = toggleable.reaction
        ..reactionFocusFade = toggleable.reactionFocusFade
        ..reactionHoverFade = toggleable.reactionHoverFade
        ..style = style
        ..markColor =
            ThemeData.estimateBrightnessForColor(activeColor) == Brightness.dark
            ? Colors.white
            : Colors.black
        ..activeColor = activeColor
        ..inactiveColor = fill(inactive)
        ..reactionColor = activePressed
        ..inactiveReactionColor = inactivePressed
        ..hoverColor = hover
        ..focusColor = focus
        ..splashRadius =
            button.splashRadius ??
            radioTheme.splashRadius ??
            kRadialReactionRadius
        ..downPosition = toggleable.downPosition
        ..isFocused = states.contains(WidgetState.focused)
        ..isHovered = states.contains(WidgetState.hovered),
    );
  }
}

/// The same default colors as Material's own [Radio].
Color _defaultFill(ThemeData theme, Set<WidgetState> states) {
  final ColorScheme colors = theme.colorScheme;
  final bool selected = states.contains(WidgetState.selected);
  if (!theme.useMaterial3) {
    if (states.contains(WidgetState.disabled)) {
      return theme.disabledColor;
    }
    return selected ? colors.secondary : theme.unselectedWidgetColor;
  }
  if (states.contains(WidgetState.disabled)) {
    return colors.onSurface.withValues(alpha: 0.38);
  }
  if (selected) {
    return colors.primary;
  }
  final bool interacting =
      states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused);
  return interacting ? colors.onSurface : colors.onSurfaceVariant;
}
