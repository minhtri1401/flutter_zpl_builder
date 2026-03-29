// This file is used as an input payload for flutter_zpl_builder CLI.
import 'package:flutter_zpl_generator/src/zpl_configuration.dart';
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/zpl_separator.dart';
import 'package:flutter_zpl_generator/src/enums.dart';

final generator = ZplGenerator(
  config: const ZplConfiguration(
    printWidth: 812,
    labelLength: 1100,
    printDensity: ZplPrintDensity.d8,
  ),
  commands: [
    ZplText(
      x: 0,
      y: 20,
      text: 'TEXT CAPABILITIES',
      fontHeight: 40,
      fontWidth: 36,
      alignment: ZplAlignment.center,
    ),
    ZplSeparator(y: 75, thickness: 2),

    // Sizes
    ZplText(x: 20, y: 100, text: 'Sizes:', fontHeight: 20, fontWidth: 16),
    ZplText(
      x: 20,
      y: 130,
      text: 'Small Text (12x10)',
      fontHeight: 12,
      fontWidth: 10,
    ),
    ZplText(
      x: 20,
      y: 155,
      text: 'Medium Text (24x20)',
      fontHeight: 24,
      fontWidth: 20,
    ),
    ZplText(x: 20, y: 195, text: 'Large Text', fontHeight: 48, fontWidth: 40),

    ZplSeparator(y: 260, thickness: 1),

    // Weights & styles
    ZplText(x: 20, y: 280, text: 'Weights:', fontHeight: 20, fontWidth: 16),
    ZplText(
      x: 20,
      y: 310,
      text: 'Normal (Font 0)',
      fontHeight: 24,
      fontWidth: 20,
    ),
    ZplText(
      x: 300,
      y: 310,
      text: 'Bold / Reverse',
      fontHeight: 24,
      fontWidth: 20,
      reversePrint: true,
    ),

    ZplSeparator(y: 360, thickness: 1),

    // Orientation
    // Rotated 90/270 text extends vertically: charCount * fontWidth dots.
    // "90 deg" = 6 chars * 20 = 120 dots; "270 deg" = 7 chars * 20 = 140 dots.
    ZplText(x: 20, y: 380, text: 'Orientation:', fontHeight: 20, fontWidth: 16),
    ZplText(
      x: 20,
      y: 420,
      text: '90 deg',
      fontHeight: 24,
      fontWidth: 20,
      orientation: ZplOrientation.rotated90,
    ),
    ZplText(
      x: 200,
      y: 450,
      text: '180 deg',
      fontHeight: 24,
      fontWidth: 20,
      orientation: ZplOrientation.inverted180,
    ),
    ZplText(
      x: 400,
      y: 420,
      text: '270 deg',
      fontHeight: 24,
      fontWidth: 20,
      orientation: ZplOrientation.readFromBottomUp270,
    ),

    ZplSeparator(y: 600, thickness: 1),

    // Alignment
    ZplText(x: 20, y: 620, text: 'Alignment:', fontHeight: 20, fontWidth: 16),
    ZplText(
      x: 0,
      y: 660,
      text: 'Left Aligned Box',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.left,
    ),
    ZplText(
      x: 0,
      y: 700,
      text: 'Right Aligned Box',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.right,
    ),
    ZplText(
      x: 0,
      y: 740,
      text: 'Center Aligned Box',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.center,
    ),

    ZplSeparator(y: 800, thickness: 1),

    // Text Block Wrapper
    ZplText(x: 20, y: 820, text: 'Text Block Wrapping:', fontHeight: 20, fontWidth: 16),
    ZplText(
      x: 20,
      y: 860,
      text: 'This is a long text block that will automatically wrap to multiple lines when it exceeds the specified maximum width. It handles proper spacing and maintains the selected font size across lines.',
      fontHeight: 20,
      fontWidth: 16,
      maxLines: 4,
      lineSpacing: 4,
    ),
  ],
);
