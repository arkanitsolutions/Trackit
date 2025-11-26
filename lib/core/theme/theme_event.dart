import 'package:equatable/equatable.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

class LoadTheme extends ThemeEvent {
  const LoadTheme();
}

class ToggleDarkMode extends ThemeEvent {
  final bool isDark;

  const ToggleDarkMode(this.isDark);

  @override
  List<Object?> get props => [isDark];
}

class ToggleSystemTheme extends ThemeEvent {
  final bool useSystem;

  const ToggleSystemTheme(this.useSystem);

  @override
  List<Object?> get props => [useSystem];
}

class ChangeAccentColor extends ThemeEvent {
  final String colorKey;

  const ChangeAccentColor(this.colorKey);

  @override
  List<Object?> get props => [colorKey];
}

class ToggleCompactView extends ThemeEvent {
  final bool isCompact;

  const ToggleCompactView(this.isCompact);

  @override
  List<Object?> get props => [isCompact];
}

class ToggleShowCoverImages extends ThemeEvent {
  final bool showCovers;

  const ToggleShowCoverImages(this.showCovers);

  @override
  List<Object?> get props => [showCovers];
}

class ToggleAnimations extends ThemeEvent {
  final bool enabled;

  const ToggleAnimations(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

