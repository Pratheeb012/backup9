import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
// ignore: depend_on_referenced_packages
import 'package:share_plus/share_plus.dart';
import '../models/member.dart';

class QrScreen extends StatefulWidget {
  final Function(Member) onMemberAdded;
  
  const QrScreen({super.key, required this.onMemberAdded});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  bool _showRegistrationForm = false;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String? _selectedPlan = '1 Month';
  final List<String> _plans = ['1 Month', '3 Months', '6 Months', '1 Year'];
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  
  get Share => null;

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image')),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null && mounted) {
        setState(() {
          _profileImage = File(photo.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to take photo')),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    setState(() {
                      _profileImage = null;
                    });
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Calculate due date based on selected plan
      DateTime dueDate = DateTime.now();
      double feeAmount = 0.0;
      
      switch (_selectedPlan) {
        case '1 Month':
          dueDate = dueDate.add(const Duration(days: 30));
          feeAmount = 1000.0; // Example fee
          break;
        case '3 Months':
          dueDate = dueDate.add(const Duration(days: 90));
          feeAmount = 2700.0; // Example fee with discount
          break;
        case '6 Months':
          dueDate = dueDate.add(const Duration(days: 180));
          feeAmount = 5000.0; // Example fee with discount
          break;
        case '1 Year':
          dueDate = dueDate.add(const Duration(days: 365));
          feeAmount = 9000.0; // Example fee with discount
          break;
      }

      final newMember = Member(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        photoUrl: _profileImage?.path,
        joinDate: DateTime.now(),
        planName: _selectedPlan ?? '1 Month',
        feeAmount: feeAmount,
        dueDate: dueDate,
      );
      
      widget.onMemberAdded(newMember);
      
      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _profileImage = null;
        _showRegistrationForm = false;
        _selectedPlan = '1 Month';
      });
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member added successfully!')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Our Gym'),
        actions: [
          if (!_showRegistrationForm)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                // Share the QR code
                final box = context.findRenderObject() as RenderBox?;
                Share.share(
                  'Scan this QR code to join our gym!',
                  subject: 'Join Our Gym',
                  sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                );
              },
            ),
        ],
      ),
      body: _showRegistrationForm ? _buildRegistrationForm() : _buildQrDisplay(),
    );
  }

  Widget _buildQrDisplay() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Scan to Join Our Gym',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: QrImageView(
              data: 'https://your-gym-website.com/join',
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.blue,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _showRegistrationForm = true;
              });
            },
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan Me to Join'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'or',
            style: TextStyle(color: Colors.grey),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _showRegistrationForm = true;
              });
            },
            child: const Text('Fill out the registration form'),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Join Our Gym',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            // Profile Image Picker
            Center(
              child: GestureDetector(
                onTap: _showImagePickerOptions,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: _profileImage != null
                      ? FileImage(_profileImage!)
                      : null,
                  child: _profileImage == null
                      ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            
            // Phone Field
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            
            // Email Field
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            
            // Plan Dropdown
            DropdownButtonFormField<String>(
              value: _selectedPlan,
              decoration: const InputDecoration(
                labelText: 'Select Membership Plan',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              items: _plans.map((String plan) {
                return DropdownMenuItem<String>(
                  value: plan,
                  child: Text(plan),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedPlan = newValue;
                  });
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a plan';
                }
                return null;
              },
            ),
            const SizedBox(height: 25),
            
            // Submit Button
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Complete Registration'),
            ),
            const SizedBox(height: 15),
            
            // Cancel Button
            TextButton(
              onPressed: () {
                setState(() {
                  _showRegistrationForm = false;
                  _formKey.currentState?.reset();
                  _profileImage = null;
                });
              },
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
