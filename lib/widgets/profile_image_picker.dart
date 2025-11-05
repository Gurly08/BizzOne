// ignore_for_file: unused_field

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_sv.dart';

class ProfileImagePicker extends StatefulWidget {
  final String? currentImagePath;
  final String userId;
  final Function(String?) onImageSelected;
  final double size;

  const ProfileImagePicker({
    super.key,
    this.currentImagePath,
    required this.userId,
    required this.onImageSelected,
    this.size = 100,
  });

  @override
  State<ProfileImagePicker> createState() => _ProfileImagePickerState();
}

class _ProfileImagePickerState extends State<ProfileImagePicker> {
  String? _selectedImagePath;
  File? _selectedImageFile;

  @override
  void initState() {
    super.initState();
    _selectedImagePath = widget.currentImagePath;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      File? imageFile;
      if (source == ImageSource.camera) {
        imageFile = await ImageService.pickImageFromCamera();
      } else {
        imageFile = await ImageService.pickImageFromGallery();
      }

      if (imageFile != null && mounted) {
        // Simpan gambar ke local storage
        final savedPath = await ImageService.saveImageToAppDirectory(
          imageFile, 
          widget.userId
        );

        if (savedPath != null && mounted) {
          setState(() {
            _selectedImagePath = savedPath;
            _selectedImageFile = File(savedPath);
          });
          widget.onImageSelected(savedPath);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _removeImage() async {
    if (mounted) {
      setState(() {
        _selectedImagePath = null;
        _selectedImageFile = null;
      });
      widget.onImageSelected(null);
      
      // Hapus gambar dari storage jika ada gambar lama
      if (widget.currentImagePath != null) {
        await ImageService.deleteImage(widget.currentImagePath);
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: _selectedImagePath != null
                  ? ClipOval(
                      child: Image.file(
                        File(_selectedImagePath!),
                        width: widget.size,
                        height: widget.size,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholder();
                        },
                      ),
                    )
                  : _buildPlaceholder(),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: IconButton(
                  icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  onPressed: _showImageSourceDialog,
                ),
              ),
            ),
          ],
        ),
        if (_selectedImagePath != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _removeImage,
            child: const Text(
              'Remove Photo',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey,
      ),
      child: Icon(
        Icons.person,
        size: widget.size * 0.6,
        color: Colors.white,
      ),
    );
  }
}