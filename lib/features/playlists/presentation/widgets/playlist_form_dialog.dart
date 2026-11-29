import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/design_system/text_formatters.dart';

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
  bool _submitted = false;

  void _updateDirection() => setState(() {});

  bool get _isEditing => widget.playlist != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.playlist?.name ?? '');

    _descriptionController = TextEditingController(
      text: widget.playlist?.description ?? '',
    );

    _isPublic = widget.playlist?.isPublic ?? false;
    _nameController.addListener(_updateDirection);
    _descriptionController.addListener(_updateDirection);
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateDirection);
    _descriptionController.removeListener(_updateDirection);
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitted || !_formKey.currentState!.validate()) return;
    _submitted = true;
    FocusScope.of(context).unfocus();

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'نام و توضیحات پلی‌لیست را وارد کنید.',
                style: SoundifyTypography.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SoundifySpacing.md),
              TextFormField(
                controller: _nameController,
                textDirection: metadataDirection(
                  _nameController.text,
                  fallback: Directionality.of(context),
                ),
                autofocus: !_isEditing,
                autovalidateMode: AutovalidateMode.onUserInteraction,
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

              const SizedBox(height: SoundifySpacing.md),

              TextFormField(
                controller: _descriptionController,
                textDirection: metadataDirection(
                  _descriptionController.text,
                  fallback: Directionality.of(context),
                ),
                minLines: 2,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'توضیحات (اختیاری)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: SoundifySpacing.sm),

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
