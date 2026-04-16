import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'engin.dart';

class PersonalDocumentPage extends StatefulWidget {
  const PersonalDocumentPage({super.key});

  @override
  State<PersonalDocumentPage> createState() => _PersonalDocumentPageState();
}

class _PersonalDocumentPageState extends State<PersonalDocumentPage> {
  File? _profileImage;
  File? _acteFile;
  File? _permisFile;
  File? _passportFile;
  File? _idFile;

  bool _isLoading = false;

  // --- Sélecteur générique de fichier ---
  Future<void> _pickFile(Function(File) onSelected) async {
    // 🔥 Correction : demander la permission (Android 7+)
    var status = await Permission.photos.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission refusée")),
      );
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg', 'doc', 'docx'],
    );
    if (result != null && result.files.single.path != null) {
      onSelected(File(result.files.single.path!));
    }
  }

  // --- Sélecteur de photo de profil ---
  Future<void> _pickProfileImage() async {
    // 🔥 Correction : permission obligatoire Android 7
    var status = await Permission.photos.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission refusée")),
      );
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _profileImage = File(result.files.single.path!);
      });
    }
  }

  Future<void> _pickPassport() async {
    if (_idFile != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous avez déjà importé une Carte d'identité. Supprimez-la pour importer un Passeport.")),
      );
      return;
    }
    await _pickFile((f) => setState(() => _passportFile = f));
  }

  Future<void> _pickId() async {
    if (_passportFile != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous avez déjà importé un Passeport. Supprimez-le pour importer une Carte d'identité.")),
      );
      return;
    }
    await _pickFile((f) => setState(() => _idFile = f));
  }

  // --- Soumission des documents ---
  Future<void> _submit() async {
    if (_profileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez ajouter une photo de profil.")),
      );
      return;
    }

    if (_acteFile == null || _permisFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez importer l'acte de naissance et le permis de conduire.")),
      );
      return;
    }

    if (_passportFile == null && _idFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez importer soit le passeport, soit la carte d'identité.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final conducteurId = prefs.getInt('conducteur_id');

      if (conducteurId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur : utilisateur non identifié.")),
        );
        setState(() => _isLoading = false);
        return;
      }

      var uri = Uri.parse("http://192.168.1.171:8081/api/documents/upload");
      var request = http.MultipartRequest('POST', uri);

      request.fields['id_conduct'] = conducteurId.toString();

      request.files.add(await http.MultipartFile.fromPath('image_driver', _profileImage!.path));
      request.files.add(await http.MultipartFile.fromPath('acte_naissance', _acteFile!.path));
      request.files.add(await http.MultipartFile.fromPath('permis_conduire', _permisFile!.path));

      if (_passportFile != null) {
        request.files.add(await http.MultipartFile.fromPath('passport', _passportFile!.path));
      } else if (_idFile != null) {
        request.files.add(await http.MultipartFile.fromPath('carte_identite', _idFile!.path));
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Documents soumis avec succès ✅")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AddEnginPage()),
        );
      } else {
        final body = await response.stream.bytesToString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur ${response.statusCode} : $body")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildDocCard({
    required String title,
    required File? file,
    required VoidCallback onUpload,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
              IconButton(
                icon: const Icon(Icons.upload_file, color: Colors.amber),
                onPressed: onUpload,
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (file != null)
            Row(
              children: [
                const Icon(Icons.insert_drive_file, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    file.path.split('/').last,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      if (file == _passportFile) _passportFile = null;
                      if (file == _idFile) _idFile = null;
                      if (file == _acteFile) _acteFile = null;
                      if (file == _permisFile) _permisFile = null;
                    });
                  },
                ),
              ],
            )
          else
            const Text("Aucun fichier sélectionné", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Documents personnels", style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                    child: _profileImage == null
                        ? const Icon(Icons.person, size: 60, color: Colors.white)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildDocCard(
              title: "Acte de naissance",
              file: _acteFile,
              onUpload: () => _pickFile((f) => setState(() => _acteFile = f)),
            ),
            _buildDocCard(
              title: "Permis de conduire",
              file: _permisFile,
              onUpload: () => _pickFile((f) => setState(() => _permisFile = f)),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildDocCard(
                    title: "Passeport",
                    file: _passportFile,
                    onUpload: _pickPassport,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text("OU", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: _buildDocCard(
                    title: "Carte d'identité",
                    file: _idFile,
                    onUpload: _pickId,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Soumettre", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
