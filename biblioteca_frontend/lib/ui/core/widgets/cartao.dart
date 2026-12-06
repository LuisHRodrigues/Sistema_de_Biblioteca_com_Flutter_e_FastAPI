import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';

/// Card branco com borda. Clicável se tiver [onTap].
class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final conteudo = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: child,
    );
    if (onTap == null) return conteudo;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: conteudo,
    );
  }
}
