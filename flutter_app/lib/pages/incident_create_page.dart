import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:auth_front/services/incident_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// For web support
import 'package:http/http.dart' as http;

class IncidentCreatePage extends StatefulWidget {
  const IncidentCreatePage({super.key});

  @override
  State<IncidentCreatePage> createState() => _IncidentCreatePageState();
}

class _IncidentCreatePageState extends State<IncidentCreatePage> {
  final _descriptionController = TextEditingController();
  final _incidentService = IncidentService();
  final _picker = ImagePicker();

  dynamic _image;  // File for mobile, Uint8List for web
  String? _imageName;
  bool _loading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,  // Resize to prevent huge files
        maxHeight: 1080,
        imageQuality: 85,  // Compress
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          // Web: read as bytes
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _image = bytes;
            _imageName = pickedFile.name;
          });
        } else {
          // Mobile: use File
          setState(() {
            _image = File(pickedFile.path);
            _imageName = pickedFile.name;
          });
        }
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: $e")),
      );
    }
  }

  void _submit() async {
    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a description")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final success = await _incidentService.createIncident(
        description: _descriptionController.text,
        image: _image,
        imageName: _imageName,
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incident reported successfully!")),
        );
        Navigator.pop(context, true);  // Return true to indicate success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to report incident")),
        );
      }
    } catch (e) {
      print("Submit error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Incident")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: "Description",
                hintText: "Describe the incident...",
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            
            if (_image != null) ...[
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                      ? Image.memory(_image as Uint8List, fit: BoxFit.cover)  // Web
                      : Image.file(_image as File, fit: BoxFit.cover),  // Mobile
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => setState(() {
                  _image = null;
                  _imageName = null;
                }),
                icon: const Icon(Icons.delete),
                label: const Text("Remove Image"),
              ),
              const SizedBox(height: 20),
            ],
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Camera"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text("Gallery"),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submit,
                      child: const Text(
                        "Submit Report",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}