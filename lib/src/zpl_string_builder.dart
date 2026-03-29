/// Pure Dart ZPL string builder that replicates the output of
/// flutter_zpl_generator without importing the Flutter-dependent library.
///
/// This avoids the dart:ui dependency so the CLI can run via `dart run`.

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

class ZplConfig {
  final int? darkness;
  final int? labelLength;
  final int? printWidth;
  final int? printSpeed;
  final String? printDensityValue; // The raw ^JM value ('A', 'B', etc.)

  const ZplConfig({
    this.darkness,
    this.labelLength,
    this.printWidth,
    this.printSpeed,
    this.printDensityValue,
  });

  String toZpl() {
    final sb = StringBuffer();
    if (darkness != null) {
      sb.writeln('~SD${darkness.toString().padLeft(2, '0')}');
    }
    if (labelLength != null) sb.writeln('^LL$labelLength');
    if (printWidth != null) sb.writeln('^PW$printWidth');
    if (printSpeed != null) sb.writeln('^PR$printSpeed');
    if (printDensityValue != null) sb.writeln('^JM$printDensityValue');
    return sb.toString();
  }
}

// ---------------------------------------------------------------------------
// Orientation / alignment / barcode type helpers
// ---------------------------------------------------------------------------

String orientationCode(String enumName) {
  switch (enumName) {
    case 'normal':
      return 'N';
    case 'rotated90':
      return 'R';
    case 'inverted180':
      return 'I';
    case 'readFromBottomUp270':
      return 'B';
    default:
      return 'N';
  }
}

String alignmentCode(String enumName) {
  switch (enumName) {
    case 'center':
      return 'C';
    case 'right':
      return 'R';
    default:
      return 'L';
  }
}

/// Maps ZplPrintDensity enum name to the ^JM value string.
String printDensityValue(String enumName) {
  switch (enumName) {
    case 'normal':
    case 'd8':
      return 'A';
    case 'half':
      return 'B';
    case 'd6':
    case 'd12':
    case 'd24':
      return 'A';
    default:
      return 'A';
  }
}

// ---------------------------------------------------------------------------
// Command models (pure data, no Flutter)
// ---------------------------------------------------------------------------

abstract class ZplCmd {
  String toZpl(ZplConfig config);
  int calculateWidth(ZplConfig config) => 0;
}

class ZplTextCmd extends ZplCmd {
  final int x, y;
  final String text;
  final int? fontHeight, fontWidth;
  final String orientation; // enum name: 'normal', 'rotated90', ...
  final String? alignment; // enum name: 'left', 'center', 'right', null
  final int paddingLeft, paddingRight;
  final int maxLines, lineSpacing;
  final bool reversePrint;
  final int? maxWidth;

  ZplTextCmd({
    this.x = 0,
    this.y = 0,
    required this.text,
    this.fontHeight,
    this.fontWidth,
    this.orientation = 'normal',
    this.alignment,
    this.paddingLeft = 0,
    this.paddingRight = 0,
    this.maxLines = 1,
    this.lineSpacing = 0,
    this.reversePrint = false,
    this.maxWidth,
  });

  @override
  String toZpl(ZplConfig config) {
    final sb = StringBuffer();
    final effectiveWidth = maxWidth ?? config.printWidth ?? 406;
    final oc = orientationCode(orientation);

    if (alignment != null && alignment != 'left') {
      final availableWidth = effectiveWidth - paddingLeft - paddingRight;

      if (maxWidth != null) {
        sb.writeln('^FO$x,$y');
        _writeFontCmd(sb, oc);
        final jc = alignmentCode(alignment!);
        sb.writeln('^FB$availableWidth,$maxLines,$lineSpacing,$jc,0');
        if (reversePrint) sb.writeln('^FR');
        sb.writeln('^FD$text^FS');
      } else if (x == 0) {
        sb.writeln('^FO0,$y');
        _writeFontCmd(sb, oc);
        final jc = alignmentCode(alignment!);
        sb.writeln('^FB$availableWidth,$maxLines,$lineSpacing,$jc,0');
        if (reversePrint) sb.writeln('^FR');
        sb.writeln('^FD$text^FS');
      } else {
        sb.writeln('^FO$x,$y');
        _writeFontCmd(sb, oc);
        if (maxLines > 1) {
          final wrapWidth = effectiveWidth - x - paddingRight;
          sb.writeln('^FB$wrapWidth,$maxLines,$lineSpacing,L,0');
        }
        if (reversePrint) sb.writeln('^FR');
        sb.writeln('^FD$text^FS');
      }
    } else {
      final alignedX = x + paddingLeft;
      sb.writeln('^FO$alignedX,$y');
      _writeFontCmd(sb, oc);
      if (maxLines > 1) {
        final wrapWidth = effectiveWidth - alignedX - paddingRight;
        sb.writeln('^FB$wrapWidth,$maxLines,$lineSpacing,L,0');
      }
      if (reversePrint) sb.writeln('^FR');
      sb.writeln('^FD$text^FS');
    }
    return sb.toString();
  }

  void _writeFontCmd(StringBuffer sb, String oc) {
    sb.writeln('^A0$oc,${fontHeight ?? ''},${fontWidth ?? ''}');
  }

  int calculateHeight() {
    final h = fontHeight ?? 12;
    return (h * maxLines) + (lineSpacing * (maxLines - 1));
  }

  @override
  int calculateWidth(ZplConfig config) {
    final baseHeight = fontHeight ?? 12;
    final widthScale = (fontWidth ?? 10) / 10.0;
    final avgCharWidth = (baseHeight * 0.4 * widthScale).round();
    return text.length * avgCharWidth + paddingLeft + paddingRight;
  }
}

class ZplBarcodeCmd extends ZplCmd {
  final int x, y;
  final String data;
  final String type; // enum name: 'code128', 'code39', etc.
  final int height;
  final String orientation;

  ZplBarcodeCmd({
    this.x = 0,
    this.y = 0,
    required this.data,
    this.type = 'code128',
    required this.height,
    this.orientation = 'normal',
  });

  @override
  String toZpl(ZplConfig config) {
    final sb = StringBuffer();
    final oc = orientationCode(orientation);
    sb.writeln('^FO$x,$y');

    switch (type) {
      case 'code128':
        sb.writeln('^BC$oc,$height,Y,N,N,A');
        sb.writeln('^FD$data^FS');
        break;
      case 'code39':
        sb.writeln('^B3$oc,N,$height,Y,N');
        sb.writeln('^FD$data^FS');
        break;
      case 'qrCode':
        sb.writeln('^BQ$oc,2,3');
        sb.writeln('^FD$data^FS');
        break;
      case 'dataMatrix':
        sb.writeln('^BX$oc,$height,200');
        sb.writeln('^FD$data^FS');
        break;
      case 'ean13':
        sb.writeln('^BE$oc,$height,Y,N');
        sb.writeln('^FD$data^FS');
        break;
      case 'upcA':
        sb.writeln('^BU$oc,$height,Y,N,N');
        sb.writeln('^FD$data^FS');
        break;
    }
    return sb.toString();
  }
}

class ZplBoxCmd extends ZplCmd {
  final int x, y, width, height, borderThickness, cornerRounding;
  final String lineColor;
  final bool reversePrint;

  ZplBoxCmd({
    this.x = 0,
    this.y = 0,
    required this.width,
    required this.height,
    this.borderThickness = 1,
    this.lineColor = 'B',
    this.cornerRounding = 0,
    this.reversePrint = false,
  });

  @override
  String toZpl(ZplConfig config) {
    final sb = StringBuffer();
    sb.writeln('^FO$x,$y');
    if (reversePrint) sb.writeln('^FR');
    sb.writeln('^GB$width,$height,$borderThickness,$lineColor,$cornerRounding^FS');
    return sb.toString();
  }

  @override
  int calculateWidth(ZplConfig config) => width;
}

class ZplSeparatorCmd extends ZplCmd {
  final int x, y, thickness, paddingLeft, paddingRight;
  final String type; // enum name: 'box', 'character'
  final String character;
  final int fontHeight, fontWidth;

  ZplSeparatorCmd({
    this.x = 0,
    this.y = 0,
    this.thickness = 1,
    this.type = 'box',
    this.character = '-',
    this.paddingLeft = 0,
    this.paddingRight = 0,
    this.fontHeight = 12,
    this.fontWidth = 10,
  });

  @override
  String toZpl(ZplConfig config) {
    final labelWidth = config.printWidth ?? 406;

    if (type == 'box') {
      final startX = x + paddingLeft;
      final lineWidth = labelWidth - paddingLeft - paddingRight;
      return ZplBoxCmd(
        x: startX,
        y: y,
        width: lineWidth.clamp(1, labelWidth),
        height: thickness,
      ).toZpl(config);
    } else {
      final availableWidth = labelWidth - paddingLeft - paddingRight;
      final charCount = (availableWidth / fontWidth).floor();
      final separatorText = character * charCount;
      return ZplTextCmd(
        x: x + paddingLeft,
        y: y,
        text: separatorText,
        fontHeight: fontHeight,
        fontWidth: fontWidth,
      ).toZpl(config);
    }
  }
}

class ZplGraphicCircleCmd extends ZplCmd {
  final int x, y, diameter, borderThickness;
  final String lineColor;

  ZplGraphicCircleCmd({
    this.x = 0,
    this.y = 0,
    required this.diameter,
    this.borderThickness = 1,
    this.lineColor = 'B',
  });

  @override
  String toZpl(ZplConfig config) {
    return '^FO$x,$y\n^GC$diameter,$borderThickness,$lineColor^FS\n';
  }
}

class ZplGraphicEllipseCmd extends ZplCmd {
  final int x, y, width, height, borderThickness;
  final String lineColor;

  ZplGraphicEllipseCmd({
    this.x = 0,
    this.y = 0,
    required this.width,
    required this.height,
    this.borderThickness = 1,
    this.lineColor = 'B',
  });

  @override
  String toZpl(ZplConfig config) {
    return '^FO$x,$y\n^GE$width,$height,$borderThickness,$lineColor^FS\n';
  }
}

class ZplGraphicDiagonalLineCmd extends ZplCmd {
  final int x, y, width, height, borderThickness;
  final String lineColor, orientation;

  ZplGraphicDiagonalLineCmd({
    this.x = 0,
    this.y = 0,
    required this.width,
    required this.height,
    this.borderThickness = 1,
    this.lineColor = 'B',
    this.orientation = 'R',
  });

  @override
  String toZpl(ZplConfig config) {
    return '^FO$x,$y\n^GD$width,$height,$borderThickness,$lineColor,$orientation^FS\n';
  }
}

class ZplRawCmd extends ZplCmd {
  final String command;

  ZplRawCmd({required this.command});

  @override
  String toZpl(ZplConfig config) => '$command\n';
}

class ZplColumnCmd extends ZplCmd {
  final int x, y, spacing;
  final List<ZplCmd> children;

  ZplColumnCmd({
    this.x = 0,
    this.y = 0,
    this.spacing = 10,
    required this.children,
  });

  @override
  String toZpl(ZplConfig config) {
    final sb = StringBuffer();
    var currentY = y;

    for (final child in children) {
      final updated = _positionChild(child, x, currentY);
      sb.write(updated.toZpl(config));
      currentY += _estimateHeight(child) + spacing;
    }
    return sb.toString();
  }

  ZplCmd _positionChild(ZplCmd child, int newX, int newY) {
    if (child is ZplTextCmd) {
      return ZplTextCmd(
        x: newX, y: newY, text: child.text,
        fontHeight: child.fontHeight, fontWidth: child.fontWidth,
        orientation: child.orientation, alignment: child.alignment,
        paddingLeft: child.paddingLeft, paddingRight: child.paddingRight,
        maxLines: child.maxLines, lineSpacing: child.lineSpacing,
        reversePrint: child.reversePrint,
      );
    }
    if (child is ZplBoxCmd) {
      return ZplBoxCmd(
        x: newX, y: newY, width: child.width, height: child.height,
        borderThickness: child.borderThickness, cornerRounding: child.cornerRounding,
        reversePrint: child.reversePrint,
      );
    }
    if (child is ZplSeparatorCmd) {
      return ZplSeparatorCmd(
        x: newX, y: newY, thickness: child.thickness,
        type: child.type, character: child.character,
        paddingLeft: child.paddingLeft, paddingRight: child.paddingRight,
        fontHeight: child.fontHeight, fontWidth: child.fontWidth,
      );
    }
    if (child is ZplBarcodeCmd) {
      return ZplBarcodeCmd(
        x: newX, y: newY, data: child.data,
        type: child.type, height: child.height, orientation: child.orientation,
      );
    }
    return child;
  }

  int _estimateHeight(ZplCmd child) {
    if (child is ZplTextCmd) return child.calculateHeight();
    if (child is ZplBarcodeCmd) return child.height;
    if (child is ZplBoxCmd) return child.height;
    if (child is ZplSeparatorCmd) return child.thickness;
    return 20;
  }
}

class ZplGridColData {
  final int width;
  final int offset;
  final ZplCmd child;

  ZplGridColData({required this.width, this.offset = 0, required this.child});
}

class ZplGridRowCmd extends ZplCmd {
  final int x, y;
  final List<ZplGridColData> children;

  ZplGridRowCmd({this.x = 0, this.y = 0, required this.children});

  @override
  String toZpl(ZplConfig config) {
    final labelWidth = config.printWidth ?? 406;
    final unitWidth = labelWidth / 12.0;
    final sb = StringBuffer();
    int actualX = x;

    for (final col in children) {
      actualX += (col.offset * unitWidth).round();
      final colWidthDots = (col.width * unitWidth).round();
      final updated = _positionChild(col.child, actualX, y, colWidthDots);
      sb.write(updated.toZpl(config));
      actualX += colWidthDots;
    }
    return sb.toString();
  }

  ZplCmd _positionChild(ZplCmd child, int newX, int newY, int availableWidth) {
    if (child is ZplTextCmd) {
      return ZplTextCmd(
        x: newX, y: newY, text: child.text,
        fontHeight: child.fontHeight, fontWidth: child.fontWidth,
        orientation: child.orientation, alignment: child.alignment,
        paddingLeft: child.paddingLeft, paddingRight: child.paddingRight,
        maxLines: child.maxLines, lineSpacing: child.lineSpacing,
        reversePrint: child.reversePrint, maxWidth: availableWidth,
      );
    }
    if (child is ZplColumnCmd) {
      return ZplColumnCmd(
        x: newX, y: newY, spacing: child.spacing, children: child.children,
      );
    }
    if (child is ZplBoxCmd) {
      return ZplBoxCmd(
        x: newX, y: newY, width: child.width, height: child.height,
        borderThickness: child.borderThickness, cornerRounding: child.cornerRounding,
        reversePrint: child.reversePrint,
      );
    }
    if (child is ZplSeparatorCmd) {
      return ZplSeparatorCmd(
        x: newX, y: newY, thickness: child.thickness,
        type: child.type, character: child.character,
        paddingLeft: child.paddingLeft, paddingRight: child.paddingRight,
        fontHeight: child.fontHeight, fontWidth: child.fontWidth,
      );
    }
    if (child is ZplBarcodeCmd) {
      return ZplBarcodeCmd(
        x: newX, y: newY, data: child.data,
        type: child.type, height: child.height, orientation: child.orientation,
      );
    }
    return child;
  }
}

// ---------------------------------------------------------------------------
// Top-level generator
// ---------------------------------------------------------------------------

/// Builds a complete ZPL label string from config + commands.
String buildZpl(ZplConfig config, List<ZplCmd> commands) {
  final sb = StringBuffer();
  sb.writeln('^XA');
  sb.write(config.toZpl());
  for (final cmd in commands) {
    sb.write(cmd.toZpl(config));
  }
  sb.writeln('^XZ');
  return sb.toString();
}
