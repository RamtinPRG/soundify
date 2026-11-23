import 'package:material_ui/material_ui.dart';

import '../../data/models/playlist.dart';

class PlaylistFormData {
  const PlaylistFormData({
    required this.name,
    required this.description,
    required this.isPublic,
  });

  final String name;
  final String description;
  final bool isPublic;
}

class PlaylistFormDialog extends StatefulWidget {
  const PlaylistFormDialog({super.key, this.playlist});

  final Playlist? playlist;

  @override
  State<PlaylistFormDialog> createState() => _PlaylistFormDialogState();
}

class _PlaylistFormDialogState extends State<PlaylistFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late bool _isPublic;

  bool get _isEditing => widget.playlist != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.playlist?.name ?? '');

    _descriptionController = TextEditingController(
      text: widget.playlist?.description ?? '',
    );

    _isPublic = widget.playlist?.isPublic ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      PlaylistFormData(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        isPublic: _isPublic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'ویرایش پلی‌لیست' : 'ایجاد پلی‌لیست'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'نام پلی‌لیست',
                  prefixIcon: Icon(Icons.queue_music),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'نام پلی‌لیست الزامی است';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'توضیحات (اختیاری)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              SwitchListTile(
                title: const Text('پلی‌لیست عمومی'),
                subtitle: Text(
                  _isPublic
                      ? 'دیگران می‌توانند این پلی‌لیست را مشاهده کنند'
                      : 'این پلی‌لیست خصوصی است',
                ),
                value: _isPublic,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() => _isPublic = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'ذخیره تغییرات' : 'ایجاد'),
        ),
      ],
    );
  }
}
