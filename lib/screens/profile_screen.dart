import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {

  final _supabase = Supabase.instance.client;
  final _picker   = ImagePicker();

  Map<String, dynamic>? _profile;
  String? _avatarUrl;
  bool    _loading   = true;
  bool    _uploading = false;

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;

  // ── Colors ────────────────────────────────────────────────
  static const _tealDark    = Color(0xFF085041);
  static const _tealMid     = Color(0xFF0F6E56);
  static const _tealLight   = Color(0xFF5DCAA5);
  static const _tealPale    = Color(0xFFE1F5EE);
  static const _tealBorder  = Color(0xFF9FE1CB);
  static const _errorBg     = Color(0xFFFCEBEB);
  static const _errorBorder = Color(0xFFF7C1C1);
  static const _errorText   = Color(0xFFA32D2D);
  static const _errorDot    = Color(0xFFE24B4A);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _fetchProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Fetch profile ─────────────────────────────────────────
  Future<void> _fetchProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      String? url;
      if (data['avatar_url'] != null) {
        url = _supabase.storage
            .from('avatars')
            .getPublicUrl(data['avatar_url']);
      }
      setState(() { _profile = data; _avatarUrl = url; _loading = false; });
      _animController.forward(from: 0);
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  // ── Upload image ──────────────────────────────────────────
  Future<void> _uploadImage() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 2, bottom: 12),
                child: Text('CHOOSE PHOTO',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: _tealMid, letterSpacing: 0.8)),
              ),
              _sheetOption(ctx, icon: Icons.camera_alt_rounded,
                  label: 'Take a photo', sub: 'Use your camera',
                  source: ImageSource.camera),
              const SizedBox(height: 8),
              _sheetOption(ctx, icon: Icons.photo_library_rounded,
                  label: 'Choose from gallery', sub: 'Pick an existing photo',
                  source: ImageSource.gallery),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(
        source: source, imageQuality: 70, maxWidth: 600);
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final bytes    = await picked.readAsBytes();
      final fileExt  = picked.name.split('.').last;
      final fileName = '${user.id}/avatar.$fileExt';

      await _supabase.storage.from('avatars').uploadBinary(
        fileName, bytes,
        fileOptions: const FileOptions(upsert: true),
      );
      await _supabase.from('profiles')
          .update({'avatar_url': fileName}).eq('id', user.id);

      final publicUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);
      setState(() {
        _avatarUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Profile photo updated!'),
        backgroundColor: _tealMid, behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Upload failed: $e'),
        backgroundColor: _errorDot, behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  // ── Logout ────────────────────────────────────────────────
  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: _errorBg, shape: BoxShape.circle,
                  border: Border.all(color: _errorBorder, width: 1.5)),
              child: const Icon(Icons.logout_rounded, color: _errorDot, size: 24),
            ),
            const SizedBox(height: 14),
            const Text('Logout?', style: TextStyle(fontSize: 16,
                fontWeight: FontWeight.w600, color: _tealDark)),
            const SizedBox(height: 6),
            const Text('Are you sure you want to logout?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: _tealLight)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _tealBorder),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cancel',
                    style: TextStyle(color: _tealMid, fontSize: 14)),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _supabase.auth.signOut();
                  if (!mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/login', (r) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _errorDot, elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Logout', style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600,
                    fontSize: 14)),
              )),
            ]),
          ]),
        ),
      ),
    );
  }

  // ── Sheet option ──────────────────────────────────────────
  Widget _sheetOption(BuildContext ctx, {
    required IconData icon, required String label,
    required String sub, required ImageSource source,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pop(ctx, source),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: _tealPale,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _tealBorder, width: 0.5)),
        child: Row(children: [
          Container(width: 38, height: 38,
              decoration: BoxDecoration(color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _tealBorder)),
              child: Icon(icon, color: _tealMid, size: 18)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 14,
                fontWeight: FontWeight.w500, color: _tealDark)),
            Text(sub, style: const TextStyle(fontSize: 12, color: _tealLight)),
          ]),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: _tealLight, size: 18),
        ]),
      ),
    );
  }

  // ── Avatar ────────────────────────────────────────────────
  Widget _buildAvatar() {
    return Stack(alignment: Alignment.center, children: [
      Container(
        width: 92, height: 92,
        decoration: BoxDecoration(shape: BoxShape.circle, color: _tealMid,
            border: Border.all(color: _tealBorder, width: 3)),
        child: ClipOval(child: _uploading
            ? const Center(child: CircularProgressIndicator(
            color: Colors.white, strokeWidth: 2.5))
            : _avatarUrl != null
            ? Image.network(_avatarUrl!, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
                Icons.person_rounded, size: 46,
                color: Color(0xFFE1F5EE)))
            : const Icon(Icons.person_rounded, size: 46,
            color: Color(0xFFE1F5EE))),
      ),
      Positioned(bottom: 0, right: 0,
        child: GestureDetector(
          onTap: _uploading ? null : _uploadImage,
          child: Container(
            width: 30, height: 30,
            decoration: BoxDecoration(color: _tealMid, shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2)),
            child: const Icon(Icons.camera_alt_rounded,
                color: Colors.white, size: 15),
          ),
        ),
      ),
    ]);
  }

  // ── Info row ──────────────────────────────────────────────
  Widget _infoRow(IconData icon, String label, String value,
      {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(border: isLast ? null : const Border(
          bottom: BorderSide(color: Color(0xFFF0FBF7), width: 0.5))),
      child: Row(children: [
        Container(width: 32, height: 32,
            decoration: BoxDecoration(color: _tealPale,
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: _tealMid, size: 15)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11,
              color: _tealLight, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 14, color: _tealDark)),
        ]),
      ]),
    );
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user  = _supabase.auth.currentUser;
    final email = user?.email ?? 'N/A';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: _tealMid,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF9FE1CB), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('My profile', style: TextStyle(fontSize: 17,
              fontWeight: FontWeight.w600, color: Color(0xFFE1F5EE))),
          Text('Account details', style: TextStyle(fontSize: 11,
              color: Color(0xFF9FE1CB), height: 1.2)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded,
                color: Color(0xFF9FE1CB), size: 20),
            onPressed: () async {
              await Navigator.pushNamed(context, '/editProfile');
              _fetchProfile();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _tealMid))
          : FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 32),
          child: Column(children: [

            // Avatar card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _tealBorder, width: 0.5)),
              child: Column(children: [
                _buildAvatar(),
                const SizedBox(height: 14),
                Text(_profile?['name'] ?? 'No Name',
                    style: const TextStyle(fontSize: 19,
                        fontWeight: FontWeight.w600, color: _tealDark)),
                const SizedBox(height: 3),
                Text(email, style: const TextStyle(
                    fontSize: 13, color: _tealLight)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: _tealPale,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _tealBorder, width: 0.5)),
                  child: const Text('Active', style: TextStyle(
                      fontSize: 12, color: _tealMid,
                      fontWeight: FontWeight.w500)),
                ),
              ]),
            ),
            const SizedBox(height: 10),

            // Info card
            Container(
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _tealBorder, width: 0.5)),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: const BoxDecoration(border: Border(
                      bottom: BorderSide(
                          color: Color(0xFFF0FBF7), width: 0.5))),
                  child: Row(children: [
                    Container(width: 26, height: 26,
                        decoration: BoxDecoration(color: _tealPale,
                            borderRadius: BorderRadius.circular(7)),
                        child: const Icon(Icons.person_outline_rounded,
                            color: _tealMid, size: 14)),
                    const SizedBox(width: 8),
                    const Text('PERSONAL INFO', style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: _tealMid, letterSpacing: 0.7)),
                  ]),
                ),
                _infoRow(Icons.person_outline_rounded,
                    'Full name', _profile?['name'] ?? 'N/A'),
                _infoRow(Icons.mail_outline_rounded,
                    'Primary email', email),
                _infoRow(Icons.alternate_email_rounded,
                    'Secondary email',
                    _profile?['secondary_email'] ?? 'Not added'),
                _infoRow(Icons.phone_rounded, 'Phone',
                    _profile?['phone'] ?? 'Not added', isLast: true),
              ]),
            ),
            const SizedBox(height: 20),

            // Logout button
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: _errorBorder, width: 0.5),
                  backgroundColor: _errorBg,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.logout_rounded,
                          color: _errorText, size: 18),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(fontSize: 16,
                          fontWeight: FontWeight.w600, color: _errorText)),
                    ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}