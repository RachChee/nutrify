import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase/supabase_config.dart';

class ImageUploadService {
  static final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  static Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // Pick image from camera
  static Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  // Upload menu item reference image to Supabase Storage
  static Future<String?> uploadMenuImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileExt = imageFile.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'menu-images/$fileName';

      // Upload to Supabase Storage
      await supabase.storage.from('menu-images').uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      // Get public URL
      final imageUrl = supabase.storage.from('menu-images').getPublicUrl(filePath);

      return imageUrl;
    } catch (e) {
      print('Error uploading menu image: $e');
      return null;
    }
  }

  // Upload meal entry after image to Supabase Storage
  static Future<String?> uploadMealImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileExt = imageFile.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'meal-images/$fileName';

      // Upload to Supabase Storage
      await supabase.storage.from('meal-images').uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      // Get public URL
      final imageUrl = supabase.storage.from('meal-images').getPublicUrl(filePath);

      return imageUrl;
    } catch (e) {
      print('Error uploading meal image: $e');
      return null;
    }
  }

  // Upload from File path (for backward compatibility)
  static Future<String?> uploadMenuImageFromPath(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final fileExt = imagePath.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'menu-images/$fileName';

      await supabase.storage.from('menu-images').uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final imageUrl = supabase.storage.from('menu-images').getPublicUrl(filePath);

      return imageUrl;
    } catch (e) {
      print('Error uploading image from path: $e');
      return null;
    }
  }

  // Upload meal image from local file path
  static Future<String?> uploadMealImageFromPath(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final fileExt = imagePath.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'meal-images/$fileName';

      await supabase.storage.from('meal-images').uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final imageUrl =
          supabase.storage.from('meal-images').getPublicUrl(filePath);

      return imageUrl;
    } catch (e) {
      print('Error uploading meal image from path: $e');
      return null;
    }
  }

  // Delete image from storage
  static Future<bool> deleteImage(String imageUrl, String bucket) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final filePathIndex = pathSegments.indexOf(bucket) + 1;
      final filePath = pathSegments.sublist(filePathIndex).join('/');

      await supabase.storage.from(bucket).remove([filePath]);
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }
}