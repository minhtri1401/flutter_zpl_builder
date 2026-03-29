/// Pure Dart ZPL string builder that replicates the output of
/// flutter_zpl_generator without importing the Flutter-dependent library.
///
/// This avoids the dart:ui dependency so the CLI can run via `dart run`.
library;

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

/// Label-level configuration settings for a ZPL print job.
///
/// Maps to ZPL commands like `~SD` (darkness), `^LL` (label length),
/// `^PW` (print width), `^PR` (print speed), and `^JM` (print density).
class ZplConfig {
  /// Darkness level (0-30). Maps to `~SD` command.
  final int? darkness;

  /// Label length in dots. Maps to `^LL` command.
  final int? labelLength;

  /// Print width in dots. Maps to `^PW` command.
  final int? printWidth;

  /// Print speed (1-14). Maps to `^PR` command.
  final int? printSpeed;

  /// The raw `^JM` value string ('A', 'B', etc.).
  final String? printDensityValue;

  /// Creates a ZPL configuration with optional label parameters.
  const ZplConfig({
    this.darkness,
    this.labelLength,
    this.printWidth,
    this.printSpeed,
    this.printDensityValue,
  });

  /// Serializes this configuration into ZPL command strings.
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

/// Converts an orientation enum name to its single-character ZPL code.
///
/// Returns 'N' (normal), 'R' (rotated 90), 'I' (inverted 180),
/// or 'B' (bottom-up 270).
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

/// Converts an alignment enum name to its single-character ZPL code.
///
/// Returns 'L' (left), 'C' (center), or 'R' (right).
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

/// Maps a [ZplPrintDensity] enum name to its `^JM` value string.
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

/// Base class for all ZPL commands.
///
/// Each subclass represents a single ZPL element (text, barcode, box, etc.)
/// and can serialize itself into a ZPL string via [toZpl].
abstract class ZplCmd {
  /// Serializes this command into a ZPL string fragment.
  String toZpl(ZplConfig config);

  /// Returns the estimated width in dots that this command occupies.
  int calculateWidth(ZplConfig config) => 0;
}

/// A text field command that produces `^FO`, `^A0`, `^FB`, and `^FD` blocks.
///
/// Supports alignment, orientation, reverse print, and multi-line wrapping.
class ZplTextCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// The text content to print.
  final String text;

  /// Font height in dots. Used in the `^A0` command.
  final int? fontHeight;

  /// Font width in dots. Used in the `^A0` command.
  final int? fontWidth;

  /// Orientation enum name: 'normal', 'rotated90', 'inverted180',
  /// or 'readFromBottomUp270'.
  final String orientation;

  /// Alignment enum name: 'left', 'center', or 'right'.
  final String? alignment;

  /// Left padding in dots, applied before text positioning.
  final int paddingLeft;

  /// Right padding in dots, reduces available text width.
  final int paddingRight;

  /// Maximum number of lines for text block wrapping.
  final int maxLines;

  /// Spacing between lines in dots for multi-line text.
  final int lineSpacing;

  /// Whether to enable reverse (white-on-black) printing via `^FR`.
  final bool reversePrint;

  /// Optional override for the available width calculation.
  final int? maxWidth;

  /// Creates a ZPL text command.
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

  /// Returns the estimated height in dots for this text block.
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

/// A barcode command supporting Code128, Code39, QR, DataMatrix, EAN-13,
/// and UPC-A formats.
class ZplBarcodeCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// The barcode data payload.
  final String data;

  /// Barcode type enum name: 'code128', 'code39', 'qrCode',
  /// 'dataMatrix', 'ean13', or 'upcA'.
  final String type;

  /// Barcode height in dots.
  final int height;

  /// Orientation enum name for the barcode.
  final String orientation;

  /// Creates a ZPL barcode command.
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

/// A graphic box command producing `^GB` output.
///
/// Draws a rectangular border with configurable thickness, corner rounding,
/// and optional reverse print.
class ZplBoxCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// Box width in dots.
  final int width;

  /// Box height in dots.
  final int height;

  /// Border thickness in dots.
  final int borderThickness;

  /// Corner rounding degree (0-8).
  final int cornerRounding;

  /// Line color: 'B' for black or 'W' for white.
  final String lineColor;

  /// Whether to enable reverse (white-on-black) printing via `^FR`.
  final bool reversePrint;

  /// Creates a ZPL box command.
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

/// A horizontal separator command that renders as either a box line
/// or a repeated character string.
class ZplSeparatorCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// Line thickness in dots (for box type separators).
  final int thickness;

  /// Left padding in dots.
  final int paddingLeft;

  /// Right padding in dots.
  final int paddingRight;

  /// Separator rendering type: 'box' or 'character'.
  final String type;

  /// The character to repeat (only used when [type] is 'character').
  final String character;

  /// Font height for character-type separators.
  final int fontHeight;

  /// Font width for character-type separators.
  final int fontWidth;

  /// Creates a ZPL separator command.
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

/// A graphic circle command producing `^GC` output.
class ZplGraphicCircleCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// Circle diameter in dots.
  final int diameter;

  /// Border thickness in dots.
  final int borderThickness;

  /// Line color: 'B' for black or 'W' for white.
  final String lineColor;

  /// Creates a ZPL graphic circle command.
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

/// A graphic ellipse command producing `^GE` output.
class ZplGraphicEllipseCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// Ellipse width in dots.
  final int width;

  /// Ellipse height in dots.
  final int height;

  /// Border thickness in dots.
  final int borderThickness;

  /// Line color: 'B' for black or 'W' for white.
  final String lineColor;

  /// Creates a ZPL graphic ellipse command.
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

/// A graphic diagonal line command producing `^GD` output.
class ZplGraphicDiagonalLineCmd extends ZplCmd {
  /// Horizontal position in dots.
  final int x;

  /// Vertical position in dots.
  final int y;

  /// Box width in dots that contains the line.
  final int width;

  /// Box height in dots that contains the line.
  final int height;

  /// Line thickness in dots.
  final int borderThickness;

  /// Line color: 'B' for black or 'W' for white.
  final String lineColor;

  /// Line orientation: 'R' (right-leaning) or 'L' (left-leaning).
  final String orientation;

  /// Creates a ZPL graphic diagonal line command.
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

/// A raw ZPL command that passes an arbitrary string directly to output.
class ZplRawCmd extends ZplCmd {
  /// The raw ZPL command string.
  final String command;

  /// Creates a raw ZPL passthrough command.
  ZplRawCmd({required this.command});

  @override
  String toZpl(ZplConfig config) => '$command\n';
}

/// A vertical column layout container that stacks children top-to-bottom.
///
/// Each child is repositioned at an incrementing Y offset based on the
/// estimated height of the previous child plus the [spacing] value.
class ZplColumnCmd extends ZplCmd {
  /// Horizontal position in dots for the column origin.
  final int x;

  /// Vertical position in dots for the column origin.
  final int y;

  /// Vertical spacing in dots between children.
  final int spacing;

  /// The list of child ZPL commands to stack vertically.
  final List<ZplCmd> children;

  /// Creates a ZPL column layout command.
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

/// Column data for a single cell within a [ZplGridRowCmd].
///
/// Uses a 12-unit grid system where [width] specifies how many grid units
/// this column spans.
class ZplGridColData {
  /// Number of grid units (out of 12) this column spans.
  final int width;

  /// Number of grid units to offset before this column.
  final int offset;

  /// The child ZPL command to render within this column.
  final ZplCmd child;

  /// Creates a grid column data object.
  ZplGridColData({required this.width, this.offset = 0, required this.child});
}

/// A horizontal grid row layout using a 12-unit column system.
///
/// Divides the label width into 12 equal units and positions each child
/// column according to its [ZplGridColData.width] and
/// [ZplGridColData.offset].
class ZplGridRowCmd extends ZplCmd {
  /// Horizontal position in dots for the row origin.
  final int x;

  /// Vertical position in dots for the row origin.
  final int y;

  /// The list of grid columns in this row.
  final List<ZplGridColData> children;

  /// Creates a ZPL grid row command.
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

/// Builds a complete ZPL label string from [config] and [commands].
///
/// Wraps the output with `^XA` (start) and `^XZ` (end) format markers,
/// with configuration commands emitted first, followed by each command
/// in order.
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
