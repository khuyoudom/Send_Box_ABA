import 'package:ex_store/common/widgets/shapes/curved_edges.dart';
import 'package:flutter/cupertino.dart';

class ExCurvedEdgeWidget extends StatelessWidget {
  ExCurvedEdgeWidget({super.key, this.child});

  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return ClipPath(clipper: ExCustomCurvedEdges(), child: child);
  }
}
