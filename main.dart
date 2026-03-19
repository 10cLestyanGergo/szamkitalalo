import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const SzamkitalaloApp());

// --- ADATMODELL ---
class JatekEredmeny {
  final int probalkozasok;
  final int szam;
  final DateTime datum;

  JatekEredmeny(this.probalkozasok, this.szam, this.datum);
}

class SzamkitalaloApp extends StatelessWidget {
  const SzamkitalaloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, 
        colorSchemeSeed: Colors.indigo,
      ),
      home: const JatekOldal(),
    );
  }
}

class JatekOldal extends StatefulWidget {
  const JatekOldal({super.key});

  @override
  State<JatekOldal> createState() => _JatekOldalState();
}

class _JatekOldalState extends State<JatekOldal> {
  final TextEditingController _controller = TextEditingController();
  final List<JatekEredmeny> _tortenet = []; 
  
  late int _titkosSzam;
  int _probalkozasok = 0;
  String _uzenet = "Tippelj 1 és 100 között!";

  @override
  void initState() {
    super.initState();
    _ujJatek();
  }

  void _ujJatek() {
    setState(() {
      _titkosSzam = Random().nextInt(100) + 1;
      _probalkozasok = 0;
      _uzenet = "Új kör indult! Sok sikert!";
      _controller.clear();
    });
  }

  void _ellenorzes() {
    int? tipp = int.tryParse(_controller.text);
    if (tipp == null) return;

    setState(() {
      _probalkozasok++;
      if (tipp < _titkosSzam) {
        _uzenet = "Nagyobb! ⬆️";
      } else if (tipp > _titkosSzam) {
        _uzenet = "Kisebb! ⬇️";
      } else {
        // Eredmény mentése a listába
        _tortenet.add(JatekEredmeny(_probalkozasok, _titkosSzam, DateTime.now()));
        
        // Navigáció az eredményjelzőre
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EredmenyOldal(
              probalkozasok: _probalkozasok,
              titkosSzam: _titkosSzam,
              onRestart: _ujJatek,
            ),
          ),
        );
      }
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Számkitaláló Játék"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Eredmények",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TortenetOldal(tortenet: _tortenet)),
              );
            },
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_uzenet, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Írd ide a tippedet",
                ),
                onSubmitted: (_) => _ellenorzes(),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _ellenorzes, 
                icon: const Icon(Icons.send),
                label: const Text("Tipp beküldése"),
              ),
              const SizedBox(height: 30),
              // Aktuális próbálkozások kijelzése
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text("Jelenlegi próbálkozásaid: $_probalkozasok", 
                  style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- EREDMÉNY OLDAL (Siker esetén) ---
class EredmenyOldal extends StatelessWidget {
  final int probalkozasok;
  final int titkosSzam;
  final VoidCallback onRestart;

  const EredmenyOldal({
    super.key, 
    required this.probalkozasok, 
    required this.titkosSzam, 
    required this.onRestart
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.orange),
            const Text("GRATULÁLOK!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("A szám a(z) $titkosSzam volt."),
            Text("Sikerült kitalálnod $probalkozasok próbálkozásból!", 
                style: const TextStyle(fontSize: 18, color: Colors.indigo)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                onRestart();
                Navigator.pop(context);
              },
              child: const Text("Új játék indítása"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- TÖRTÉNET OLDAL (Lista az összes játékról) ---
class TortenetOldal extends StatelessWidget {
  final List<JatekEredmeny> tortenet;

  const TortenetOldal({super.key, required this.tortenet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Korábbi eredményeid")),
      body: tortenet.isEmpty
          ? const Center(child: Text("Még nem fejeztél be egy játékot sem."))
          : ListView.builder(
              itemCount: tortenet.length,
              itemBuilder: (context, index) {
                final e = tortenet[index];
                // A legfrissebb eredmény legyen felül
                final megjelenitettEredmeny = tortenet.reversed.toList()[index];
                
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      child: Text("${megjelenitettEredmeny.probalkozasok}"),
                    ),
                    title: Text("Kitalált szám: ${megjelenitettEredmeny.szam}"),
                    subtitle: Text("Dátum: ${megjelenitettEredmeny.datum.toString().substring(0, 16)}"),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Próbálkozás", style: TextStyle(fontSize: 10)),
                        Text("${megjelenitettEredmeny.probalkozasok}", 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}