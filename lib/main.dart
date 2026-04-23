import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const PixApp());
}

class PixApp extends StatelessWidget {
  const PixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: PixPage());
  }
}

class PixPage extends StatefulWidget {
  const PixPage({super.key});

  @override
  State<PixPage> createState() => _PixPageState();
}

class MoedaInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) digits = '0';

    double value = double.parse(digits) / 100;

    String formatted = value.toStringAsFixed(2).replaceAll('.', ',');

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String calcularCRC16(String payload) {
  int polinomio = 0x1021;
  int resultado = 0xFFFF;

  for (int i = 0; i < payload.length; i++) {
    resultado ^= (payload.codeUnitAt(i) << 8);

    for (int j = 0; j < 8; j++) {
      if ((resultado & 0x8000) != 0) {
        resultado = (resultado << 1) ^ polinomio;
      } else {
        resultado <<= 1;
      }
      resultado &= 0xFFFF;
    }
  }

  return resultado.toRadixString(16).toUpperCase().padLeft(4, '0');
}

class _PixPageState extends State<PixPage> {
  final TextEditingController valorController = TextEditingController();
  double alturaInput = 60;
  double tamanhoFonte = 24;

  String chavePixSelecionada = "99999999999";

  bool chave1 = true;
  bool chave2 = false;
  bool chave3 = false;
  bool chave4 = false;

  String qrData = "";

  String gerarPayloadPix(String chave, String valor) {
    String gui = "BR.GOV.BCB.PIX";

    String chavePix =
        "0014$gui"
        "01${chave.length.toString().padLeft(2, '0')}$chave";

    String merchantAccount =
        "26${chavePix.length.toString().padLeft(2, '0')}$chavePix";

    String payload =
        "000201"
        "$merchantAccount"
        "52040000"
        "5303986"
        "54${valor.length.toString().padLeft(2, '0')}$valor"
        "5802BR"
        "5904JOSE"
        "6007ARARUNA"
        "62070503***"
        "6304";

    String crc = calcularCRC16(payload);

    return payload + crc;
  }

  void gerarQr() {

    String valor = valorController.text.replaceAll(',', '.');

    String payload = gerarPayloadPix(chavePixSelecionada, valor);

    setState(() {
      qrData = payload;
      alturaInput = 45;
      tamanhoFonte = 16;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gerador PIX Bom Preço")),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 2, 2, 117),
              ),
              child: Text(
                "Menu",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),

            SwitchListTile(
              title: Text("Zé"),
              value: chave1,
              onChanged: (value) {
                setState(() {
                  chave1 = true;
                  chave2 = false;
                  chave3 = false;
                  chave4 = false;

                  chavePixSelecionada = "99999999999"; //altere CPF/CNPJ, numero de telefone (+5544999999999) ou email
                });
              },
            ),

            SwitchListTile(
              title: Text("Roberto"),
              value: chave2,
              onChanged: (value) {
                setState(() {
                  chave1 = false;
                  chave2 = true;
                  chave3 = false;
                  chave4 = false;

                  chavePixSelecionada = "+5544999999999"; //altere CPF/CNPJ, numero de telefone (+5544999999999) ou email
                });
              },
            ),

            SwitchListTile(
              title: Text("Paulo"),
              value: chave3,
              onChanged: (value) {
                setState(() {
                  chave1 = false;
                  chave2 = false;
                  chave3 = true;
                  chave4 = false;

                  chavePixSelecionada = "emailexemplo@gmail.com"; //altere CPF/CNPJ, numero de telefone (+5544999999999) ou email
                });
              },
            ),

            SwitchListTile(
              title: Text("Mini Preço"),
              value: chave4,
              onChanged: (value) {
                setState(() {
                  chave1 = false;
                  chave2 = false;
                  chave3 = false;
                  chave4 = true;

                  chavePixSelecionada = "99999999999999"; //altere CPF/CNPJ, numero de telefone (+5544999999999) ou email
                });
              },
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: alturaInput,
              child: TextField(
                controller: valorController,
                keyboardType: TextInputType.number,
                inputFormatters: [MoedaInputFormatter()],
                style: TextStyle(fontSize: tamanhoFonte),
                decoration: const InputDecoration(
                  labelText: "Valor",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: gerarQr,
              child: const Text("Gerar QR PIX"),
            ),

            const SizedBox(height: 30),

            if (qrData.isNotEmpty)
              Column(
                children: [
                  QrImageView(data: qrData, size: 250),

                  const SizedBox(height: 20),

                  SelectableText(qrData, textAlign: TextAlign.center),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
