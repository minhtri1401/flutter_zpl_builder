import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// An AST visitor that crawls a parsed Dart file to find all
/// `ZplGenerator` constructor or factory invocations.
///
/// After visiting, the [generatorNodes] list contains each matched
/// expression node, which can be passed to [ZplNodeParser] for
/// ZPL generation.
class ZplGeneratorVisitor extends RecursiveAstVisitor<void> {
  /// The collected `ZplGenerator` AST nodes found during traversal.
  ///
  /// Each entry is either a [MethodInvocation] or an
  /// [InstanceCreationExpression], depending on how the constructor
  /// was invoked in the source.
  final List<Expression> generatorNodes = [];

  void _checkAndAdd(String typeName, Expression node) {
    if (typeName == 'ZplGenerator') {
      generatorNodes.add(node);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _checkAndAdd(node.methodName.name, node);
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _checkAndAdd(node.constructorName.type.toSource(), node);
    super.visitInstanceCreationExpression(node);
  }
}
