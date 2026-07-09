import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/author.dart';

class AdminAuthorsScreen extends StatefulWidget {
  const AdminAuthorsScreen({super.key});

  @override
  State<AdminAuthorsScreen> createState() => _AdminAuthorsScreenState();
}

class _AdminAuthorsScreenState extends State<AdminAuthorsScreen> {
  void _refresh() => setState(() {});

  void _openAuthorModal({Author? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final tagCtrl = TextEditingController(text: existing?.tag ?? '');
    final bioCtrl = TextEditingController(text: existing?.bio ?? '');
    bool photoAttached = existing != null; // mock: assume existing authors already "have" a photo
    String? errorText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          existing == null ? 'Add author' : 'Edit author',
                          style: const TextStyle(fontSize: 18, fontFamily: 'serif'),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(sheetContext).pop(),
                          child: const Icon(Icons.close, size: 20, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (errorText != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE8E5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          errorText!,
                          style: const TextStyle(color: AppColors.danger, fontSize: 12.5),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const _FieldLabel('Name'),
                    _ModalField(controller: nameCtrl, hint: 'Marcus Aurelius'),
                    const SizedBox(height: 14),
                    const _FieldLabel('Tag / era'),
                    _ModalField(controller: tagCtrl, hint: 'Stoic philosopher'),
                    const SizedBox(height: 14),
                    const _FieldLabel('Short bio'),
                    _ModalField(
                      controller: bioCtrl,
                      hint: 'Roman emperor and Stoic philosopher, author of Meditations.',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Photo'),
                    GestureDetector(
                      onTap: () => setModalState(() => photoAttached = true),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: photoAttached ? AppColors.moss : AppColors.line,
                            style: BorderStyle.solid,
                            width: photoAttached ? 1.5 : 1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: photoAttached ? AppColors.mossPale : Colors.transparent,
                        ),
                        child: Text(
                          photoAttached ? '✓ Photo attached' : 'Tap to upload photo (mock)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: photoAttached ? AppColors.mossDark : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.moss,
                              side: const BorderSide(color: AppColors.moss),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final name = nameCtrl.text.trim();
                              if (name.isEmpty) {
                                setModalState(() => errorText = 'Author name is required.');
                                return;
                              }
                              final tag = tagCtrl.text.trim();
                              final bio = bioCtrl.text.trim();

                              if (existing == null) {
                                addAuthor(Author(
                                  id: nextAuthorId++,
                                  name: name,
                                  tag: tag,
                                  bio: bio,
                                ));
                              } else {
                                updateAuthorFields(
                                  existing.id,
                                  name: name,
                                  tag: tag,
                                  bio: bio,
                                );
                              }
                              Navigator.of(sheetContext).pop();
                              _refresh();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.moss,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(existing == null ? 'Save author' : 'Save changes'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(Author a) {
    if (authorInUse(a.id)) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text("Can't delete author"),
          content: Text('One or more quotes still use "${a.name}". Reassign or delete those quotes first.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete author?'),
        content: Text('This will remove "${a.name}" permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              deleteAuthorById(a.id);
              Navigator.of(dialogContext).pop();
              _refresh();
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Authors', style: TextStyle(fontSize: 22, fontFamily: 'serif')),
              ElevatedButton(
                onPressed: () => _openAuthorModal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.moss,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text('+ Add author'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: authors.length,
              itemBuilder: (context, index) {
                final a = authors[index];
                final count = quotes.where((q) => q.authorId == a.id).length;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(
                              a.tag.isEmpty ? '—' : a.tag,
                              style: const TextStyle(fontSize: 11, color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      Text('$count quotes', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkSoft),
                        onPressed: () => _openAuthorModal(existing: a),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.inkSoft),
                        onPressed: () => _confirmDelete(a),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.inkSoft,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _ModalField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _ModalField({required this.controller, required this.hint, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.line),
        ),
      ),
    );
  }
}