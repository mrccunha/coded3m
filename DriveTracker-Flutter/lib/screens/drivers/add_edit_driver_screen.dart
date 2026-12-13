import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/driver.dart';
import '../../providers/drivers_provider.dart';

class AddEditDriverScreen extends StatefulWidget {
  final Driver? driver;
  const AddEditDriverScreen({super.key, this.driver});

  @override
  State<AddEditDriverScreen> createState() => _AddEditDriverScreenState();
}

class _AddEditDriverScreenState extends State<AddEditDriverScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _license;
  String _category = 'B';
  Uint8List? _photoData;

  static const _categories = ['A', 'B', 'C', 'D', 'E', 'AB', 'AC', 'AD', 'AE'];

  bool get _isEditing => widget.driver != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.driver?.name ?? '');
    _license = TextEditingController(text: widget.driver?.licenseNumber ?? '');
    _category = widget.driver?.licenseCategory ?? 'B';
    _photoData = widget.driver?.photoData;
  }

  @override
  void dispose() {
    _name.dispose();
    _license.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DriversProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Motorista' : 'Novo Motorista'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Salvar'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Photo
              GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 48,
                  backgroundImage:
                      _photoData != null ? MemoryImage(_photoData!) : null,
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  child: _photoData == null
                      ? const Icon(Icons.camera_alt, size: 36, color: Colors.blue)
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.photo_library_outlined, size: 16),
                label: const Text('Alterar foto'),
                onPressed: _pickPhoto,
              ),
              const SizedBox(height: 20),
              // Name
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nome completo',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 16),
              // License number
              TextFormField(
                controller: _license,
                decoration: const InputDecoration(
                  labelText: 'Número da CNH',
                  prefixIcon: Icon(Icons.credit_card_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Informe o número da CNH' : null,
              ),
              const SizedBox(height: 16),
              // Category
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Categoria da CNH',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'B'),
              ),

              // Error message
              if (vm.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(vm.errorMessage!,
                    style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();

    ImageSource? source;
    if (kIsWeb) {
      // Camera may not be available on web; go straight to gallery
      source = ImageSource.gallery;
    } else {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Câmera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      );
    }

    if (source == null) return;
    final file = await picker.pickImage(source: source, imageQuality: 70);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => _photoData = bytes);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<DriversProvider>();

    if (_isEditing) {
      await vm.updateDriver(
        widget.driver!,
        name: _name.text,
        licenseNumber: _license.text,
        licenseCategory: _category,
        photoData: _photoData,
      );
    } else {
      await vm.addDriver(
        name: _name.text,
        licenseNumber: _license.text,
        licenseCategory: _category,
        photoData: _photoData,
      );
    }

    if (vm.errorMessage == null && mounted) Navigator.pop(context);
  }
}
