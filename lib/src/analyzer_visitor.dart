import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class ZplGeneratorVisitor extends RecursiveAstVisitor<void> {
  // Nodes can be MethodInvocation or InstanceCreationExpression 
  // depending on whether 'const' or 'new' was used in the Dart code.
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
