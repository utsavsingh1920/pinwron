import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../app_state.dart';
import '../../core/theme/pinwron_style.dart';

class CreatePinScreen extends StatefulWidget {
  final PinwronAppState app;
  const CreatePinScreen({super.key, required this.app});
  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  final title = TextEditingController(), description = TextEditingController();
  String category = 'Nature';
  String? imagePath;
  Future<void> pick() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (x == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final extension = x.path.contains('.') ? x.path.split('.').last : 'jpg';
    final destination =
        '${directory.path}/pin_${DateTime.now().microsecondsSinceEpoch}.$extension';
    await File(x.path).copy(destination);
    if (mounted) setState(() => imagePath = destination);
  }

  void publish() {
    if (imagePath == null || title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a photo and add a title first.')),
      );
      return;
    }
    final id = 'created_${DateTime.now().microsecondsSinceEpoch}';
    widget.app.addPin({
      'id': id,
      'title': title.text.trim(),
      'category': category,
      'path': imagePath!,
      'description': description.text.trim(),
    });
    title.clear();
    description.clear();
    setState(() => imagePath = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your Pin has been added to your profile and Home feed.'),
      ),
    );
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Create a Pin',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
        ),
        const Text(
          'Share something that inspires you.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: pick,
          child: Container(
            height: 230,
            decoration: BoxDecoration(
              color: canvas,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: line),
            ),
            child: imagePath == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: brand,
                        size: 54,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Upload Photo or Video',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Drag and drop or tap to choose a file',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(File(imagePath!), fit: BoxFit.cover),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: title,
          decoration: const InputDecoration(
            labelText: 'Title *',
            hintText: 'Add a title for your Pin',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: description,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText: 'Tell more about your Pin...',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            'Nature',
            'Travel',
            'Architecture',
            'Food',
            'Fashion',
            'Art & Illustration',
            'Photography',
            'Technology & Design',
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => category = v ?? category),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: publish,
            child: const Text('Publish'),
          ),
        ),
      ],
    ),
  );
}
