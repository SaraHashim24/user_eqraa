import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/app_strings.dart';
import 'package:user_eqraa/core/app_theme.dart';
import 'package:user_eqraa/models/user_profile.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';
import 'package:user_eqraa/providers/app_settings_provider.dart';
import 'package:user_eqraa/providers/auth_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.onOpenHistory, this.onOpenFavorites});

  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenFavorites;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().refreshProfile();
    });
  }

  Future<void> _updateProfile(UserProfile user) async {
    final update = await showDialog<_ProfileUpdate>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );

    if (update == null || !mounted) return;
    try {
      await context.read<AuthProvider>().updateProfile(
        name: update.name,
        phone: update.phone,
        address: update.address,
        paymentInfo: update.paymentInfo,
      );
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message.toString());
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('logout')),
        content: Text(context.tr('logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('logout')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingPage()),
          (_) => false,
        );
      }
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeLanguage(String code) async {
    try {
      await context.read<AppSettingsProvider>().setLanguage(code);
    } on StateError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    } on ArgumentError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    }
  }

  Future<void> _changeTheme(bool enabled) async {
    try {
      await context.read<AppSettingsProvider>().setDarkMode(enabled);
    } on StateError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    } on ArgumentError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    }
  }

  Future<void> _changeReminders(bool enabled) async {
    try {
      await context.read<AppSettingsProvider>().setReturnReminders(enabled);
    } on StateError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    } on ArgumentError {
      if (mounted) _showMessage(context.tr('settings_failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name.substring(0, 1).toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name.isNotEmpty == true ? user!.name : '—',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              user?.phone ?? '',
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('edit'),
                    onPressed: user == null ? null : () => _updateProfile(user),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          if (auth.profileError != null) ...[
            const SizedBox(height: 8),
            Material(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(12),
              child: ListTile(
                leading: Icon(Icons.cloud_off_outlined, color: colors.error),
                title: Text(
                  auth.profileError!,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
                trailing: IconButton(
                  onPressed: auth.refreshProfile,
                  icon: Icon(Icons.refresh, color: colors.onErrorContainer),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _settingsCard(
            children: [
              _settingsTile(
                icon: Icons.history,
                title: context.tr('history'),
                onTap: widget.onOpenHistory,
              ),
              const Divider(indent: 56),
              _settingsTile(
                icon: Icons.favorite_border,
                title: context.tr('favorite_books'),
                onTap: widget.onOpenFavorites,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Consumer<AppSettingsProvider>(
            builder: (context, settings, _) => _settingsCard(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final label = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.translate, color: AppTheme.primary),
                          const SizedBox(width: 14),
                          Text(
                            context.tr('app_language'),
                            textAlign: TextAlign.start,
                          ),
                        ],
                      );
                      final selector = SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 'ar', label: Text('العربية')),
                          ButtonSegment(value: 'en', label: Text('English')),
                        ],
                        selected: {settings.locale.languageCode},
                        onSelectionChanged: (selection) {
                          _changeLanguage(selection.first);
                        },
                      );

                      if (constraints.maxWidth < 300) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: label,
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: selector,
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          const Icon(Icons.translate, color: AppTheme.primary),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              context.tr('app_language'),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          selector,
                        ],
                      );
                    },
                  ),
                ),
                const Divider(indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(context.tr('dark_theme')),
                  value: settings.isDarkMode,
                  onChanged: _changeTheme,
                ),
                const Divider(indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: Text(context.tr('return_reminders')),
                  value: settings.returnReminders,
                  onChanged: _changeReminders,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: auth.isLoading ? null : _logout,
              icon: const Icon(Icons.logout),
              label: Text(context.tr('logout')),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.35)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsCard({required List<Widget> children}) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _ProfileUpdate {
  const _ProfileUpdate({
    required this.name,
    required this.phone,
    required this.address,
    required this.paymentInfo,
  });

  final String name;
  final String phone;
  final String address;
  final String paymentInfo;
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user});

  final UserProfile user;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _paymentController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone);
    _addressController = TextEditingController(text: widget.user.address);
    _paymentController = TextEditingController(text: widget.user.paymentInfo);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('edit_profile')),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: context.tr('name')),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.tr('name_required')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+().\s-]')),
              ],
              decoration: InputDecoration(labelText: context.tr('phone')),
              validator: _validatePhone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: context.tr('address')),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.tr('address_required')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _paymentController,
              decoration: InputDecoration(
                labelText: context.tr('payment_info'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cancel')),
        ),
        FilledButton(onPressed: _save, child: Text(context.tr('save'))),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _ProfileUpdate(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        paymentInfo: _paymentController.text.trim(),
      ),
    );
  }

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return context.tr('phone_required');
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 ||
        digits.length > 15 ||
        !RegExp(r'^\+?[0-9][0-9().\s-]*$').hasMatch(phone)) {
      return context.tr('phone_invalid');
    }
    return null;
  }
}
