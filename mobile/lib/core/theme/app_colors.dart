import 'package:flutter/material.dart';

/// Central palette from the approved Helping Hands brand identity.
abstract final class AppColors {
  static const ink = Color(0xFF282521);
  static const inkSoft = Color(0xFF49423D);
  static const cream = Color(0xFFF7F1E7);
  static const white = Color(0xFFFFFDFA);
  static const peach = Color(0xFFF0D8C8);
  static const persimmon = Color(0xFFC8563B);
  static const persimmonPressed = Color(0xFFA9432D);
  static const action = persimmonPressed;
  static const ochre = Color(0xFFD2A44A);
  static const sage = Color(0xFF82917B);
  static const line = Color(0xFFD9CFC2);
  static const muted = Color(0xFF756C63);
  static const success = Color(0xFF416C51);
  static const warning = Color(0xFF8B5B12);
  static const error = Color(0xFFA33D32);
  static const info = Color(0xFF37677A);

  // Compatibility names keep existing feature code on the shared tokens.
  static const canvas = cream;
  static const navy = ink;
  static const teal = action;
  static const supportingText = muted;
  static const border = line;
  static const phaseBadge = peach;
  static const phaseText = ink;
  static const selectedSurface = peach;
  static const selectedText = ink;
  static const scopeSurface = peach;
  static const warningBackground = peach;
  static const warningText = warning;
  static const signOutBackground = peach;
  static const signOutBorder = persimmon;
}
