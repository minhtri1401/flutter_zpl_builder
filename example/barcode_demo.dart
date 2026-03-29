// This file is used as an input payload for flutter_zpl_builder CLI.
import 'package:flutter_zpl_generator/src/zpl_configuration.dart';
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/zpl_barcode.dart';
import 'package:flutter_zpl_generator/src/zpl_separator.dart';
import 'package:flutter_zpl_generator/src/enums.dart';

final generator = ZplGenerator(
  config: const ZplConfiguration(
    printWidth: 812,
    labelLength: 600,
    printDensity: ZplPrintDensity.d8,
  ),
  commands: [
    // Title
    ZplText(
      x: 0,
      y: 20,
      text: 'BARCODE GALLERY',
      fontHeight: 40,
      fontWidth: 36,
      alignment: ZplAlignment.center,
    ),
    ZplSeparator(y: 75, thickness: 2, paddingLeft: 20, paddingRight: 20),

    // CODE 128
    ZplText(x: 20, y: 100, text: 'Code 128:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 20,
      y: 130,
      data: 'CODE-128-DEMO',
      type: ZplBarcodeType.code128,
      height: 60,
    ),

    // CODE 39
    ZplText(x: 420, y: 100, text: 'Code 39:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 420,
      y: 130,
      data: 'CODE39',
      type: ZplBarcodeType.code39,
      height: 60,
    ),

    ZplSeparator(y: 240, thickness: 1, paddingLeft: 20, paddingRight: 20),

    // EAN-13
    ZplText(x: 20, y: 260, text: 'EAN-13:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 20,
      y: 290,
      data: '123456789012',
      type: ZplBarcodeType.ean13,
      height: 60,
    ),

    // UPC-A
    ZplText(x: 420, y: 260, text: 'UPC-A:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 420,
      y: 290,
      data: '12345678901',
      type: ZplBarcodeType.upcA,
      height: 60,
    ),

    ZplSeparator(y: 400, thickness: 1, paddingLeft: 20, paddingRight: 20),

    // QR Code
    ZplText(x: 20, y: 420, text: 'QR Code:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 20,
      y: 450,
      data: 'https://github.com/minhtri1401',
      type: ZplBarcodeType.qrCode,
      height: 6,
    ),

    // Data Matrix
    ZplText(x: 420, y: 420, text: 'Data Matrix:', fontHeight: 20, fontWidth: 16),
    ZplBarcode(
      x: 420,
      y: 450,
      data: 'DataMatrix Data',
      type: ZplBarcodeType.dataMatrix,
      height: 6,
    ),
  ],
);
