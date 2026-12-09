import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/flashcard_deck.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/primary_button.dart';

class DeckFormScreen extends StatefulWidget {
  const DeckFormScreen({super.key, this.existingDeck});

  final FlashcardDeck? existingDeck;

  @override
  State<DeckFormScreen> createState() => _DeckFormScreenState();
}

class _DeckFormScreenState extends State<DeckFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _selectedCategory;
  late String _selectedLevel;
  DateTime? _targetDate;
  late String _selectedColorHex;
  late String _selectedIconName;
  bool _isSaving = false;

  bool get _isEditing => widget.existingDeck != null;

  @override
  void initState() {
    super.initState();
    final deck = widget.existingDeck;
    _titleController = TextEditingController(text: deck?.title ?? '');
    _descriptionController = TextEditingController(
      text: deck?.description ?? '',
    );
    _selectedCategory =
        deck != null && AppStrings.deckCategories.contains(deck.category)
        ? deck.category
        : AppStrings.deckCategories.first;
    _selectedLevel = deck != null && AppStrings.deckLevels.contains(deck.level)
        ? deck.level
        : AppStrings.deckLevels.first;
    _targetDate = deck?.targetDate;
    _selectedColorHex = deck?.colorHex ?? AppColors.deckSwatches.first.hex;
    _selectedIconName = deck?.iconName ?? 'book';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final initial = _targetDate != null && _targetDate!.isAfter(now)
        ? _targetDate!
        : now.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3, 12, 31),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      final deckProvider = context.read<DeckProvider>();
      final FlashcardDeck saved;
      if (_isEditing) {
        saved = await deckProvider.updateDeck(
          existing: widget.existingDeck!,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory ?? AppStrings.deckCategories.first,
          level: _selectedLevel,
          targetDate: _targetDate,
          clearTargetDate: _targetDate == null,
          colorHex: _selectedColorHex,
          iconName: _selectedIconName,
        );
      } else {
        saved = await deckProvider.createDeck(
          userId: user.uid,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory ?? AppStrings.deckCategories.first,
          level: _selectedLevel,
          targetDate: _targetDate,
          colorHex: _selectedColorHex,
          iconName: _selectedIconName,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, DeckFormResult(deck: saved, isNew: !_isEditing));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final swatch = AppColors.swatchByHex(_selectedColorHex);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Set Kartu' : 'Buat Set Kartu'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.pagePadding(screenWidth)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppleCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        validator: (val) => Validators.validateRequired(
                          val,
                          fieldName: 'Judul set kartu',
                          minLength: 2,
                          maxLength: 80,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Judul Set Kartu',
                          hintText: 'Contoh: Struktur Data & Algoritma',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _descriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Singkat (Opsional)',
                          hintText:
                              'Catatan materi yang dipelajari pada set ini',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: AppStrings.deckCategories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategory = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Pilih kategori terlebih dahulu';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppleCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level Materi',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      RadioGroup<String>(
                        groupValue: _selectedLevel,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedLevel = value);
                          }
                        },
                        child: Column(
                          children: AppStrings.deckLevels
                              .map(
                                (level) => RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  title: Text(level),
                                  value: level,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Divider(),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: swatch.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.calendar_today_rounded,
                            size: 19,
                            color: swatch.color,
                          ),
                        ),
                        title: Text(
                          _targetDate == null
                              ? 'Target Tanggal Belajar (Opsional)'
                              : 'Target: ${DateFormatter.formatDate(_targetDate!)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          _targetDate == null
                              ? 'Pilih jadwal ujian atau target selesai'
                              : 'Ketuk untuk mengubah tanggal target',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: _targetDate != null
                            ? IconButton(
                                tooltip: 'Hapus Target',
                                onPressed: () {
                                  setState(() => _targetDate = null);
                                },
                                icon: const Icon(Icons.close_rounded, size: 19),
                              )
                            : Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textTertiary(brightness),
                              ),
                        onTap: _pickTargetDate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppleCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Warna Aksen',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: AppColors.deckSwatches.map((item) {
                          final isSelected = item.hex == _selectedColorHex;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedColorHex = item.hex);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.textPrimary(
                                          brightness,
                                        ),
                                        width: 2.8,
                                      )
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Ikon Set',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: AppColors.deckIcons.entries.map((entry) {
                          final isSelected = entry.key == _selectedIconName;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedIconName = entry.key);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? swatch.color.withValues(alpha: 0.16)
                                    : AppColors.secondarySurface(brightness),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? swatch.color
                                      : Colors.transparent,
                                  width: 1.6,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                color: isSelected
                                    ? swatch.color
                                    : AppColors.textSecondary(brightness),
                                size: 22,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: _isEditing ? 'Simpan Perubahan' : 'Buat Set Kartu',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
