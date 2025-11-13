import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      print('Ошибка при выборе изображения: $e');
      return null;
    }
  }

  static Future<void> saveImageAsBase64(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_avatar_base64', base64Image);
    } catch (e) {
      print('Ошибка при сохранении изображения: $e');
    }
  }

  static Future<String?> getSavedImageBase64() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_avatar_base64');
  }

  static Future<void> deleteSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_avatar_base64');
  }

  static ImageProvider base64ToImageProvider(String base64String) {
    try {
      String cleanBase64 = base64String;
      if (base64String.contains(',')) {
        cleanBase64 = base64String.split(',').last;
      }

      final bytes = base64Decode(cleanBase64);
      return MemoryImage(bytes);
    } catch (e) {
      print('Ошибка при конвертации base64: $e');
      return AssetImage('assets/default_avatar.png');
    }
  }
}
