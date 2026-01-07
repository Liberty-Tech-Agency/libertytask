import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// LibertyTask Typography System
/// Based on the UX Specification & Liberty Tech UI Requirements
/// Uses Raleway for elegant headings, Poppins for body text
class AppTypography {
  AppTypography._();

  // ============== Base Text Styles ==============
  static TextStyle get _headingStyle => GoogleFonts.raleway();
  static TextStyle get _bodyStyle => GoogleFonts.poppins();

  // ============== Heading Styles ==============

  /// App title - "LibertyTask" in header (20px, Semibold)
  static TextStyle get heading1 => _headingStyle.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// Section titles (16px, Semibold)
  static TextStyle get heading2 => _headingStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  /// Modal titles (18px, Semibold)
  static TextStyle get heading3 => _headingStyle.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  // ============== Body Text Styles ==============

  /// Primary body text (16px, Regular)
  static TextStyle get bodyLarge => _bodyStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  /// Task text, client names (15px, Regular/Medium)
  static TextStyle get bodyMedium => _bodyStyle.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  /// Secondary text, placeholders (14px, Regular)
  static TextStyle get bodySmall => _bodyStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  // ============== Label & Caption Styles ==============

  /// Labels, badges (12px, Bold, Uppercase)
  static TextStyle get label => _bodyStyle.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.05,
    color: AppColors.textMuted,
  );

  /// Small captions (11px, Medium)
  static TextStyle get caption => _bodyStyle.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.02,
    color: AppColors.textMuted,
  );

  // ============== Button Text Styles ==============

  /// Primary button text (15px, Semibold)
  static TextStyle get buttonLarge => _bodyStyle.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: Colors.white,
  );

  /// Secondary button text (14px, Medium)
  static TextStyle get buttonMedium => _bodyStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.slate300,
  );

  /// Small button text (12px, Medium)
  static TextStyle get buttonSmall => _bodyStyle.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.slate300,
  );

  // ============== Special Text Styles ==============

  /// Planning mode badge (10px, Bold, Uppercase)
  static TextStyle get planningBadge => _bodyStyle.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
    color: AppColors.cyan300,
  );

  /// Urgency indicator text (11-12px, Bold)
  static TextStyle get urgencyText => _bodyStyle.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
  );

  /// Task count badge (14px, Regular)
  static TextStyle get taskCount => _bodyStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.slate400,
  );

  /// Completed task text (15px, Regular, Strikethrough)
  static TextStyle get taskCompleted => bodyMedium.copyWith(
    color: AppColors.slate500,
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.slate500,
  );

  /// Quick-add placeholder (14px, Regular)
  static TextStyle get placeholder => _bodyStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    color: AppColors.slate500,
  );

  /// Input text (14px, Regular)
  static TextStyle get input => _bodyStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  /// Client name in modal/list (15px, Medium)
  static TextStyle get clientName => _bodyStyle.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  /// Avatar initial (16-18px, Bold)
  static TextStyle get avatarInitial => _bodyStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
    color: Colors.white,
  );

  /// Section label in modals (11px, Bold, Uppercase)
  static TextStyle get sectionLabel => _bodyStyle.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.05,
    color: AppColors.slate400,
  );

  /// Subtask count (same as sectionLabel but cyan)
  static TextStyle get subtaskCount => sectionLabel.copyWith(
    color: AppColors.cyan400,
  );
}
