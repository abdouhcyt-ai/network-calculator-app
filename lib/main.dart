import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const NetworkCalculatorApp());
}

/// حاسبة الشبكة: أدخل عنوان IP و CIDR
/// (مثال: 192.168.1.0/24) فيعرض عنوان الشبكة، والبث،
/// وعدد الأجهزة، وأول وآخر عنوان صالح للاستعمال.
class NetworkCalculatorApp extends StatelessWidget {
  const NetworkCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حاسبة الشبكة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NetworkCalculatorPage(),
    );
  }
}

class NetworkCalculatorPage extends StatefulWidget {
  const NetworkCalculatorPage({super.key});

  @override
  State<NetworkCalculatorPage> createState() => _NetworkCalculatorPageState();
}

class _NetworkCalculatorPageState extends State<NetworkCalculatorPage> {
  final _ipController = TextEditingController(text: '192.168.1.0');
  final _cidrController = TextEditingController(text: '24');

  Map<String, String>? _result;
  String? _error;

  @override
  void dispose() {
    _ipController.dispose();
    _cidrController.dispose();
    super.dispose();
  }

  void _calculate() {
    final ipText = _ipController.text.trim();
    final cidrText = _cidrController.text.trim();

    final octets = ipText.split('.');
    if (octets.length != 4) {
      setState(() {
        _error = 'أدخل عنوان IP صحيحاً: 4 أرقام مفصولة بنقاط.';
        _result = null;
      });
      return;
    }

    final parts = <int>[];
    for (final o in octets) {
      final n = int.tryParse(o);
      if (n == null || n < 0 || n > 255) {
        setState(() {
          _error = 'كل رقم في عنوان IP يجب أن يكون بين 0 و 255.';
          _result = null;
        });
        return;
      }
      parts.add(n);
    }

    final cidr = int.tryParse(cidrText);
    if (cidr == null || cidr < 0 || cidr > 32) {
      setState(() {
        _error = 'CIDR يجب أن يكون رقماً بين 0 و 32.';
        _result = null;
      });
      return;
    }

    final ip = (parts[0] << 24) | (parts[1] << 16) | (parts[2] << 8) | parts[3];
    final mask = cidr == 0 ? 0 : (0xFFFFFFFF << (32 - cidr)) & 0xFFFFFFFF;
    final network = ip & mask;
    final broadcast = network | (~mask & 0xFFFFFFFF);
    final hostBits = 32 - cidr;

    final int totalAddresses = 1 << hostBits;
    final int usableHosts;
    final String firstUsable;
    final String lastUsable;
    if (cidr >= 31) {
      // /31: عنوانان صالحان، /32: عنوان واحد (الجهاز نفسه).
      usableHosts = totalAddresses;
      firstUsable = _ipString(network);
      lastUsable = _ipString(broadcast);
    } else {
      usableHosts = totalAddresses - 2;
      firstUsable = _ipString(network + 1);
      lastUsable = _ipString(broadcast - 1);
    }

    setState(() {
      _error = null;
      _result = {
        'عنوان الشبكة': _ipString(network),
        'قناع الشبكة': _ipString(mask),
        'عنوان البث (Broadcast)': _ipString(broadcast),
        'عدد العناوين الكلي': '$totalAddresses',
        'عدد الأجهزة الصالحة': '$usableHosts',
        'أول عنوان صالح': firstUsable,
        'آخر عنوان صالح': lastUsable,
      };
    });
  }

  String _ipString(int value) {
    return '${(value >> 24) & 0xFF}.${(value >> 16) & 0xFF}.'
        '${(value >> 8) & 0xFF}.${value & 0xFF}';
  }

  void _useExample(String ip, String cidr) {
    setState(() {
      _ipController.text = ip;
      _cidrController.text = cidr;
    });
    _calculate();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حاسبة الشبكة'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'أدخل عنوان IP و CIDR لتعرف حدود الشبكة.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _ipController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'عنوان IP',
                  hintText: '192.168.1.0',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cidrController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'CIDR',
                  hintText: '24',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _calculate,
                child: const Text('احسب', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('192.168.1.0/24'),
                    onPressed: () => _useExample('192.168.1.0', '24'),
                  ),
                  ActionChip(
                    label: const Text('10.0.0.0/8'),
                    onPressed: () => _useExample('10.0.0.0', '8'),
                  ),
                  ActionChip(
                    label: const Text('192.168.1.34/24'),
                    onPressed: () => _useExample('192.168.1.34', '24'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                  ),
                ),
              if (_result != null)
                ..._result!.entries.map(
                  (e) => Card(
                    child: ListTile(
                      title: Text(e.key),
                      trailing: Text(
                        e.value,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
