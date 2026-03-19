import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(const MahjongApp());

// --- ADATMODELL AZ EREDMÉNYEKHEZ ---
class JatekEredmeny {
  final int probak;
  final DateTime datum;
  JatekEredmeny(this.probak, this.datum);
}

class MahjongApp extends StatelessWidget {
  const MahjongApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
    home: const MahjongJatek(),
  );
}

class MahjongJatek extends StatefulWidget {
  const MahjongJatek({super.key});
  @override
  State<MahjongJatek> createState() => _MahjongJatekState();
}

class _MahjongJatekState extends State<MahjongJatek> {
  final List<IconData> _ik = [
    Icons.star, Icons.star, Icons.favorite, Icons.favorite,
    Icons.home, Icons.home, Icons.face, Icons.face,
    Icons.anchor, Icons.anchor, Icons.cloud, Icons.cloud,
    Icons.bolt, Icons.bolt, Icons.sunny, Icons.sunny,
  ];
  
  List<JatekEredmeny> _tortenet = []; // Ez a "Menü" alapja
  List<IconData> _paly = [];
  List<bool> _fent = [];
  List<bool> _kesz = [];
  int? _elso;
  int _prob = 0;
  bool _lock = false;

  @override
  void initState() { super.initState(); _reset(); }

  void _reset() {
    setState(() {
      _paly = List.from(_ik)..shuffle();
      _fent = List.generate(16, (i) => false);
      _kesz = List.generate(16, (i) => false);
      _prob = 0; _elso = null; _lock = false;
    });
  }

  void _click(int i) {
    if (_lock || _fent[i] || _kesz[i] || _elso == i) return;
    setState(() {
      _fent[i] = true;
      if (_elso == null) { _elso = i; } 
      else {
        _prob++;
        if (_paly[_elso!] == _paly[i]) {
          _kesz[_elso!] = _kesz[i] = true; _elso = null;
          if (_kesz.every((e) => e)) _vege();
        } else {
          _lock = true;
          Timer(const Duration(milliseconds: 500), () {
            setState(() { _fent[_elso!] = _fent[i] = _lock = false; _elso = null; });
          });
        }
      }
    });
  }

  void _vege() {
    // Mentés a történetbe
    _tortenet.add(JatekEredmeny(_prob, DateTime.now()));
    // Átlépés a gratulációhoz
    Navigator.push(context, MaterialPageRoute(builder: (c) => EredmenyPage(p: _prob, r: _reset)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mahjong"), 
        actions: [
          // EZ AZ EREDMÉNYEK MENÜ GOMBJA!
          IconButton(
            icon: const Icon(Icons.leaderboard), 
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => TortenetPage(t: _tortenet)))
          ),
          IconButton(onPressed: _reset, icon: const Icon(Icons.refresh))
        ]
      ),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.all(10), child: Text("Tippek: $_prob", style: const TextStyle(fontSize: 18))),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8),
                itemCount: 16,
                itemBuilder: (c, i) => GestureDetector(
                  onTap: () => _click(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _kesz[i] ? Colors.grey.shade200 : (_fent[i] ? Colors.white : Colors.red),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade900),
                    ),
                    child: _fent[i] && !_kesz[i] ? Icon(_paly[i], color: Colors.red) : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- MENÜ OLDAL: AZ ÖSSZES EREDMÉNY ---
class TortenetPage extends StatelessWidget {
  final List<JatekEredmeny> t;
  const TortenetPage({super.key, required this.t});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Eredmények menü")),
      body: t.isEmpty 
        ? const Center(child: Text("Még nincs mentett eredmény."))
        : ListView.builder(
            itemCount: t.length,
            itemBuilder: (c, i) {
              final e = t.reversed.toList()[i];
              return ListTile(
                leading: const Icon(Icons.emoji_events, color: Colors.amber),
                title: Text("${e.probak} próbálkozás"),
                subtitle: Text("${e.datum.hour}:${e.datum.minute} - ${e.datum.year}.${e.datum.month}.${e.datum.day}"),
              );
            },
          ),
    );
  }
}

// --- GRATULÁCIÓ OLDAL (JÁTÉK VÉGÉN) ---
class EredmenyPage extends StatelessWidget {
  final int p;
  final VoidCallback r;
  const EredmenyPage({super.key, required this.p, required this.r});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const Text("ÜGYES VAGY!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text("$p tippből sikerült!", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: () { r(); Navigator.pop(context); }, child: const Text("VISSZA A JÁTÉKHOZ")),
          ],
        ),
      ),
    );
  }
}