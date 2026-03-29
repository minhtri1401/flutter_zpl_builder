import 'dart:io';
import 'package:args/args.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:flutter_zpl_builder/src/analyzer_visitor.dart';

import 'package:flutter_zpl_builder/src/zpl_node_parser.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption('input', abbr: 'i', help: 'Path to the Dart file containing ZplGenerator')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help message');

  try {
    final argResults = parser.parse(arguments);

    if (argResults['help'] as bool) {
      print('ZPL Builder CLI');
      print('Usage: zpl_builder --input <path/to/file.dart>');
      print(parser.usage);
      exit(0);
    }

    final inputPath = argResults['input'] as String?;
    if (inputPath == null) {
      print('Error: Input path is required. Use --input <path>');
      exit(1);
    }

    final file = File(inputPath);
    if (!file.existsSync()) {
      print('Error: The file at "$inputPath" does not exist.');
      exit(1);
    }

    print('Starting ZPL static analysis on: ${file.path}\n');
    
    // 1. Read file as string
    final content = file.readAsStringSync();
    
    // 2. Parse string into AST graph natively without building whole analyzer context
    final result = parseString(
      content: content,
      featureSet: FeatureSet.latestLanguageVersion(),
      throwIfDiagnostics: false, // We only care about layout structure, not if it compiles perfectly locally
    );

    // 3. Initiate our Crawler 
    final visitor = ZplGeneratorVisitor();
    result.unit.visitChildren(visitor);

    if (visitor.generatorNodes.isEmpty) {
      print('\nCould not find any ZplGenerator declarations in the file.');
      exit(0);
    }
    
    print('\nAnalysis complete. Found ${visitor.generatorNodes.length} ZplGenerator instance(s).');
    
    final parserEngine = ZplNodeParser();
    final firstGeneratorNode = visitor.generatorNodes.first;
    
    try {
      print('Mapping AST literal values to Dart memory constructs...');
      final zplOutput = parserEngine.parseGenerator(firstGeneratorNode);
      
      print('\n================ ZPL OUTPUT ================');
      print(zplOutput);
      print('============================================\n');
      
    } catch(e, st) {
      print('Failed to parse the AST node into memory: \n$e\n$st');
      exit(1);
    }
  } on ArgParserException catch (e) {
    print('Error: ${e.message}');
    print(parser.usage);
    exit(1);
  } catch (e, st) {
    print('An unexpected error occurred: $e');
    print(st);
    exit(1);
  }
}
