import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/tipografia.dart';

/// Câmera para ler o código de barras/QR do exemplar. Devolve o texto lido.
class LeitorCodigoScreen extends StatefulWidget {
  const LeitorCodigoScreen({super.key});

  @override
  State<LeitorCodigoScreen> createState() => _LeitorCodigoScreenState();
}

class _LeitorCodigoScreenState extends State<LeitorCodigoScreen> {
  bool _lido = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          'Ler código do exemplar',
          style: Tipo.w(17.25, 600, cor: Colors.white),
        ),
      ),
      body: MobileScanner(
        onDetect: (captura) {
          final valor = captura.barcodes.firstOrNull?.rawValue;
          if (_lido || valor == null) return;
          _lido = true;
          Navigator.of(context).pop(valor);
        },
        errorBuilder: (context, erro) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Não foi possível abrir a câmera. Digite o código na tela anterior.',
              textAlign: TextAlign.center,
              style: Tipo.w(15, 400, cor: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
