import 'package:material_ui/material_ui.dart';

/// Cria o ViewModel uma única vez para a tela e descarta quando ela sai da árvore.
class ComViewModel<T extends ChangeNotifier> extends StatefulWidget {
  const ComViewModel({super.key, required this.criar, required this.builder});

  final T Function(BuildContext context) criar;
  final Widget Function(BuildContext context, T viewModel) builder;

  @override
  State<ComViewModel<T>> createState() => _ComViewModelState<T>();
}

class _ComViewModelState<T extends ChangeNotifier>
    extends State<ComViewModel<T>> {
  late final T _vm = widget.criar(context);

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _vm);
}
