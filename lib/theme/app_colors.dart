import 'package:flutter/material.dart';

// Every color in the app lives here. Before this file I had hex codes scattered
// across a dozen page files, so changing the look meant hunting down ~300 of them.
// Now it's one place — swap a value here and the whole app follows.
//
// 'abstract final' means nobody can create an AppColors object or extend it.
// It's just a namespace for the constants below: AppColors.primary, etc.
abstract final class AppColors {

  // ── Surfaces ──────────────────────────────────────────────────────────────

  // Page background. Very light gray rather than pure white so the white cards
  // sitting on top of it have an edge to read against
  static const Color background = Color(0xFFF8FAFC);

  // Cards, dialogs, sheets — anything that sits on top of the background
  static const Color card = Color(0xFFFFFFFF);

  // For surfaces nested INSIDE a card (avatar circles, dropdown fields).
  // A white box on a white card would be invisible, so this is a step darker
  static const Color cardAlt = Color(0xFFF1F5F9);

  // Hairline borders and divider lines between rows
  static const Color border = Color(0xFFE2E8F0);

  // Drop shadow for raised cards. The 0x14 at the front is the alpha channel —
  // that's about 8% opacity, so it reads as barely-there depth. On a light
  // background a strong shadow looks dated; the dashboard used solid black
  // before, which was invisible on the old dark theme but harsh on white
  static const Color shadow = Color(0x140F172A);

  // ── Brand ─────────────────────────────────────────────────────────────────

  // Navy blue — the main accent. Buttons, active tabs, focused inputs, links.
  // Blue is what business software uses because it reads as trustworthy;
  // this replaced the neon green that made the app feel like a consumer startup
  static const Color primary = Color(0xFF1D4ED8);

  // Muted teal, used rarely — only where two accents need to sit side by side
  static const Color secondary = Color(0xFF0E7490);

  // Text and icons placed ON TOP of a primary-colored button
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ── Status ────────────────────────────────────────────────────────────────
  // These three carry meaning, so they stay distinct from the navy accent.
  // All are darkened versions of the usual bright shades — on a white background
  // the bright ones don't have enough contrast to read at small pill sizes

  // Good news: Paid invoices, Low priority, completed work
  static const Color success = Color(0xFF047857);

  // Needs attention but isn't urgent: Pending payment, Normal priority, due today
  static const Color warning = Color(0xFFB45309);

  // Problems: Overdue invoices, High/Urgent priority, past due, destructive buttons
  static const Color danger = Color(0xFFDC2626);

  // ── Text ──────────────────────────────────────────────────────────────────

  // Headings and main body text
  static const Color text = Color(0xFF0F172A);

  // Supporting text — card subtitles, descriptions
  static const Color textSecondary = Color(0xFF475569);

  // The quietest text: section labels, timestamps, placeholder hints.
  // This one slate gray happens to read fine on both light and dark, so it's
  // the only color that survived the theme change unchanged
  static const Color muted = Color(0xFF64748B);

  // Greyed-out controls — a switch that can't be toggled, a disabled field.
  // Deliberately low contrast so it reads as "off", but not so pale that it
  // vanishes against the white card behind it
  static const Color disabled = Color(0xFF94A3B8);
}
