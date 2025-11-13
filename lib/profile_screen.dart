import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'services/image_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _avatarBase64;
  bool _isLoading = true;

  final TextEditingController _nameController =
      TextEditingController(text: 'Иван Иванов');
  final TextEditingController _emailController =
      TextEditingController(text: 'ivan@example.com');

  @override
  void initState() {
    super.initState();
    _loadSavedAvatar();
  }

  Future<void> _loadSavedAvatar() async {
    final savedBase64 = await ImageService.getSavedImageBase64();
    setState(() {
      _avatarBase64 = savedBase64;
      _isLoading = false;
    });
  }

  Future<void> _pickImage() async {
    try {
      final XFile? imageFile = await ImageService.pickImage();
      if (imageFile != null) {
        await ImageService.saveImageAsBase64(imageFile);

        final newBase64 = await ImageService.getSavedImageBase64();
        setState(() {
          _avatarBase64 = newBase64;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Аватар успешно обновлен!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('Ошибка при выборе изображения: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при выборе изображения: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteAvatar() async {
    await ImageService.deleteSavedImage();
    setState(() {
      _avatarBase64 = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Аватар удален'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Widget _buildAvatar() {
    if (_isLoading) {
      return CircleAvatar(
        radius: 60,
        backgroundColor: Colors.grey[300],
        child: CircularProgressIndicator(),
      );
    }

    ImageProvider imageProvider;

    if (_avatarBase64 != null) {
      try {
        imageProvider = ImageService.base64ToImageProvider(_avatarBase64!);
      } catch (e) {
        print('Ошибка загрузки аватара: $e');
        imageProvider = AssetImage('assets/default_avatar.png');
      }
    } else {
      imageProvider = AssetImage('assets/default_avatar.png');
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey[300],
            backgroundImage: imageProvider,
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(60),
              ),
              child: Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Профиль пользователя'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    child: _buildAvatar(),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Нажмите на аватар для изменения',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 30),
                  if (_avatarBase64 != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: ElevatedButton.icon(
                        onPressed: _deleteAvatar,
                        icon: Icon(Icons.delete, size: 20),
                        label: Text('Удалить фото'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                      ),
                    ),
                  _buildUserInfoCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildUserInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Информация о пользователе',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 20),
            _buildInfoField('Имя', _nameController),
            SizedBox(height: 15),
            _buildInfoField('Email', _emailController),
            SizedBox(height: 25),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Информация сохранена!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: Text('Сохранить информацию'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 5),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
