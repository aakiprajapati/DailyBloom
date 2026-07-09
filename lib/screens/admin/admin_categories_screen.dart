import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/category.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  void _refresh() => setState(() {});

  void _openCategoryModal({Category? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final iconCtrl = TextEditingController(text: existing?.icon ?? '');
    final descCtrl = TextEditingController(text: existing?.desc ?? '');
    String status = existing?.status ?? 'Published';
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
                          existing == null ? 'Add category' : 'Edit category',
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
                    _ModalField(controller: nameCtrl, hint: 'Mindfulness'),
                    const SizedBox(height: 14),
                    const _FieldLabel('Icon (emoji or short label)'),
                    _ModalField(controller: iconCtrl, hint: '🧘'),
                    const SizedBox(height: 14),
                    const _FieldLabel('Description'),
                    _ModalField(
                      controller: descCtrl,
                      hint: 'Quotes about presence, breath, and stillness.',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Status'),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Published', child: Text('Published')),
                        DropdownMenuItem(value: 'Draft', child: Text('Draft')),
                      ],
                      onChanged: (v) => setModalState(() => status = v ?? 'Published'),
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
                                setModalState(() => errorText = 'Category name is required.');
                                return;
                              }
                              final icon = iconCtrl.text.trim().isEmpty ? '✺' : iconCtrl.text.trim();
                              final desc = descCtrl.text.trim();

                              if (existing == null) {
                                addCategory(Category(
                                  id: nextCategoryId++,
                                  name: name,
                                  icon: icon,
                                  desc: desc,
                                  status: status,
                                ));
                              } else {
                                updateCategoryFields(
                                  existing.id,
                                  name: name,
                                  icon: icon,
                                  desc: desc,
                                  status: status,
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
                            child: Text(existing == null ? 'Save category' : 'Save changes'),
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

  void _confirmDelete(Category c) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text('Quotes using "${c.name}" keep their other categories.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              deleteCategoryById(c.id);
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
              const Text('Categories', style: TextStyle(fontSize: 22, fontFamily: 'serif')),
              ElevatedButton(
                onPressed: () => _openCategoryModal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.moss,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text('+ Add category'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final c = categories[index];
                final count = quotes.where((q) => q.cats.contains(c.id)).length;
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
                      Text(c.icon, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text('$count quotes', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.status == 'Published' ? AppColors.mossPale : const Color(0xFFF1E6C8),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          c.status,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: c.status == 'Published' ? AppColors.mossDark : const Color(0xFF7A5D0E),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkSoft),
                        onPressed: () => _openCategoryModal(existing: c),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.inkSoft),
                        onPressed: () => _confirmDelete(c),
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