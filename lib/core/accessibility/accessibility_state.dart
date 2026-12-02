import 'package:equatable/equatable.dart';

class AccessibilityState extends Equatable {
  final bool largeText;
  final bool highContrast;

  const AccessibilityState({this.largeText = false, this.highContrast = false});

  double get textScale => largeText ? 1.3 : 1.0;

  AccessibilityState copyWith({bool? largeText, bool? highContrast}) =>
      AccessibilityState(
        largeText: largeText ?? this.largeText,
        highContrast: highContrast ?? this.highContrast,
      );

  @override
  List<Object?> get props => [largeText, highContrast];
}
