import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // Pilih gambar dari gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  // Pilih gambar dari camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  // Simpan gambar ke local storage
  static Future<String?> saveImageToAppDirectory(File imageFile, String userId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = 'profile_$userId${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String savedPath = join(directory.path, fileName);
      
      // Copy file ke directory aplikasi
      await imageFile.copy(savedPath);
      return savedPath;
    } catch (e) {
      print('Error saving image: $e');
      return null;
    }
  }

  // Hapus gambar
  static Future<void> deleteImage(String? imagePath) async {
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        final file = File(imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        print('Error deleting image: $e');
      }
    }
  }
}