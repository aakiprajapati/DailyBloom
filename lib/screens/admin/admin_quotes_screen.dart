import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/quote.dart';

class AdminQuotesScreen extends StatefulWidget {
  const AdminQuotesScreen({super.key});

  @override
  State<AdminQuotesScreen> createState() => _AdminQuotesScreenState();
}

class _AdminQuotesScreenState extends State<AdminQuotesScreen> {
  String _search = '';
  int? _filterCatId;
  String? _filterStatus;

  void _refresh() => setState(() {});

  void _openQuoteModal({Quote? existing}) {
    final textCtrl = TextEditingController(text: existing?.text ?? '');
    int authorId = existing?.authorId ?? authors.first.id;
    List<int> selectedCats = existing != null ? [...existing.cats] : [];
    bool imgAttached = existing?.img ?? false;
    bool audioAttached = existing?.hasAudio ?? false;
    String status = existing?.status ?? 'Draft';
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
                          existing == null ? 'Add quote' : 'Edit quote',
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

                    const _FieldLabel('Quote text'),
                    TextField(
                      controller: textCtrl,
                      maxLines: 3,
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        hintText: 'You have power over your mind, not outside events.',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${textCtrl.text.length} / 220',
                        style: const TextStyle(fontSize: 11, color: AppColors.inkSoft),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const _FieldLabel('Author'),
                    DropdownButtonFormField<int>(
                      value: authorId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                      ),
                      items: authors
                          .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                          .toList(),
                      onChanged: (v) => setModalState(() => authorId = v ?? authors.first.id),
                    ),
                    const SizedBox(height: 14),

                    const _FieldLabel('Categories (select at least one)'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((c) {
                        final selected = selectedCats.contains(c.id);
                        return GestureDetector(
                          onTap: () => setModalState(() {
                            if (selected) {
                              selectedCats.remove(c.id);
                            } else {
                              selectedCats.add(c.id);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.moss : Colors.white,
                              border: Border.all(color: selected ? AppColors.moss : AppColors.line),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${c.icon} ${c.name}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : AppColors.inkSoft,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    const _FieldLabel('Background image'),
                    GestureDetector(
                      onTap: () => setModalState(() => imgAttached = true),
                      child: _uploadBox(imgAttached, 'Image attached', 'Tap to upload image (mock)'),
                    ),
                    const SizedBox(height: 14),

                    const _FieldLabel('Narration audio'),
                    GestureDetector(
                      onTap: () => setModalState(() => audioAttached = true),
                      child: _uploadBox(audioAttached, 'Audio attached', 'Tap to upload audio (mock)'),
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
                        DropdownMenuItem(value: 'Draft', child: Text('Draft')),
                        DropdownMenuItem(value: 'Published', child: Text('Published')),
                      ],
                      onChanged: (v) => setModalState(() => status = v ?? 'Draft'),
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
                              final text = textCtrl.text.trim();
                              if (text.isEmpty) {
                                setModalState(() => errorText = 'Quote text is required.');
                                return;
                              }
                              if (text.length > 220) {
                                setModalState(() => errorText = 'Keep quotes under 220 characters.');
                                return;
                              }
                              if (selectedCats.isEmpty) {
                                setModalState(() => errorText = 'Choose at least one category.');
                                return;
                              }

                              if (existing == null) {
                                addQuote(Quote(
                                  id: nextQuoteId++,
                                  text: text,
                                  authorId: authorId,
                                  cats: [...selectedCats],
                                  img: imgAttached,
                                  audioPath: audioAttached ? 'audio/placeholder.mp3' : null,
                                  status: status,
                                ));
                              } else {
                                existing.text = text;
                                existing.authorId = authorId;
                                existing.cats = [...selectedCats];
                                existing.img = imgAttached;
                                existing.audioPath = audioAttached
                                    ? (existing.audioPath ?? 'audio/placeholder.mp3')
                                    : null;
                                existing.status = status;
                              }
                              Navigator.of(sheetContext).pop();
                              _refresh();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.moss,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(existing == null ? 'Save quote' : 'Save changes'),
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

  Widget _uploadBox(bool attached, String attachedLabel, String emptyLabel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: attached ? AppColors.moss : AppColors.line, width: attached ? 1.5 : 1),
        borderRadius: BorderRadius.circular(10),
        color: attached ? AppColors.mossPale : Colors.transparent,
      ),
      child: Text(
        attached ? '✓ $attachedLabel' : emptyLabel,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: attached ? AppColors.mossDark : AppColors.inkSoft,
        ),
      ),
    );
  }

  void _confirmDelete(Quote q) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete quote?'),
        content: const Text('This will remove the quote permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              deleteQuoteById(q.id);
              Navigator.of(dialogContext).pop();
              _refresh();
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  List<Quote> get _filteredQuotes {
    return quotes.where((q) {
      if (_search.isNotEmpty && !q.text.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      if (_filterCatId != null && !q.cats.contains(_filterCatId)) return false;
      if (_filterStatus != null && q.status != _filterStatus) return false;
      return true;
    }).toList();
  }

  String _catNames(List<int> ids) {
    if (ids.isEmpty) return '—';
    return ids
        .map((id) => categories.firstWhere((c) => c.id == id, orElse: () => categories.first).name)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredQuotes;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quotes', style: TextStyle(fontSize: 22, fontFamily: 'serif')),
              ElevatedButton(
                onPressed: () => _openQuoteModal(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.moss,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text('+ Add quote'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search quote text…',
              prefixIcon: const Icon(Icons.search, size: 18),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.line),
              ),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  value: _filterCatId,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('All categories')),
                    ...categories.map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))),
                  ],
                  onChanged: (v) => setState(() => _filterCatId = v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  value: _filterStatus,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text('All statuses')),
                    DropdownMenuItem<String?>(value: 'Published', child: Text('Published')),
                    DropdownMenuItem<String?>(value: 'Draft', child: Text('Draft')),
                  ],
                  onChanged: (v) => setState(() => _filterStatus = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: filtered.isEmpty
                ? const Center(
              child: Text('No quotes match.', style: TextStyle(color: AppColors.inkSoft)),
            )
                : ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final q = filtered[index];
                final author = authors.firstWhere((a) => a.id == q.authorId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              q.text.length > 90 ? '${q.text.substring(0, 90)}…' : q.text,
                              style: const TextStyle(fontSize: 13, fontFamily: 'serif'),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: q.status == 'Published' ? AppColors.mossPale : const Color(0xFFF1E6C8),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              q.status,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: q.status == 'Published' ? AppColors.mossDark : const Color(0xFF7A5D0E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '— ${author.name} · ${_catNames(q.cats)}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (q.img) const Icon(Icons.image_outlined, size: 14, color: AppColors.inkSoft),
                          if (q.img) const SizedBox(width: 6),
                          if (q.hasAudio) const Icon(Icons.volume_up_outlined, size: 14, color: AppColors.inkSoft),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkSoft),
                            onPressed: () => _openQuoteModal(existing: q),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.inkSoft),
                            onPressed: () => _confirmDelete(q),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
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