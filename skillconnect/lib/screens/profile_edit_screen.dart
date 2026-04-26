import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../services/user_service.dart';
import '../utils/constants.dart';
import '../widgets/location_picker_field.dart';
import 'package:image_picker/image_picker.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});
  @override State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _svc = UserService();
  late final TextEditingController _name, _phone, _address;
  bool _saving = false;
  String? _error;
  double? _lat, _lng;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name    = TextEditingController(text: user?.fullName ?? '');
    _phone   = TextEditingController(text: user?.phone ?? '');
    _address = TextEditingController(text: user?.address ?? '');
  }

  @override void dispose() { _name.dispose(); _phone.dispose(); _address.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    setState(() { _saving = true; _error = null; });
    try {
      final data = <String, dynamic>{};
      if (_name.text.trim().isNotEmpty) data['full_name'] = _name.text.trim();
      if (_phone.text.trim().isNotEmpty) data['phone'] = _phone.text.trim();
      if (_address.text.trim().isNotEmpty) data['address'] = _address.text.trim();
      if (_lat != null) data['latitude'] = _lat;
      if (_lng != null) data['longitude'] = _lng;

      await _svc.updateProfile(token, data);
      // Refresh user in auth provider
      await context.read<AuthProvider>().tryAutoLogin();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated ✓'), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _uploadingImage = false;

  Future<void> _pickAndUploadImage() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile == null) return;

    setState(() {
      _uploadingImage = true;
      _error = null;
    });

    try {
      await _svc.uploadProfileImage(token, pickedFile.path);
      await context.read<AuthProvider>().tryAutoLogin();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated ✓'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() { _error = e.toString().replaceFirst('Exception: ', ''); });
      }
    } finally {
      if (mounted) {
        setState(() => _uploadingImage = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Profile'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            // Avatar
            Center(child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                debugPrint('Avatar tapped!');
                if (!_uploadingImage) _pickAndUploadImage();
              },
              child: Stack(children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  backgroundImage: user?.profileImageUrl != null
                      ? NetworkImage(user!.profileImageUrl!) : null,
                  child: user?.profileImageUrl == null
                      ? const Icon(Icons.person, size: 52, color: AppColors.primary) : null,
                ),
                if (_uploadingImage)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                  ),
                Positioned(bottom: 0, right: 0,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primary,
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    )),
              ]),
            )),
            const SizedBox(height: 8),
            Center(child: Text(user?.email ?? '',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14))),
            Center(child: Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Text(user?.role.toUpperCase() ?? '',
                  style: const TextStyle(color: AppColors.primary, fontSize: 12,
                      fontWeight: FontWeight.bold)),
            )),
            const SizedBox(height: 28),

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade700)),
              ),
              const SizedBox(height: 16),
            ],

            TextFormField(
              controller: _name,
              validator: (v) => (v == null || v.trim().length < 2) ? 'Min 2 characters' : null,
              decoration: const InputDecoration(labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined)),
            ),
            const SizedBox(height: 16),
            LocationPickerField(
              controller: _address,
              labelText: 'Address',
              maxLines: 2,
              prefixIcon: Icons.home_outlined,
              onLocationFetched: (lat, lng) {
                setState(() { _lat = lat; _lng = lng; });
              },
            ),
            const SizedBox(height: 16),

            // Language picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.language, color: AppColors.primary),
              title: const Text('App Language'),
              subtitle: Text(lang.locale.languageCode.toUpperCase()),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLangPicker(context),
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving…' : 'Save Changes'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                }
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Sign Out', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ]),
        ),
      ),
    );
  }

  void _showLangPicker(BuildContext context) {
    final langProvider = context.read<LanguageProvider>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: LanguageProvider.supportedLanguages.length,
            itemBuilder: (_, i) {
              final l = LanguageProvider.supportedLanguages[i];
              final selected = langProvider.locale.languageCode == l.code;
              return ListTile(
                leading: selected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : const Icon(Icons.circle_outlined),
                title: Text(l.nativeName),
                subtitle: Text(l.englishName),
                onTap: () { langProvider.setLocale(l.code); Navigator.pop(context); },
              );
            },
          ),
        ),
      ),
    );
  }
}