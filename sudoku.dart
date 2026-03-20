import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(const SudokuApp());

class SudokuEredmeny {
  final String ido;
  final DateTime datum;
  SudokuEredmeny(this.ido, this.datum);
}

// A történetet kivittem globálisba, így nem vész el a játékok között
List<SudokuEredmeny> globalTortenet = [];

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        home: const SudokuJatek(),
      );
}

class SudokuJatek extends StatefulWidget {
  const SudokuJatek({super.key});
  @override
  State<SudokuJatek> createState() => _SudokuJatekState();
}

class _SudokuJatekState extends State<SudokuJatek> {
  List<List<int>> _tabla = List.generate(9, (_) => List.filled(9, 0));
  List<List<bool>> _fixSzamok = List.generate(9, (_) => List.filled(9, false));
  
  int _vSor = -1, _vOszlop = -1;
  Stopwatch _stopper = Stopwatch();
  Timer? _timer;
  String _elteltIdo = "00:00";

  @override
  void initState() { super.initState(); _ujJatek(); }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  void _ujJatek() {
    setState(() {
      var kezdoracs = [
        [5, 3, 0, 0, 7, 0, 0, 0, 0], [6, 0, 0, 1, 9, 5, 0, 0, 0], [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3], [4, 0, 0, 8, 0, 3, 0, 0, 1], [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0], [0, 0, 0, 4, 1, 9, 0, 0, 5], [0, 0, 0, 0, 8, 0, 0, 7, 9],
      ];
      for (int i = 0; i < 9; i++) {
        _tabla[i] = List.from(kezdoracs[i]);
        _fixSzamok[i] = List.generate(9, (j) => kezdoracs[i][j] != 0);
      }
      _vSor = -1; _vOszlop = -1;
      _stopper..reset()..start();
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) => setState(() {
        _elteltIdo = "${_stopper.elapsed.inMinutes.toString().padLeft(2, '0')}:${(_stopper.elapsed.inSeconds % 60).toString().padLeft(2, '0')}";
      }));
    });
  }

  void _szamBeir(int s) {
    if (_vSor == -1 || _fixSzamok[_vSor][_vOszlop]) return;
    setState(() {
      _tabla[_vSor][_vOszlop] = s;
      if (_tabla.every((sor) => sor.every((c) => c != 0))) _vege();
    });
  }

  void _vege() {
    _stopper.stop(); _timer?.cancel();
    globalTortenet.add(SudokuEredmeny(_elteltIdo, DateTime.now()));
    Navigator.push(context, MaterialPageRoute(builder: (c) => EredmenyPage(ido: _elteltIdo, r: _ujJatek)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sudoku", style: TextStyle(fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => TortenetPage(t: globalTortenet)))),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _ujJatek),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Text("Idő: $_elteltIdo", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9),
                      itemCount: 81,
                      itemBuilder: (c, i) => _buildCella(i ~/ 9, i % 9),
                    ),
                  ),
                ),
              ),
            ),
            _buildGombsor(),
          ],
        ),
      ),
    );
  }

  Widget _buildCella(int r, int c) {
    bool k = _vSor == r && _vOszlop == c;
    return GestureDetector(
      onTap: () => setState(() { _vSor = r; _vOszlop = c; }),
      child: Container(
        decoration: BoxDecoration(
          color: k ? Colors.blue.shade200 : (_fixSzamok[r][c] ? Colors.grey.shade200 : Colors.white),
          border: Border(
            bottom: BorderSide(width: (r == 2 || r == 5) ? 2 : 0.5),
            right: BorderSide(width: (c == 2 || c == 5) ? 2 : 0.5),
            top: const BorderSide(width: 0.5),
            left: const BorderSide(width: 0.5),
          ),
        ),
        child: Center(
          child: Text(_tabla[r][c] == 0 ? "" : "${_tabla[r][c]}",
              style: TextStyle(fontSize: 16, fontWeight: _fixSzamok[r][c] ? FontWeight.bold : FontWeight.normal)),
        ),
      ),
    );
  }

  Widget _buildGombsor() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        spacing: 4,
        children: List.generate(9, (i) => SizedBox(
          width: 38, // Fix kis szélesség
          child: ElevatedButton(
            onPressed: () => _szamBeir(i + 1),
            child: Text("${i + 1}"),
          ),
        )),
      ),
    );
  }
}

// --- EREDMÉNYEK ÉS GRATULÁCIÓ (VÁLTOZATLAN LOGIKA) ---
class TortenetPage extends StatelessWidget {
  final List<SudokuEredmeny> t;
  const TortenetPage({super.key, required this.t});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Eredmények")),
    body: t.isEmpty ? const Center(child: Text("Nincs adat.")) : ListView(children: t.map((e) => ListTile(title: Text("Idő: ${e.ido}"), subtitle: Text("${e.datum}"))).toList()),
  );
}

class EredmenyPage extends StatelessWidget {
  final String ido; final VoidCallback r;
  const EredmenyPage({super.key, required this.ido, required this.r});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
      Text("KÉSZ! Időd: $ido", style: const TextStyle(fontSize: 22)),
      ElevatedButton(onPressed: () { r(); Navigator.pop(context); }, child: const Text("ÚJ JÁTÉK"))
    ])),
  );
}