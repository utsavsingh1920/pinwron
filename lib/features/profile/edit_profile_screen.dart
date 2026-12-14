import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../app_state.dart';
import '../../core/theme/pinwron_style.dart';

class EditProfileScreen extends StatefulWidget {
  final PinwronAppState app;
  const EditProfileScreen({super.key, required this.app});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: widget.app.userName);
  late final bio = TextEditingController(text: widget.app.userBio);
  String? avatar;
  String? cover;
  Future<void> chooseAvatar() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (x == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final extension = x.path.contains('.') ? x.path.split('.').last : 'jpg';
    final destination =
        '${directory.path}/avatar_${DateTime.now().microsecondsSinceEpoch}.$extension';
    await File(x.path).copy(destination);
    if (mounted) setState(() => avatar = destination);
  }

  Future<void> chooseCover() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (x == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final extension = x.path.contains('.') ? x.path.split('.').last : 'jpg';
    final destination =
        '${directory.path}/cover_${DateTime.now().microsecondsSinceEpoch}.$extension';
    await File(x.path).copy(destination);
    if (mounted) setState(() => cover = destination);
  }

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Edit Profile',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Profile background',
          style: TextStyle(
            color: brand,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 9),
        InkWell(
          onTap: chooseCover,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 124,
            decoration: BoxDecoration(
              color: canvas,
              borderRadius: BorderRadius.circular(18),
              image: (cover ?? widget.app.coverPath) == null
                  ? null
                  : DecorationImage(
                      image: FileImage(File(cover ?? widget.app.coverPath!)),
                      fit: BoxFit.cover,
                    ),
            ),
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Change cover photo',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: InkWell(
            onTap: chooseAvatar,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 49,
                  backgroundColor: canvas,
                  backgroundImage: (avatar ?? widget.app.avatarPath) == null
                      ? null
                      : FileImage(File(avatar ?? widget.app.avatarPath!)),
                  child: (avatar ?? widget.app.avatarPath) == null
                      ? const Icon(Icons.person, size: 42, color: brand)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: brand,
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Change profile photo',
            style: TextStyle(
              color: brand,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _field('Name', name, Icons.person_outline),
        const SizedBox(height: 14),
        _field('Bio', bio, Icons.info_outline, maxLines: 3),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () async {
              widget.app.updateProfile(
                name.text.trim(),
                bio.text.trim(),
                avatar ?? widget.app.avatarPath,
                cover ?? widget.app.coverPath,
              );
              await widget.app.persist();
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check_rounded),
            label: const Text('Save Changes'),
          ),
        ),
      ],
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: brand),
      ),
    );
  }
}
