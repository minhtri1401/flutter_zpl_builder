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
    printWidth: 576, // 72mm typical receipt
    labelLength: 800,
    printDensity: ZplPrintDensity.d8,
  ),
  commands: [
    ZplText(
      y: 20,
      text: 'ACME STORE',
      fontHeight: 40,
      fontWidth: 36,
      alignment: ZplAlignment.center,
    ),
    ZplText(
      y: 70,
      text: '123 Main Street',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.center,
    ),
    ZplText(
      y: 100,
      text: 'Cityville, ST 12345',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.center,
    ),
    
    ZplSeparator(y: 140, type: ZplSeparatorType.character, character: '='),
    
    // Receipt Header
    ZplGridRow(
      y: 170,
      children: [
        ZplGridCol(width: 8, child: ZplText(text: 'ITEM', fontHeight: 20, fontWidth: 16)),
        ZplGridCol(width: 4, child: ZplText(text: 'PRICE', fontHeight: 20, fontWidth: 16)),
      ],
    ),
    
    ZplSeparator(y: 200, type: ZplSeparatorType.character, character: '-'),

    // Hardcoded List (since AST ignores variables/maps)
    ZplColumn(
      y: 230,
      spacing: 15,
      children: [
        ZplGridRow(
          children: [
            ZplGridCol(width: 8, child: ZplText(text: 'Coffee', fontHeight: 20, fontWidth: 16)),
            ZplGridCol(width: 4, child: ZplText(text: '3.50', fontHeight: 20, fontWidth: 16)),
          ],
        ),
        ZplGridRow(
          children: [
            ZplGridCol(width: 8, child: ZplText(text: 'Bagel', fontHeight: 20, fontWidth: 16)),
            ZplGridCol(width: 4, child: ZplText(text: '2.50', fontHeight: 20, fontWidth: 16)),
          ],
        ),
        ZplGridRow(
          children: [
            ZplGridCol(width: 8, child: ZplText(text: 'Juice', fontHeight: 20, fontWidth: 16)),
            ZplGridCol(width: 4, child: ZplText(text: '4.00', fontHeight: 20, fontWidth: 16)),
          ],
        ),
      ]
    ),
    
    ZplSeparator(y: 350, type: ZplSeparatorType.character, character: '='),
    
    // Total
    ZplGridRow(
      y: 380,
      children: [
        ZplGridCol(width: 6, child: ZplText(text: 'TOTAL', fontHeight: 30, fontWidth: 24)),
        ZplGridCol(width: 6, child: ZplText(text: '\$10.00', fontHeight: 30, fontWidth: 24)),
      ],
    ),
    
    ZplSeparator(y: 430, thickness: 2),
    
    ZplText(
      y: 460,
      text: 'Thank you for shopping\nwith ACME Store!',
      fontHeight: 24,
      fontWidth: 20,
      alignment: ZplAlignment.center,
      maxLines: 2,
      lineSpacing: 10,
    ),
  ],
);
