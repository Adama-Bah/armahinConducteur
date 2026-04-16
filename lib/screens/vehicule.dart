import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'ajout_vehicule.dart';

class MyVehiclePage extends StatefulWidget {
  const MyVehiclePage({super.key});

  @override
  State<MyVehiclePage> createState() => _MyVehiclePageState();
}

class _MyVehiclePageState extends State<MyVehiclePage> {
  Map<String, String>? vehicule;
  String? userType;

  @override
  void initState() {
    super.initState();
    _loadUserType();
  }

  Future<void> _loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userType = prefs.getString('type_engin');
    });
  }

  @override
  Widget build(BuildContext context) {
    bool canAddVehicle = userType != "TypeEngin.vehicule" && vehicule == null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Mes véhicules", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: vehicule != null
                ? ListView(children: [_buildVehicleItem()])
                : const Center(child: Text("Aucun véhicule enregistré.")),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: canAddVehicle
                  ? () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddVehiclePage()),
                );
                if (result != null && result is Map<String, String>) {
                  setState(() => vehicule = result);
                }
              }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canAddVehicle ? Colors.amber : Colors.grey,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              child: Text(
                canAddVehicle
                    ? "AJOUTER UN VÉHICULE"
                    : "VÉHICULE NON MODIFIABLE",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleItem() {
    return ListTile(
      leading: Image.asset("assets/images/voiture1.png", width: 60),
      title: Text(vehicule!['marque'] ?? 'Inconnu'),
      subtitle: Text("Immatriculation : ${vehicule!['immatriculation']}"),
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AddVehiclePage(existingVehicle: vehicule)),
        );
        if (result != null && result is Map<String, String>) {
          setState(() => vehicule = result);
        }
      },
    );
  }
}
