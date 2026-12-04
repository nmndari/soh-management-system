import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/resident_profile.dart';
import '../services/resident_profile_service.dart';
import '../theme/app_theme.dart';
import '../validators/email_validator.dart';

class ResidentProfileScreen extends StatefulWidget {
  const ResidentProfileScreen({
    required this.profileService,
    this.authMethod,
    this.unavailableMessage,
    super.key,
  });

  final ResidentProfileRepository profileService;
  final String? authMethod;
  final String? unavailableMessage;

  @override
  State<ResidentProfileScreen> createState() => _ResidentProfileScreenState();
}

class _ResidentProfileScreenState extends State<ResidentProfileScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  ResidentProfile? _profile;
  ResidentCommunityInfo? _community;
  String? _profileError;
  String? _communityError;
  String? _saveError;
  bool _profileLoading = true;
  bool _communityLoading = true;
  bool _editingEmail = false;
  bool _savingEmail = false;
  bool _emailSaved = false;

  @override
  void initState() {
    super.initState();
    if (widget.unavailableMessage == null) {
      _loadProfile();
      _loadCommunityInfo();
    } else {
      _profileLoading = false;
      _communityLoading = false;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _profileLoading = true;
      _profileError = null;
    });
    try {
      final profile = await widget.profileService.getMe();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _emailController.text = profile.email ?? '';
        _profileLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _profileError = _errorMessage(error);
        _profileLoading = false;
      });
    }
  }

  Future<void> _loadCommunityInfo() async {
    setState(() {
      _communityLoading = true;
      _communityError = null;
    });
    try {
      final community = await widget.profileService.getCommunityInfo();
      if (!mounted) return;
      setState(() {
        _community = community;
        _communityLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _communityError = _errorMessage(error);
        _communityLoading = false;
      });
    }
  }

  String _errorMessage(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  bool get _hasProfileData {
    final profile = _profile;
    if (profile == null) return false;
    return profile.id != null ||
        profile.lastName.trim().isNotEmpty ||
        profile.phone.trim().isNotEmpty ||
        profile.entrance > 0 ||
        profile.apartment.trim().isNotEmpty;
  }

  void _startEmailEdit() {
    _emailController.text = _profile?.email ?? '';
    setState(() {
      _editingEmail = true;
      _saveError = null;
      _emailSaved = false;
    });
  }

  void _cancelEmailEdit() {
    _emailController.text = _profile?.email ?? '';
    setState(() {
      _editingEmail = false;
      _saveError = null;
    });
  }

  Future<void> _saveEmail() async {
    if (_savingEmail || !(_emailFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _savingEmail = true;
      _saveError = null;
      _emailSaved = false;
    });

    try {
      final updated = await widget.profileService.updateEmail(
        _emailController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _profile = updated;
        _emailController.text = updated.email ?? '';
        _editingEmail = false;
        _savingEmail = false;
        _emailSaved = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saveError = _errorMessage(error);
        _savingEmail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Миний профайл')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (widget.unavailableMessage != null) {
      return _PageMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Профайл демо горимд боломжгүй',
        message: widget.unavailableMessage!,
      );
    }
    if (_profileLoading && _profile == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandBlue),
      );
    }
    if (_profileError != null && _profile == null) {
      return _PageMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Профайл ачаалж чадсангүй',
        message: _profileError!,
        actionLabel: 'Дахин оролдох',
        onAction: _loadProfile,
      );
    }
    if (!_hasProfileData) {
      return const _PageMessage(
        icon: Icons.person_outline_rounded,
        title: 'Профайлын мэдээлэл алга',
        message: 'Таны бүртгэлийн мэдээлэл олдсонгүй.',
      );
    }

    final profile = _profile!;
    final residentName =
        profile.displayName.isEmpty ? 'Оршин суугч' : profile.displayName;

    return RefreshIndicator(
      color: AppColors.brandBlue,
      onRefresh: () async {
        await Future.wait([_loadProfile(), _loadCommunityInfo()]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
        children: [
          _ProfileHeader(
            name: residentName,
            entrance: profile.entrance,
            apartment: profile.apartment,
            isActive: profile.isActive,
          ),
          const SizedBox(height: 16),
          if (_profileError != null) ...[
            _InlineMessage(
              message: _profileError!,
              isError: true,
              actionLabel: 'Дахин ачаалах',
              onAction: _loadProfile,
            ),
            const SizedBox(height: 14),
          ],
          _ProfileSection(
            title: 'Хувийн мэдээлэл',
            icon: Icons.person_outline_rounded,
            children: [
              _InfoRow(label: 'Овог', value: profile.lastName),
              _InfoRow(label: 'Нэр', value: profile.firstName),
              _InfoRow(label: 'Утасны дугаар', value: profile.phone),
              _emailRow(),
            ],
          ),
          const SizedBox(height: 14),
          _ProfileSection(
            title: 'Оршин суугаа хаяг',
            icon: Icons.apartment_rounded,
            children: [
              _InfoRow(
                label: 'Орц',
                value: profile.entrance > 0 ? '${profile.entrance}-р орц' : '',
              ),
              _InfoRow(
                label: 'Давхар',
                value: profile.floor == null ? '' : '${profile.floor}-р давхар',
              ),
              _InfoRow(
                label: 'Тоот',
                value:
                    profile.apartment.isEmpty
                        ? ''
                        : '${profile.apartment}-р тоот',
              ),
            ],
          ),
          const SizedBox(height: 14),
          _communitySection(),
          if (profile.createdAt != null ||
              profile.isActive != null ||
              (widget.authMethod?.trim().isNotEmpty ?? false)) ...[
            const SizedBox(height: 14),
            _accountSection(profile),
          ],
        ],
      ),
    );
  }

  Widget _emailRow() {
    if (!_editingEmail) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow(
            label: 'И-мэйл хаяг',
            value: _profile?.email ?? '',
            trailing: IconButton(
              tooltip: 'И-мэйл засах',
              onPressed: _startEmailEdit,
              icon: const Icon(Icons.edit_outlined, size: 19),
              color: AppColors.brandBlue,
            ),
          ),
          if (_emailSaved)
            const _InlineMessage(
              message: 'И-мэйл хаяг амжилттай шинэчлэгдлээ.',
              isError: false,
            ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 14),
      child: Form(
        key: _emailFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'И-мэйл хаяг',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 7),
            TextFormField(
              key: const ValueKey('resident-email-field'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              maxLength: 150,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              decoration: const InputDecoration(
                hintText: 'И-мэйл хаягаа оруулна уу',
                prefixIcon: Icon(Icons.mail_outline_rounded),
                counterText: '',
              ),
              validator: (value) => validateOptionalEmail(value ?? ''),
              onFieldSubmitted: (_) => _saveEmail(),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: 2),
              Text(
                _saveError!,
                style: const TextStyle(color: AppColors.red, fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _savingEmail ? null : _cancelEmailEdit,
                    child: const Text('Болих'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _savingEmail ? null : _saveEmail,
                    icon:
                        _savingEmail
                            ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Icon(Icons.check_rounded, size: 18),
                    label: Text(_savingEmail ? 'Хадгалж байна' : 'Хадгалах'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _communitySection() {
    final community = _community;
    return _ProfileSection(
      title: 'СӨХ-ийн мэдээлэл',
      icon: Icons.domain_outlined,
      children: [
        if (_communityLoading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_communityError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
            child: _InlineMessage(
              message: _communityError!,
              isError: true,
              actionLabel: 'Дахин оролдох',
              onAction: _loadCommunityInfo,
            ),
          )
        else if (community == null || !community.hasInformation)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Text(
              'СӨХ-ийн мэдээлэл бүртгэгдээгүй байна.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          )
        else ...[
          _InfoRow(label: 'Нэр', value: community.name),
          _InfoRow(label: 'Хаяг', value: community.address),
        ],
      ],
    );
  }

  Widget _accountSection(ResidentProfile profile) {
    return _ProfileSection(
      title: 'Бүртгэлийн мэдээлэл',
      icon: Icons.verified_user_outlined,
      children: [
        if (profile.createdAt != null)
          _InfoRow(
            label: 'Бүртгүүлсэн огноо',
            value: _formatDate(profile.createdAt!),
          ),
        if (profile.isActive != null)
          _InfoRow(
            label: 'Бүртгэлийн төлөв',
            value: profile.isActive! ? 'Идэвхтэй' : 'Идэвхгүй',
          ),
        if (widget.authMethod?.trim().isNotEmpty ?? false)
          _InfoRow(label: 'Нэвтрэх арга', value: widget.authMethod!),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    return '$day.$month.${localDate.year}';
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.entrance,
    required this.apartment,
    required this.isActive,
  });

  final String name;
  final int entrance;
  final String apartment;
  final bool? isActive;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);
    final residence = [
      if (entrance > 0) '$entrance-р орц',
      if (apartment.isNotEmpty) '$apartment-р тоот',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: Colors.white.withValues(alpha: .15),
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (residence.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    residence,
                    style: const TextStyle(
                      color: Color(0xFFD9E2EF),
                      fontSize: 12,
                    ),
                  ),
                ],
                if (isActive != null) ...[
                  const SizedBox(height: 9),
                  _StatusBadge(isActive: isActive!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.take(2).map((part) => part.characters.first).join();
    return initials.isEmpty ? 'О' : initials.toUpperCase();
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.green : AppColors.red;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        child: Text(
          isActive ? 'Идэвхтэй' : 'Идэвхгүй',
          style: TextStyle(
            color: isActive ? const Color(0xFFB8F2D3) : const Color(0xFFFFC4C7),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 11),
            child: Row(
              children: [
                Icon(icon, color: AppColors.brandBlue, size: 19),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  value.trim().isEmpty ? 'Мэдээлэл бүртгэгдээгүй' : value,
                  style: TextStyle(
                    color:
                        value.trim().isEmpty ? AppColors.muted : AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _PageMessage extends StatelessWidget {
  const _PageMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.message,
    required this.isError,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.red : AppColors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: color,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: color, fontSize: 12)),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
