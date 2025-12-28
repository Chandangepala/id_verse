import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../widgets/custom_form_field.dart';
import 'id_card_screen.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  final _orgController = TextEditingController();
  
  File? _imageFile;
  DateTime? _selectedDate;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a profile picture')),
        );
        return;
      }

      final user = UserModel(
        id: const Uuid().v4(),
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        fatherName: _fatherNameController.text,
        mobileNumber: _mobileController.text,
        address: _addressController.text,
        email: _emailController.text,
        dob: _selectedDate!,
        profileImagePath: _imageFile!.path,
        organization: _orgController.text.isNotEmpty ? _orgController.text : null,
        issueDate: DateTime.now(),
      );

      Provider.of<UserProvider>(context, listen: false).saveUser(user);
      
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const IdCardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                  child: _imageFile == null
                      ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              CustomFormField(
                label: 'First Name',
                controller: _firstNameController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              CustomFormField(
                label: 'Last Name',
                controller: _lastNameController,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              CustomFormField(
                label: 'Father\'s Name',
                controller: _fatherNameController,
              ),
              CustomFormField(
                label: 'Mobile Number',
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.length < 10 ? 'Invalid Number' : null,
              ),
              CustomFormField(
                label: 'Email Address',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => !v!.contains('@') ? 'Invalid Email' : null,
              ),
              CustomFormField(
                label: 'Date of Birth',
                controller: _dobController,
                readOnly: true,
                onTap: () => _selectDate(context),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              CustomFormField(
                label: 'Organization',
                controller: _orgController,
              ),
              CustomFormField(
                label: 'Address',
                controller: _addressController,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Generate ID Card'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
