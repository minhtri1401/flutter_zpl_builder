// This file is used as an input payload for flutter_zpl_builder CLI.
import 'package:flutter_zpl_generator/src/zpl_configuration.dart';
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/zpl_separator.dart';
import 'package:flutter_zpl_generator/src/zpl_column.dart';
import 'package:flutter_zpl_generator/src/zpl_grid_row.dart';
import 'package:flutter_zpl_generator/src/zpl_grid_col.dart';
import 'package:flutter_zpl_generator/src/enums.dart';

final generator = ZplGenerator(
  config: const ZplConfiguration(
    printWidth: 812,
    labelLength: 1400,
    printDensity: ZplPrintDensity.d8,
  ),
  commands: [
    // Title
    ZplText(
      x: 0,
      y: 20,
      text: 'LAYOUT CONTAINERS',
      fontHeight: 40,
      fontWidth: 36,
      alignment: ZplAlignment.center,
    ),
    ZplSeparator(y: 75, thickness: 2),

    // === ZplColumn ===
    ZplText(
      x: 20,
      y: 100,
      text: 'ZplColumn (vertical stack):',
      fontHeight: 20,
      fontWidth: 16,
    ),
    ZplColumn(
      x: 20,
      y: 130,
      spacing: 5,
      children: [
        ZplText(text: 'Line 1 - auto Y', fontHeight: 20, fontWidth: 16),
        ZplText(text: 'Line 2 - auto Y', fontHeight: 20, fontWidth: 16),
        ZplText(text: 'Line 3 - auto Y', fontHeight: 20, fontWidth: 16),
        ZplSeparator(thickness: 1),
        ZplText(text: 'After separator', fontHeight: 20, fontWidth: 16),
      ],
    ),

    ZplSeparator(y: 300, thickness: 2),

    // === ZplGridRow - 2 columns (6+6) ===
    ZplText(
      x: 20,
      y: 325,
      text: 'ZplGridRow - 2 columns (6 + 6):',
      fontHeight: 20,
      fontWidth: 16,
    ),
    ZplGridRow(
      y: 355,
      children: [
        ZplGridCol(
          width: 6,
          child: ZplColumn(
            children: [
              ZplText(text: 'LEFT COLUMN', fontHeight: 22, fontWidth: 18),
              ZplText(
                text: 'Width: 6/12 = 50%',
                fontHeight: 18,
                fontWidth: 14,
              ),
              ZplText(text: 'Auto-positioned', fontHeight: 18, fontWidth: 14),
            ],
          ),
        ),
        ZplGridCol(
          width: 6,
          child: ZplColumn(
            children: [
              ZplText(text: 'RIGHT COLUMN', fontHeight: 22, fontWidth: 18),
              ZplText(
                text: 'Width: 6/12 = 50%',
                fontHeight: 18,
                fontWidth: 14,
              ),
              ZplText(text: 'Auto-positioned', fontHeight: 18, fontWidth: 14),
            ],
          ),
        ),
      ],
    ),
  ],
);
