import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'ajout_moto.dart';

class MyMotoPage extends StatefulWidget {
  const MyMotoPage({super.key});

  @override
  State<MyMotoPage> createState() => _MyMotoPageState();
}

class _MyMotoPageState extends State<MyMotoPage> {
  Map<String, String>? moto;
  String? userType;

  @override
  void initState() {
    super.initState();
    _loadUserType();
  }

  Future<void> _loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userType = prefs.getString('type_engin'); // Type choisi à l’inscription
    });
  }

  @override
  Widget build(BuildContext context) {
    bool canAddMoto = userType != "TypeEngin.moto" && moto == null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Mes motos", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: moto != null
                ? ListView(children: [_buildMotoItem()])
                : const Center(child: Text("Aucune moto enregistrée.")),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: canAddMoto
                  ? () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddMotoPage()),
                );
                if (result != null && result is Map<String, String>) {
                  setState(() => moto = result);
                }
              }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canAddMoto ? Colors.amber : Colors.grey,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              child: Text(
                canAddMoto ? "AJOUTER UNE MOTO" : "MOTO NON MODIFIABLE",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotoItem() {
    return ListTile(
      leading: Image.asset("assets/images/moto1.png", width: 60),
      title: Text(moto!['marque'] ?? 'Inconnu'),
      subtitle: Text("Immatriculation : ${moto!['immatriculation']}"),
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddMotoPage(existingMoto: moto)),
        );
        if (result != null && result is Map<String, String>) {
          setState(() => moto = result);
        }
      },
    );
  }
}
