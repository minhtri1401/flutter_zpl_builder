/// A CLI tool to statically extract ZPL strings from Dart source files
/// using the Dart `analyzer` package.
///
/// This library provides the core components for static analysis of
/// `ZplGenerator` declarations:
///
/// - [ZplGeneratorVisitor] crawls the AST to locate `ZplGenerator` nodes.
/// - [ZplNodeParser] maps AST literal values into pure-Dart ZPL command models.
/// - The ZPL string builder classes ([ZplConfig], [ZplCmd], etc.) produce
///   the final ZPL output without any Flutter dependency.
library;

export 'src/analyzer_visitor.dart';
export 'src/zpl_node_parser.dart';
export 'src/zpl_string_builder.dart';
