import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Para peticiones a internet
import 'dart:convert'; // Para procesar datos JSON

void main() => runApp(const MiAppDeHabitos());

class MiAppDeHabitos extends StatelessWidget {
  const MiAppDeHabitos({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PantallaHabitos(),
    );
  }
}

class PantallaHabitos extends StatefulWidget {
  const PantallaHabitos({super.key});

  @override
  State<PantallaHabitos> createState() => _PantallaHabitosState();
}

class _PantallaHabitosState extends State<PantallaHabitos> {
  // --- CONTROLADORES ---
  final TextEditingController _controladorHabito = TextEditingController();
  final TextEditingController _controladorNotas = TextEditingController();

  // --- ESTADO DE LA APP ---
  final List<Map<String, dynamic>> misHabitos = [
    {'nombre': 'Levantarme a las 07:00', 'hecho': false},
    {'nombre': 'Comer sano', 'hecho': false},
  ];

  String fraseApi = "Cargando inspiracion";
  bool cargandoFrase = true;

  // --- LÓGICA DE API ---
  @override
  void initState() {
    super.initState();
    obtenerFrase(); // Trae la frase apenas inicia la app
  }

  Future<void> obtenerFrase() async {
    setState(() => cargandoFrase = true);
    try {
      // Usamos una API de citas celebres
      final response = await http.get(Uri.parse('https://api.quotable.io/random?tags=motivational'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          fraseApi = "“${data['content']}”\n— ${data['author']}";
          cargandoFrase = false;
        });
      }
    } catch (e) {
      setState(() {
        fraseApi = "La disciplina tarde o temprano vencera al talento";
        cargandoFrase = false;
      });
    }
  }

  // FUNCIONES CRUD 
  void _agregarHabito() {
    if (_controladorHabito.text.isNotEmpty) {
      setState(() {
        misHabitos.add({'nombre': _controladorHabito.text, 'hecho': false});
      });
      _controladorHabito.clear();
      Navigator.pop(context);
    }
  }

  void _editarHabito(int index) {
    _controladorHabito.text = misHabitos[index]['nombre'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Habito'),
        content: TextField(controller: _controladorHabito, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() => misHabitos[index]['nombre'] = _controladorHabito.text);
              _controladorHabito.clear();
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _eliminarHabito(int index) {
    setState(() => misHabitos.removeAt(index));
  }

  void _mostrarVentanaAgregar() {
    _controladorHabito.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Meta'),
        content: TextField(controller: _controladorHabito, decoration: const InputDecoration(hintText: "Ej. Meditar 10 min")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ElevatedButton(onPressed: _agregarHabito, child: const Text('Añadir')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int completados = misHabitos.where((h) => h['hecho'] == true).length;
    int total = misHabitos.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker & Blog'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: obtenerFrase),
        ],
      ),
      body: Column(
        children: [
          // SECCION FRASE
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (cargandoFrase)
                      const LinearProgressIndicator()
                    else
                      Text(fraseApi, textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 15)),
                    const SizedBox(height: 10),
                    Text("Progreso del dia: $completados de $total", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),

          // LISTA DE HABITOS
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount: misHabitos.length,
              itemBuilder: (context, index) {
                final h = misHabitos[index];
                return ListTile(
                  leading: Checkbox(
                    value: h['hecho'],
                    onChanged: (val) => setState(() => h['hecho'] = val!),
                  ),
                  title: Text(h['nombre'], style: TextStyle(decoration: h['hecho'] ? TextDecoration.lineThrough : null)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editarHabito(index)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _eliminarHabito(index)),
                    ],
                  ),
                );
              },
            ),
          ),

          const Divider(),

          // BLOC DE NOTAS
          const Text("DIARIO PERSONAL", style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 12)),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _controladorNotas,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: "¿Cómo fue tu día?",
                  fillColor: Colors.amber[50],
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarVentanaAgregar,
        child: const Icon(Icons.add),
      ),
    );
  }
}