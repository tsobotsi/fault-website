import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/fault_model.dart';
import '../services/auth_service.dart';
import '../services/fault_service.dart';
import '../services/storage_service.dart';
import '../widgets/background_shell.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import 'success_screen.dart';

class ReportFaultScreen extends StatefulWidget {
  const ReportFaultScreen({super.key});

  @override
  State<ReportFaultScreen> createState() => _ReportFaultScreenState();
}

class _ReportFaultScreenState extends State<ReportFaultScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  final FaultService _faultService = FaultService();
  final StorageService _storageService = StorageService();
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  String? _selectedType;
  File? _selectedImage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (file == null) return;

    setState(() {
      _selectedImage = File(file.path);
    });
  }

  Future<void> _submitFault() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a fault type')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _authService.ensureAnonymousUser();
      final currentUser = _authService.currentUser;

      String photoUrl = '';
      if (_selectedImage != null) {
        photoUrl = await _storageService.uploadFaultImage(_selectedImage!);
      }

      final fault = FaultModel(
        id: '',
        type: _selectedType!,
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        photoUrl: photoUrl,
        status: 'new',
        createdAt: null,
        userId: currentUser?.uid ?? '',
        userEmail: currentUser?.email ?? 'anonymous',
      );

      await _faultService.addFault(fault);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const SuccessScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit fault: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      hintText: 'Fault Type',
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.10),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.20)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Colors.greenAccent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundShell(
      title: 'Submit Fault',
      showBack: true,
      child: GlassCard(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Submit Fault',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: _selectedType,
                dropdownColor: Colors.grey.shade900,
                style: const TextStyle(color: Colors.white),
                decoration: _dropdownDecoration(),
                items: const [
                  DropdownMenuItem(value: 'Pothole', child: Text('Pothole')),
                  DropdownMenuItem(value: 'Water Leak', child: Text('Water Leak')),
                  DropdownMenuItem(
                    value: 'Street Light Out',
                    child: Text('Street Light Out'),
                  ),
                  DropdownMenuItem(value: 'Sewage Spill', child: Text('Sewage Spill')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedType = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _descriptionController,
                hintText: 'Description of the problem',
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _locationController,
                hintText: 'Location',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Location is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _pickImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(
                  _selectedImage == null ? 'Add Photo (optional)' : 'Change Photo',
                ),
              ),
              if (_selectedImage != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    _selectedImage!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              CustomButton(
                text: 'Submit Fault',
                onPressed: _submitFault,
                isLoading: _isSubmitting,
                icon: Icons.send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}