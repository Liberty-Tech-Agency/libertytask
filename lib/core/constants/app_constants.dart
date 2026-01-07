// LibertyTask Constants
// Spacing, radius, and other design constants from the UX specification

class AppSpacing {
  AppSpacing._();

  /// 4px - Minimal spacing
  static const double xs = 4.0;

  /// 8px - Tight spacing
  static const double sm = 8.0;

  /// 12px - Default element spacing
  static const double md = 12.0;

  /// 16px - Section padding
  static const double lg = 16.0;

  /// 20px - Container padding
  static const double xl = 20.0;

  /// 24px - Large gaps
  static const double xxl = 24.0;

  /// 32px - Section gaps
  static const double xxxl = 32.0;

  /// 40px - Major section spacing
  static const double x4l = 40.0;

  /// 48px - Screen padding
  static const double x5l = 48.0;

  // ============== Specific Layout Values ==============

  /// Header height (56px normal, 72px planning mode)
  static const double headerHeight = 56.0;
  static const double headerHeightPlanning = 72.0;

  /// Section header height
  static const double sectionHeaderHeight = 56.0;

  /// Task item minimum height
  static const double taskItemMinHeight = 52.0;

  /// Client item height
  static const double clientItemHeight = 56.0;

  /// Quick-add input height
  static const double quickAddHeight = 44.0;

  /// Subtask item height
  static const double subtaskItemHeight = 44.0;

  /// Checkbox size
  static const double checkboxSize = 22.0;

  /// Urgency indicator size
  static const double urgencyIndicatorSize = 28.0;

  /// Client avatar size
  static const double clientAvatarSize = 36.0;

  /// Modal client avatar size
  static const double clientAvatarSizeLarge = 40.0;

  /// Quick-add button size
  static const double quickAddButtonSize = 28.0;

  /// Close button size
  static const double closeButtonSize = 32.0;

  /// Drag handle visible size
  static const double dragHandleSize = 12.0;

  /// Drag handle touch target
  static const double dragHandleTouchSize = 20.0;

  /// Modal drag handle width
  static const double modalDragHandleWidth = 40.0;

  /// Modal drag handle height
  static const double modalDragHandleHeight = 4.0;

  // ============== Padding Values ==============

  /// Screen horizontal padding
  static const double screenPaddingH = 16.0;

  /// Header horizontal padding
  static const double headerPaddingH = 20.0;

  /// Section horizontal padding
  static const double sectionPaddingH = 16.0;

  /// Section body padding
  static const double sectionBodyPadding = 12.0;

  /// Task item horizontal padding
  static const double taskItemPaddingH = 12.0;

  /// Task item vertical padding
  static const double taskItemPaddingV = 14.0;

  /// Modal content horizontal padding
  static const double modalPaddingH = 20.0;

  /// Bottom safe area + extra padding
  static const double bottomPadding = 100.0;

  /// Top padding below header
  static const double contentTopPadding = 16.0;
}

class AppRadius {
  AppRadius._();

  /// 6px - Buttons, small elements
  static const double sm = 6.0;

  /// 8px - Inputs, badges
  static const double md = 8.0;

  /// 10px - Quick-add, client avatar
  static const double lg = 10.0;

  /// 12px - Cards, task items
  static const double xl = 12.0;

  /// 16px - Section containers
  static const double xxl = 16.0;

  /// 24px - Modals
  static const double xxxl = 24.0;

  /// Full circle
  static const double full = 9999.0;
}

/// Responsive breakpoints
class AppBreakpoints {
  AppBreakpoints._();

  /// Mobile breakpoint (< 600px)
  static const double mobile = 600.0;

  /// Tablet breakpoint (600px - 900px)
  static const double tablet = 900.0;

  /// Desktop breakpoint (> 900px)
  static const double desktop = 1200.0;

  /// Maximum content width for centered layouts
  static const double maxContentWidth = 1400.0;

  /// Grid column count based on width
  static int getColumnCount(double width) {
    if (width >= desktop) return 3;
    if (width >= tablet) return 2;
    return 1;
  }
}

class AppSizes {
  AppSizes._();

  /// Maximum tasks shown in home mode
  static const int maxVisibleTasks = 3;

  /// Maximum lines for task title
  static const int taskTitleMaxLines = 2;

  /// Maximum lines for modal task title
  static const int modalTitleMaxLines = 3;

  /// Long press duration for drag (ms)
  static const int longPressDuration = 200;

  /// Modal max height percentage
  static const double modalMaxHeightPercent = 0.8;

  /// Modal min height
  static const double modalMinHeight = 300.0;

  /// Backdrop blur sigma
  static const double backdropBlur = 24.0;

  /// Grid pattern size (for background)
  static const double gridSize = 64.0;

  /// Glow orb size
  static const double glowOrbSize = 300.0;
}
