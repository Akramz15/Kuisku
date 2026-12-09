import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/score_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/local_db_service.dart';
import '../../widgets/apple_card.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _showEditNameDialog(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final controller = TextEditingController(
      text: auth.user?.displayName ?? '',
    );
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Nama Tampilan'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            validator: Validators.validateName,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      final ok = await auth.updateDisplayName(controller.text);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'Nama profil diperbarui.' : 'Gagal memperbarui nama.',
          ),
        ),
      );
    }
    controller.dispose();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari KuisKu?'),
        content: const Text(
          'Anda dapat masuk kembali kapan saja dengan email dan kata sandi Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error(Theme.of(context).brightness),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final navigator = Navigator.of(context);
    final auth = context.read<AuthProvider>();
    final decks = context.read<DeckProvider>();
    final history = context.read<HistoryProvider>();

    await auth.logout();
    decks.clearMemory();
    history.clearMemory();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final decks = context.watch<DeckProvider>();
    final user = auth.user;
    final primary = AppColors.primary(brightness);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(hPadding),
          children: [
            AppleCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primary, AppColors.secondary(brightness)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      user?.initials ?? 'K',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Pengguna KuisKu',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah Nama',
                    onPressed: () => _showEditNameDialog(context),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _GroupLabel('Tampilan'),
            const SizedBox(height: AppSpacing.sm),
            AppleCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mode Tema',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Sistem'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Terang'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Gelap'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (values) {
                      settings.setThemeMode(values.first);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _GroupLabel('Preferensi Belajar & Kuis'),
            const SizedBox(height: AppSpacing.sm),
            AppleCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: _SettingsIcon(
                      icon: Icons.format_list_numbered_rounded,
                      color: primary,
                    ),
                    title: const Text('Jumlah Soal Default'),
                    trailing: DropdownButton<int>(
                      value: settings.defaultQuizAmount,
                      underline: const SizedBox.shrink(),
                      items: AppStrings.quizAmountOptions
                          .map(
                            (val) => DropdownMenuItem(
                              value: val,
                              child: Text('$val soal'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) settings.setDefaultQuizAmount(val);
                      },
                    ),
                  ),
                  const Divider(indent: 62),
                  ListTile(
                    leading: _SettingsIcon(
                      icon: Icons.speed_rounded,
                      color: AppColors.warning(brightness),
                    ),
                    title: const Text('Kesulitan Trivia Default'),
                    trailing: DropdownButton<String>(
                      value: settings.defaultDifficulty,
                      underline: const SizedBox.shrink(),
                      items: AppStrings.difficultyOptions
                          .map(
                            (val) => DropdownMenuItem(
                              value: val,
                              child: Text(ScoreHelper.difficultyLabel(val)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) settings.setDefaultDifficulty(val);
                      },
                    ),
                  ),
                  const Divider(indent: 62),
                  SwitchListTile.adaptive(
                    secondary: _SettingsIcon(
                      icon: Icons.translate_rounded,
                      color: primary,
                    ),
                    title: const Text('Terjemahkan Soal Trivia'),
                    subtitle: const Text(
                      'Tampilkan soal Bank Soal dalam Bahasa Indonesia',
                    ),
                    value: settings.translateTriviaToIndonesian,
                    onChanged: settings.setTranslateTriviaToIndonesian,
                  ),
                  const Divider(indent: 62),
                  SwitchListTile.adaptive(
                    secondary: _SettingsIcon(
                      icon: Icons.timer_outlined,
                      color: AppColors.info(brightness),
                    ),
                    title: const Text('Timer Kuis'),
                    subtitle: const Text(
                      'Tampilkan penghitung waktu saat kuis',
                    ),
                    value: settings.enableQuizTimer,
                    onChanged: settings.setEnableQuizTimer,
                  ),
                  const Divider(indent: 62),
                  SwitchListTile.adaptive(
                    secondary: _SettingsIcon(
                      icon: Icons.shuffle_rounded,
                      color: AppColors.secondary(brightness),
                    ),
                    title: const Text('Acak Kartu Otomatis'),
                    subtitle: const Text(
                      'Acak urutan saat mulai belajar kartu',
                    ),
                    value: settings.autoShuffleCards,
                    onChanged: settings.setAutoShuffleCards,
                  ),
                  const Divider(indent: 62),
                  SwitchListTile.adaptive(
                    secondary: _SettingsIcon(
                      icon: Icons.vibration_rounded,
                      color: AppColors.success(brightness),
                    ),
                    title: const Text('Umpan Balik Haptic'),
                    subtitle: const Text('Getaran lembut saat membalik kartu'),
                    value: settings.enableHaptics,
                    onChanged: settings.setEnableHaptics,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _GroupLabel('Data & Sinkronisasi'),
            const SizedBox(height: AppSpacing.sm),
            AppleCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: _SettingsIcon(
                      icon: Icons.cloud_done_outlined,
                      color: auth.isCloudConnected
                          ? AppColors.success(brightness)
                          : AppColors.info(brightness),
                    ),
                    title: Text(
                      auth.isCloudConnected
                          ? 'Cloud Firestore Terhubung'
                          : 'Penyimpanan Lokal SQLite Aktif',
                    ),
                    subtitle: Text(
                      settings.lastSyncedAt == null
                          ? 'Belum pernah disinkronkan ke cloud'
                          : 'Sinkron terakhir: ${DateFormatter.formatRelative(settings.lastSyncedAt!)}',
                    ),
                    trailing: decks.isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded),
                    onTap: () async {
                      final uid = user?.uid;
                      if (uid == null) return;
                      final messenger = ScaffoldMessenger.of(context);
                      final deckProvider = context.read<DeckProvider>();
                      final historyProvider = context.read<HistoryProvider>();
                      final okDeck = await deckProvider.syncWithCloud(uid);
                      final okHist = await historyProvider.syncWithCloud(uid);
                      if (okDeck || okHist) {
                        await settings.markSyncedNow();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Sinkronisasi cloud selesai.'),
                          ),
                        );
                      } else {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              auth.isCloudConnected
                                  ? 'Tidak dapat menyinkronkan saat ini.'
                                  : 'Cloud Firebase belum dihubungkan. Data tersimpan aman di SQLite.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(indent: 62),
                  ListTile(
                    leading: _SettingsIcon(
                      icon: Icons.cleaning_services_outlined,
                      color: AppColors.warning(brightness),
                    ),
                    title: const Text('Bersihkan Cache Kategori Trivia'),
                    subtitle: const Text(
                      'Muat ulang daftar kategori terbaru dari REST API',
                    ),
                    onTap: () async {
                      await context.read<LocalDbService>().clearTriviaCache();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Cache kategori trivia dibersihkan.'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppleCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: _SettingsIcon(
                  icon: Icons.logout_rounded,
                  color: AppColors.error(brightness),
                ),
                title: Text(
                  'Keluar Akun',
                  style: TextStyle(
                    color: AppColors.error(brightness),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _confirmLogout(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Text(
                '${AppStrings.appName} v1.0.0 • TIN6145',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textTertiary(brightness)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          letterSpacing: 0.7,
          color: AppColors.textSecondary(brightness),
        ),
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
