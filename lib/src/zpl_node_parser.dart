import 'package:analyzer/dart/ast/ast.dart';
import 'zpl_string_builder.dart';

/// Parses `ZplGenerator` AST nodes into pure-Dart ZPL command models
/// and produces the final ZPL output string.
///
/// Works by recursively extracting named arguments from [InstanceCreationExpression]
/// and [MethodInvocation] nodes, mapping them to [ZplCmd] subclasses.
class ZplNodeParser {
  /// Parses a top-level `ZplGenerator` [node] into a complete ZPL string.
  ///
  /// Extracts the `config` and `commands` named arguments, then delegates
  /// to [buildZpl] for final assembly.
  String parseGenerator(Expression node) {
    final argList = _getArgumentList(node);

    final configArgs = _getNamedArgument(argList, 'config');
    final config = configArgs != null
        ? _parseConfiguration(configArgs)
        : const ZplConfig();

    final commandsArg = _getNamedArgument(argList, 'commands');
    final commands = commandsArg != null
        ? _parseCommandList(commandsArg)
        : <ZplCmd>[];

    return buildZpl(config, commands);
  }

  // ---------------------------------------------------------------------------
  // AST argument helpers
  // ---------------------------------------------------------------------------

  ArgumentList _getArgumentList(Expression node) {
    if (node is MethodInvocation) return node.argumentList;
    if (node is InstanceCreationExpression) return node.argumentList;
    throw Exception('Node does not have an argument list: ${node.runtimeType}');
  }

  Expression? _getNamedArgument(ArgumentList args, String name) {
    for (final arg in args.arguments) {
      if (arg is NamedExpression && arg.name.label.name == name) {
        return arg.expression;
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Literal parsers
  // ---------------------------------------------------------------------------

  String? _parseStringLiteral(Expression? expr) {
    if (expr is StringLiteral) return expr.stringValue;
    return null;
  }

  int? _parseIntLiteral(Expression? expr) {
    if (expr is IntegerLiteral) return expr.value;
    return null;
  }

  bool _parseBoolLiteral(Expression? expr, {bool defaultValue = false}) {
    if (expr is BooleanLiteral) return expr.value;
    return defaultValue;
  }

  String? _parseEnumLiteral(Expression? expr) {
    if (expr is PrefixedIdentifier) return expr.identifier.name;
    if (expr is PropertyAccess) return expr.propertyName.name;
    return null;
  }

  // ---------------------------------------------------------------------------
  // Configuration parser
  // ---------------------------------------------------------------------------

  ZplConfig _parseConfiguration(Expression expr) {
    ArgumentList argList;
    if (expr is MethodInvocation) {
      argList = expr.argumentList;
    } else if (expr is InstanceCreationExpression) {
      argList = expr.argumentList;
    } else {
      return const ZplConfig();
    }

    final printWidth = _parseIntLiteral(_getNamedArgument(argList, 'printWidth'));
    final labelLength = _parseIntLiteral(_getNamedArgument(argList, 'labelLength'));
    final darkness = _parseIntLiteral(_getNamedArgument(argList, 'darkness'));
    final printSpeed = _parseIntLiteral(_getNamedArgument(argList, 'printSpeed'));

    final densityArg = _getNamedArgument(argList, 'printDensity');
    String? densityVal;
    if (densityArg != null) {
      final enumName = _parseEnumLiteral(densityArg);
      if (enumName != null) {
        densityVal = printDensityValue(enumName);
      }
    }

    return ZplConfig(
      printWidth: printWidth,
      labelLength: labelLength,
      darkness: darkness,
      printSpeed: printSpeed,
      printDensityValue: densityVal,
    );
  }

  // ---------------------------------------------------------------------------
  // Command parsers
  // ---------------------------------------------------------------------------

  ZplTextCmd _parseZplText(ArgumentList args) {
    return ZplTextCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      text: _parseStringLiteral(_getNamedArgument(args, 'text')) ?? '',
      fontHeight: _parseIntLiteral(_getNamedArgument(args, 'fontHeight')),
      fontWidth: _parseIntLiteral(_getNamedArgument(args, 'fontWidth')),
      alignment: _parseEnumLiteral(_getNamedArgument(args, 'alignment')),
      orientation: _parseEnumLiteral(_getNamedArgument(args, 'orientation')) ?? 'normal',
      reversePrint: _parseBoolLiteral(_getNamedArgument(args, 'reversePrint')),
      maxLines: _parseIntLiteral(_getNamedArgument(args, 'maxLines')) ?? 1,
      lineSpacing: _parseIntLiteral(_getNamedArgument(args, 'lineSpacing')) ?? 0,
      paddingLeft: _parseIntLiteral(_getNamedArgument(args, 'paddingLeft')) ?? 0,
      paddingRight: _parseIntLiteral(_getNamedArgument(args, 'paddingRight')) ?? 0,
    );
  }

  ZplBarcodeCmd _parseZplBarcode(ArgumentList args) {
    return ZplBarcodeCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      data: _parseStringLiteral(_getNamedArgument(args, 'data')) ?? '',
      type: _parseEnumLiteral(_getNamedArgument(args, 'type')) ?? 'code128',
      height: _parseIntLiteral(_getNamedArgument(args, 'height')) ?? 50,
      orientation: _parseEnumLiteral(_getNamedArgument(args, 'orientation')) ?? 'normal',
    );
  }

  ZplSeparatorCmd _parseZplSeparator(ArgumentList args) {
    return ZplSeparatorCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      thickness: _parseIntLiteral(_getNamedArgument(args, 'thickness')) ?? 1,
      type: _parseEnumLiteral(_getNamedArgument(args, 'type')) ?? 'box',
      character: _parseStringLiteral(_getNamedArgument(args, 'character')) ?? '-',
      paddingLeft: _parseIntLiteral(_getNamedArgument(args, 'paddingLeft')) ?? 0,
      paddingRight: _parseIntLiteral(_getNamedArgument(args, 'paddingRight')) ?? 0,
    );
  }

  ZplBoxCmd _parseZplBox(ArgumentList args) {
    return ZplBoxCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      width: _parseIntLiteral(_getNamedArgument(args, 'width')) ?? 0,
      height: _parseIntLiteral(_getNamedArgument(args, 'height')) ?? 0,
      borderThickness: _parseIntLiteral(_getNamedArgument(args, 'borderThickness')) ?? 1,
      cornerRounding: _parseIntLiteral(_getNamedArgument(args, 'cornerRounding')) ?? 0,
      reversePrint: _parseBoolLiteral(_getNamedArgument(args, 'reversePrint')),
    );
  }

  ZplGraphicCircleCmd _parseZplGraphicCircle(ArgumentList args) {
    return ZplGraphicCircleCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      diameter: _parseIntLiteral(_getNamedArgument(args, 'diameter')) ?? 0,
      borderThickness: _parseIntLiteral(_getNamedArgument(args, 'borderThickness')) ?? 1,
    );
  }

  ZplGraphicEllipseCmd _parseZplGraphicEllipse(ArgumentList args) {
    return ZplGraphicEllipseCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      width: _parseIntLiteral(_getNamedArgument(args, 'width')) ?? 0,
      height: _parseIntLiteral(_getNamedArgument(args, 'height')) ?? 0,
      borderThickness: _parseIntLiteral(_getNamedArgument(args, 'borderThickness')) ?? 1,
    );
  }

  ZplGraphicDiagonalLineCmd _parseZplGraphicDiagonalLine(ArgumentList args) {
    return ZplGraphicDiagonalLineCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      width: _parseIntLiteral(_getNamedArgument(args, 'width')) ?? 0,
      height: _parseIntLiteral(_getNamedArgument(args, 'height')) ?? 0,
      borderThickness: _parseIntLiteral(_getNamedArgument(args, 'borderThickness')) ?? 1,
      orientation: _parseStringLiteral(_getNamedArgument(args, 'orientation')) ?? 'R',
    );
  }

  ZplRawCmd _parseZplRaw(ArgumentList args) {
    return ZplRawCmd(
      command: _parseStringLiteral(_getNamedArgument(args, 'command')) ?? '',
    );
  }

  ZplColumnCmd _parseZplColumn(ArgumentList args) {
    return ZplColumnCmd(
      x: _parseIntLiteral(_getNamedArgument(args, 'x')) ?? 0,
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      spacing: _parseIntLiteral(_getNamedArgument(args, 'spacing')) ?? 0,
      children: _parseCommandList(_getNamedArgument(args, 'children')),
    );
  }

  ZplGridRowCmd _parseZplGridRow(ArgumentList args) {
    final childrenParsed = _parseGridColList(_getNamedArgument(args, 'children'));
    return ZplGridRowCmd(
      y: _parseIntLiteral(_getNamedArgument(args, 'y')) ?? 0,
      children: childrenParsed,
    );
  }

  ZplGridColData _parseZplGridCol(ArgumentList args) {
    ZplCmd? childCmd;
    final childArg = _getNamedArgument(args, 'child');
    if (childArg != null) {
      childCmd = _parseSingleCommand(childArg);
    }

    return ZplGridColData(
      width: _parseIntLiteral(_getNamedArgument(args, 'width')) ?? 12,
      offset: _parseIntLiteral(_getNamedArgument(args, 'offset')) ?? 0,
      child: childCmd ?? ZplTextCmd(text: ''),
    );
  }

  // ---------------------------------------------------------------------------
  // Command dispatcher
  // ---------------------------------------------------------------------------

  ZplCmd? _parseSingleCommand(Expression element) {
    if (element is MethodInvocation || element is InstanceCreationExpression) {
      final className = element is MethodInvocation
          ? element.methodName.name
          : (element as InstanceCreationExpression).constructorName.type.name.lexeme;
      final args = _getArgumentList(element);

      switch (className) {
        case 'ZplText': return _parseZplText(args);
        case 'ZplBarcode': return _parseZplBarcode(args);
        case 'ZplBox': return _parseZplBox(args);
        case 'ZplSeparator': return _parseZplSeparator(args);
        case 'ZplGraphicCircle': return _parseZplGraphicCircle(args);
        case 'ZplGraphicEllipse': return _parseZplGraphicEllipse(args);
        case 'ZplGraphicDiagonalLine': return _parseZplGraphicDiagonalLine(args);
        case 'ZplRaw': return _parseZplRaw(args);
        case 'ZplColumn': return _parseZplColumn(args);
        case 'ZplGridRow': return _parseZplGridRow(args);
      }
    }
    return null;
  }

  List<ZplCmd> _parseCommandList(Expression? expr) {
    if (expr is ListLiteral) {
      final results = <ZplCmd>[];
      for (final element in expr.elements) {
        if (element is Expression) {
          final parsed = _parseSingleCommand(element);
          if (parsed != null) results.add(parsed);
        }
      }
      return results;
    }
    return [];
  }

  List<ZplGridColData> _parseGridColList(Expression? expr) {
    if (expr is ListLiteral) {
      final results = <ZplGridColData>[];
      for (final element in expr.elements) {
        if (element is InstanceCreationExpression) {
          final className = element.constructorName.type.name.lexeme;
          if (className == 'ZplGridCol') {
            results.add(_parseZplGridCol(element.argumentList));
          }
        } else if (element is MethodInvocation) {
          final className = element.methodName.name;
          if (className == 'ZplGridCol') {
            results.add(_parseZplGridCol(element.argumentList));
          }
        }
      }
      return results;
    }
    return [];
  }
}
