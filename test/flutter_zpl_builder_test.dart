import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:flutter_zpl_builder/flutter_zpl_builder.dart';
import 'package:test/test.dart';

String _generateZpl(String source) {
  final result = parseString(
    content: source,
    featureSet: FeatureSet.latestLanguageVersion(),
    throwIfDiagnostics: false,
  );
  final visitor = ZplGeneratorVisitor();
  result.unit.visitChildren(visitor);
  expect(visitor.generatorNodes, isNotEmpty, reason: 'No ZplGenerator found in source');
  final parser = ZplNodeParser();
  return parser.parseGenerator(visitor.generatorNodes.first);
}

void main() {
  group('ZplGeneratorVisitor', () {
    test('detects InstanceCreationExpression', () {
      final source = '''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'Hi')]);
''';
      final result = parseString(
        content: source,
        featureSet: FeatureSet.latestLanguageVersion(),
        throwIfDiagnostics: false,
      );
      final visitor = ZplGeneratorVisitor();
      result.unit.visitChildren(visitor);
      expect(visitor.generatorNodes.length, 1);
    });

    test('detects multiple generators', () {
      final source = '''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final a = ZplGenerator(commands: [ZplText(text: 'A')]);
final b = ZplGenerator(commands: [ZplText(text: 'B')]);
''';
      final result = parseString(
        content: source,
        featureSet: FeatureSet.latestLanguageVersion(),
        throwIfDiagnostics: false,
      );
      final visitor = ZplGeneratorVisitor();
      result.unit.visitChildren(visitor);
      expect(visitor.generatorNodes.length, 2);
    });

    test('returns empty when no ZplGenerator exists', () {
      final source = 'final x = 42;';
      final result = parseString(
        content: source,
        featureSet: FeatureSet.latestLanguageVersion(),
        throwIfDiagnostics: false,
      );
      final visitor = ZplGeneratorVisitor();
      result.unit.visitChildren(visitor);
      expect(visitor.generatorNodes, isEmpty);
    });
  });

  group('ZplNodeParser - literal parsers', () {
    test('parses string literal', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'Hello AST')]);
''');
      expect(zpl, contains('Hello AST'));
    });

    test('parses int literal for position', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(x: 50, y: 100, text: 'Pos')]);
''');
      expect(zpl, contains('^FO50,100'));
    });

    test('parses bool literal (reversePrint)', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'Rev', reversePrint: true)]);
''');
      expect(zpl, contains('^FR'));
    });

    test('bool literal defaults to false', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'NoRev')]);
''');
      expect(zpl, isNot(contains('^FR')));
    });
  });

  group('ZplNodeParser - ZplText', () {
    test('parses fontHeight and fontWidth', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [
  ZplText(text: 'Sized', fontHeight: 40, fontWidth: 36),
]);
''');
      expect(zpl, contains('^A0N,40,36'));
    });

    test('parses alignment enum', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(commands: [
  ZplText(text: 'Centered', alignment: ZplAlignment.center),
]);
''');
      expect(zpl, contains('^FB'));
      expect(zpl, contains(',C,'));
    });

    test('parses orientation enum', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(commands: [
  ZplText(x: 20, y: 20, text: 'Rotated', orientation: ZplOrientation.rotated90, fontHeight: 24, fontWidth: 20),
]);
''');
      expect(zpl, contains('^A0R,24,20'));
    });

    test('parses maxLines and lineSpacing', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(commands: [
  ZplText(text: 'Wrapped text', maxLines: 3, lineSpacing: 5, alignment: ZplAlignment.center),
]);
''');
      expect(zpl, contains(',3,5,C,'));
    });
  });

  group('ZplNodeParser - ZplBox', () {
    test('parses box with reversePrint bool', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_box.dart';
final label = ZplGenerator(commands: [
  ZplBox(x: 10, y: 20, width: 100, height: 50, reversePrint: true),
]);
''');
      expect(zpl, contains('^FR'));
      expect(zpl, contains('^GB100,50,'));
    });

    test('parses box with cornerRounding', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_box.dart';
final label = ZplGenerator(commands: [
  ZplBox(x: 0, y: 0, width: 200, height: 100, borderThickness: 3, cornerRounding: 5),
]);
''');
      expect(zpl, contains('^GB200,100,3,B,5'));
    });
  });

  group('ZplNodeParser - ZplBarcode', () {
    test('parses barcode with enum type', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_barcode.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(commands: [
  ZplBarcode(x: 20, y: 60, data: '12345', type: ZplBarcodeType.code128, height: 80),
]);
''');
      expect(zpl, contains('12345'));
      expect(zpl, contains('^FO20,60'));
    });
  });

  group('ZplNodeParser - ZplSeparator', () {
    test('parses separator with padding', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_separator.dart';
final label = ZplGenerator(commands: [
  ZplSeparator(y: 100, thickness: 2, paddingLeft: 20, paddingRight: 20),
]);
''');
      expect(zpl, contains('^FO20,100'));
    });

    test('parses character separator type', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_separator.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(commands: [
  ZplSeparator(y: 150, type: ZplSeparatorType.character, character: '='),
]);
''');
      expect(zpl, contains('='));
    });
  });

  group('ZplNodeParser - Graphics', () {
    test('parses ZplGraphicCircle', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_graphic_circle.dart';
final label = ZplGenerator(commands: [
  ZplGraphicCircle(x: 20, y: 30, diameter: 100, borderThickness: 5),
]);
''');
      expect(zpl, contains('^GC100,5'));
    });

    test('parses ZplGraphicEllipse', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_graphic_ellipse.dart';
final label = ZplGenerator(commands: [
  ZplGraphicEllipse(x: 10, y: 20, width: 200, height: 80, borderThickness: 3),
]);
''');
      expect(zpl, contains('^GE200,80,3'));
    });

    test('parses ZplGraphicDiagonalLine with orientation string', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_graphic_diagonal_line.dart';
final label = ZplGenerator(commands: [
  ZplGraphicDiagonalLine(x: 20, y: 665, width: 150, height: 120, borderThickness: 3, orientation: 'L'),
]);
''');
      expect(zpl, contains('^GD150,120,3,B,L'));
    });
  });

  group('ZplNodeParser - ZplRaw', () {
    test('passes raw ZPL through', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_raw.dart';
final label = ZplGenerator(commands: [
  ZplRaw(command: '^FO20,880^A0N,24,20^FDRaw line^FS'),
]);
''');
      expect(zpl, contains('^FO20,880^A0N,24,20^FDRaw line^FS'));
    });
  });

  group('ZplNodeParser - Layout containers', () {
    test('parses ZplColumn with children', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/zpl_column.dart';
final label = ZplGenerator(commands: [
  ZplColumn(x: 20, y: 50, spacing: 10, children: [
    ZplText(text: 'Line A', fontHeight: 20, fontWidth: 16),
    ZplText(text: 'Line B', fontHeight: 20, fontWidth: 16),
  ]),
]);
''');
      expect(zpl, contains('Line A'));
      expect(zpl, contains('Line B'));
    });

    test('parses ZplGridRow with ZplGridCol children', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/zpl_grid_row.dart';
import 'package:flutter_zpl_generator/src/zpl_grid_col.dart';
final label = ZplGenerator(commands: [
  ZplGridRow(y: 100, children: [
    ZplGridCol(width: 6, child: ZplText(text: 'Left')),
    ZplGridCol(width: 6, child: ZplText(text: 'Right')),
  ]),
]);
''');
      expect(zpl, contains('Left'));
      expect(zpl, contains('Right'));
    });
  });

  group('ZplNodeParser - Configuration', () {
    test('parses custom configuration', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_configuration.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
import 'package:flutter_zpl_generator/src/enums.dart';
final label = ZplGenerator(
  config: ZplConfiguration(printWidth: 812, labelLength: 600, printDensity: ZplPrintDensity.d8),
  commands: [ZplText(text: 'Config test')],
);
''');
      expect(zpl, contains('^PW812'));
      expect(zpl, contains('^LL600'));
    });

    test('uses default configuration when omitted', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'Default')]);
''');
      expect(zpl, contains('^XA'));
      expect(zpl, contains('^XZ'));
    });
  });

  group('ZplNodeParser - ZPL envelope', () {
    test('wraps output with ^XA and ^XZ', () {
      final zpl = _generateZpl('''
import 'package:flutter_zpl_generator/src/zpl_generator.dart';
import 'package:flutter_zpl_generator/src/zpl_text.dart';
final label = ZplGenerator(commands: [ZplText(text: 'Envelope')]);
''');
      expect(zpl, startsWith('^XA'));
      expect(zpl.trimRight(), endsWith('^XZ'));
    });
  });
}
