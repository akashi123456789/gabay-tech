import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:logon/login/page/login_page.dart';
import 'package:logon/map/page/map_page.dart';
import 'package:logon/services/firebase_service.dart';
import 'package:logon/settings/page/settings_page.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class _VolumeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool enabled;

  const _VolumeChip({
    required this.label,
    required this.isSelected,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isSelected
        ? Colors.white
        : (isDark ? const Color(0xFFB8D6C8) : const Color(0xFF2F5E4E));
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0B5D3B) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Georgia',
            ),
          ),
        ),
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _StateButton({
    required this.label,
    required this.isActive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveBg =
        isDark ? const Color(0xFF2F3B36) : const Color(0xFFDCE4DF);
    final inactiveText =
        isDark ? const Color(0xFFB8D6C8) : const Color(0xFF2F5E4E);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0B5D3B) : inactiveBg,
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : inactiveText,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: 'Georgia',
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? assetPath;
  final double iconSize;
  final double iconContainerWidth;
  final double iconContainerHeight;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    this.icon,
    this.assetPath,
    this.iconSize = 24,
    this.iconContainerWidth = 40,
    this.iconContainerHeight = 35,
    required this.isActive,
    required this.onTap,
  }) : assert(icon != null || assetPath != null);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = const Color(0xFF2B63E0);
    final inactiveCircle =
        isDark ? const Color(0xFF2B2F36) : const Color(0xFFE1E6ED);
    final inactiveIcon =
        isDark ? const Color(0xFFB8C0CD) : const Color(0xFF5E697A);
    final inactiveLabel =
        isDark ? const Color(0xFFB8C0CD) : const Color(0xFF4A5567);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 35,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? activeColor : inactiveCircle,
            ),
            child: assetPath != null
                ? Opacity(
                    opacity: isActive ? 1 : 0.78,
                    child: Image.asset(
                      assetPath!,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        icon ?? Icons.circle_outlined,
                        color: isActive ? Colors.white : inactiveIcon,
                        size: 24,
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    color: isActive ? Colors.white : inactiveIcon,
                    size: 24,
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isActive ? activeColor : inactiveLabel,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Georgia',
            ),
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _firebaseService = FirebaseService();
  GoogleMapController? _mapController;
  LatLng _currentLocation = const LatLng(14.5995, 120.9842); // Default: Manila
  int _bottomSelectedIndex = 2;
  bool _audioEnabled = false;
  bool _motorEnabled = true;
  bool _ultrasonicEnabled = true;
  String _volume = 'medium';
  String _language = 'tagalog';
  String _usageLocation = 'outdoors';
  String _vibrationIntensity = 'medium';
  bool _voiceSaving = false;
  bool _vibrationSaving = false;
  bool _ultrasonicSaving = false;
  String _displayName = 'User';
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _loadGPSData();
    _loadCaneControl();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final profiling = await _firebaseService.getProfilingData();
      if (!mounted) return;
      setState(() {
        final profilingName = (profiling?['name'] ?? '').toString().trim();
        final authName = (user?.displayName ?? '').trim();
        _displayName = profilingName.isNotEmpty
            ? profilingName
            : (authName.isNotEmpty ? authName : 'User');
        final profilingPhoto = (profiling?['photoUrl'] ?? '').toString().trim();
        final authPhoto = user?.photoURL;
        if (profilingPhoto.isNotEmpty) {
          _photoUrl = profilingPhoto;
        } else if (authPhoto != null && authPhoto.trim().isNotEmpty) {
          _photoUrl = authPhoto.trim();
        } else {
          _photoUrl = null;
        }
      });
    } catch (_) {}
  }

  Future<void> _loadGPSData() async {
    try {
      final data = await _firebaseService.getGPSData();
      if (data != null && data['latitude'] != null && data['longitude'] != null) {
        if (mounted) {
          setState(() {
            _currentLocation = LatLng(
              (data['latitude'] as num).toDouble(),
              (data['longitude'] as num).toDouble(),
            );
          });
          _updateCameraPosition();
        }
      }
    } catch (e) {
      // Handle error silently for UI-only update
    }
  }

  void _updateCameraPosition() {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLocation, 15),
    );
  }

  Future<void> _loadCaneControl() async {
    try {
      final data = await _firebaseService.getUserCaneControl();
      if (data == null || !mounted) return;
      setState(() {
        _audioEnabled = (data['audioEnabled'] as bool?) ?? _audioEnabled;
        _motorEnabled = (data['motorEnabled'] as bool?) ?? _motorEnabled;
        _ultrasonicEnabled =
            (data['ultrasonicEnabled'] as bool?) ?? _ultrasonicEnabled;
        final vol = (data['volume'] as String?)?.toLowerCase();
        if (vol == 'low' || vol == 'medium' || vol == 'high') _volume = vol!;
        final lang = (data['language'] as String?)?.toLowerCase();
        if (lang == 'tagalog' || lang == 'english' || lang == 'none') {
          _language = lang!;
        }
        final loc = (data['usageLocation'] as String?)?.toLowerCase();
        if (loc == 'indoors' || loc == 'outdoors') _usageLocation = loc!;
        final vib = (data['vibrationIntensity'] as String?)?.toLowerCase();
        if (vib == 'low' || vib == 'medium' || vib == 'high') {
          _vibrationIntensity = vib!;
        }
      });
    } catch (_) {}
  }

  Future<void> _saveCaneControl({
    bool? audioEnabled,
    String? volume,
    bool? motorEnabled,
    String? language,
    bool? ultrasonicEnabled,
  }) async {
    final nextAudio = audioEnabled ?? _audioEnabled;
    final nextVolume = volume ?? _volume;
    final nextMotor = motorEnabled ?? _motorEnabled;
    final nextLanguage = language ?? _language;
    final nextUltrasonic = ultrasonicEnabled ?? _ultrasonicEnabled;
    await _firebaseService.saveUserCaneControlAndMirror(
      motorEnabled: nextMotor,
      ultrasonicEnabled: nextUltrasonic,
      audioEnabled: nextAudio,
      language: nextLanguage,
      usageLocation: _usageLocation,
      vibrationIntensity: _vibrationIntensity,
      volume: nextVolume,
      restartRequested: false,
    );
    if (!mounted) return;
    setState(() {
      _audioEnabled = nextAudio;
      _volume = nextVolume;
      _motorEnabled = nextMotor;
      _language = nextLanguage;
      _ultrasonicEnabled = nextUltrasonic;
    });
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error signing out. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _manageEmergencyContacts() async {
    final rootContext = context;
    final isDark = Theme.of(rootContext).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final sheetText = isDark ? Colors.white : const Color(0xFF1B1B1B);
    final sheetSubtext = isDark ? Colors.white70 : Colors.black54;
    final fieldBorder = isDark ? Colors.white24 : const Color(0x330B5D3B);
    final accent = isDark ? Colors.greenAccent : const Color(0xFF0B5D3B);
    final existing = await _firebaseService.getEmergencyContactEmails();
    final controllers = List<TextEditingController>.generate(
      existing.isEmpty ? 1 : existing.length,
      (i) => TextEditingController(text: existing.isEmpty ? '' : existing[i]),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency contact emails',
                    style: TextStyle(
                      color: sheetText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(controllers.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controllers[index],
                              keyboardType: TextInputType.emailAddress,
                              style: TextStyle(color: sheetText),
                              decoration: InputDecoration(
                                labelText: 'Email ${index + 1}',
                                labelStyle: TextStyle(color: sheetSubtext),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: fieldBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: accent),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              if (controllers.length == 1) {
                                controllers.first.clear();
                              } else {
                                controllers.removeAt(index);
                              }
                              setModalState(() {});
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (controllers.length < 3)
                    TextButton.icon(
                      onPressed: () {
                        controllers.add(TextEditingController());
                        setModalState(() {});
                      },
                      icon: Icon(Icons.add, color: accent),
                      label: Text(
                        'Add another email',
                        style: TextStyle(color: accent),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final emails = controllers
                            .map((c) => c.text.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                        try {
                          await _firebaseService.saveEmergencyContactEmails(emails);
                          if (!mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            const SnackBar(
                              content: Text('Emergency contacts saved'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            SnackBar(
                              content: Text('Save failed: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    for (final c in controllers) {
      c.dispose();
    }
  }

  Future<void> _manageLanguage() async {
    String selected = _language;
    final rootContext = context;
    final isDark = Theme.of(rootContext).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final sheetText = isDark ? Colors.white : const Color(0xFF1B1B1B);
    final sheetSubtext = isDark ? Colors.white70 : Colors.black54;
    final accent = isDark ? Colors.greenAccent : const Color(0xFF0B5D3B);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: sheetBg,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Language',
                    style: TextStyle(
                      color: sheetText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  RadioListTile<String>(
                    value: 'tagalog',
                    groupValue: selected,
                    activeColor: accent,
                    title: Text(
                      'TAGALOG',
                      style: TextStyle(color: sheetText),
                    ),
                    onChanged: (v) => setModalState(() => selected = v ?? selected),
                  ),
                  RadioListTile<String>(
                    value: 'english',
                    groupValue: selected,
                    activeColor: accent,
                    title: Text(
                      'ENGLISH',
                      style: TextStyle(color: sheetText),
                    ),
                    onChanged: (v) => setModalState(() => selected = v ?? selected),
                  ),
                  RadioListTile<String>(
                    value: 'none',
                    groupValue: selected,
                    activeColor: accent,
                    title: Text(
                      'NONE',
                      style: TextStyle(color: sheetText),
                    ),
                    subtitle: Text(
                      'No audio prompts',
                      style: TextStyle(color: sheetSubtext),
                    ),
                    onChanged: (v) => setModalState(() => selected = v ?? selected),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await _saveCaneControl(language: selected);
                          if (!mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            const SnackBar(
                              content: Text('Language saved'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            SnackBar(
                              content: Text('Save failed: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _manageGpsSender() async {
    final rootContext = context;
    final isDark = Theme.of(rootContext).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    final sheetText = isDark ? Colors.white : const Color(0xFF1B1B1B);
    final sheetSubtext = isDark ? Colors.white70 : Colors.black54;
    final existing = await _firebaseService.getGpsEmailSenderCredentials();
    final gmailController = TextEditingController(
      text: existing?['gmail'] ?? '',
    );
    final pwController = TextEditingController(
      text: existing?['appPassword'] ?? '',
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GPS alert sender account',
                style: TextStyle(
                  color: sheetText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gmailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                enableSuggestions: false,
                style: TextStyle(color: sheetText),
                decoration: InputDecoration(
                  labelText: 'Sender Gmail',
                  labelStyle: TextStyle(color: sheetSubtext),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pwController,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                style: TextStyle(color: sheetText),
                decoration: InputDecoration(
                  labelText: 'Gmail App Password',
                  labelStyle: TextStyle(color: sheetSubtext),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          await _firebaseService.clearGpsEmailSenderCredentials();
                          if (!mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            const SnackBar(content: Text('Sender cleared')),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            SnackBar(
                              content: Text('Clear failed: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await _firebaseService.saveGpsEmailSenderCredentials(
                            gmail: gmailController.text.trim(),
                            appPassword: pwController.text.trim(),
                          );
                          if (!mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            const SnackBar(
                              content: Text('Sender saved'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            SnackBar(
                              content: Text('Save failed: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    gmailController.dispose();
    pwController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0B5D3B);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF121212) : const Color(0xFFF3F8F5);
    final surfaceBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final cardBg = isDark ? const Color(0xFF2B3038) : Colors.white;
    final softBg = isDark ? const Color(0xFF3A4452) : const Color(0xFFE7F3ED);
    final primaryText = isDark ? Colors.white : Colors.black87;
    final secondaryText =
        isDark ? const Color(0xFFB0B0B0) : const Color(0xFF476555);
    final dividerColor =
        isDark ? const Color(0xFF343434) : const Color(0xFFE3E7EC);
    final cardBorder = isDark ? const Color(0xFF3D4653) : dividerColor;
    final activeStatusColor =
        isDark ? const Color(0xFF5EE1A2) : darkGreen;
    final innerPanelBg =
        isDark ? const Color(0xFF1C2220) : const Color(0xFFF8FCFA);
    final innerPanelBorder =
        isDark ? const Color(0xFF2F3B36) : const Color(0xFFDCE4DF);
    final menuIconColor = isDark ? Colors.white70 : const Color(0xFF0B5D3B);
    final volumeLabel = _volume.toLowerCase() == 'high'
        ? 'High'
        : _volume.toLowerCase() == 'low'
            ? 'Low'
            : 'Medium';
    return Scaffold(
      backgroundColor: pageBg,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        decoration: BoxDecoration(
          color: surfaceBg,
          border: Border(top: BorderSide(color: dividerColor)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: _BottomNavItem(
                label: 'Emergency',
                assetPath: 'assets/images/CALL.png',
                icon: Icons.phone_outlined,
                isActive: _bottomSelectedIndex == 0,
                onTap: () {
                  setState(() => _bottomSelectedIndex = 0);
                  _manageEmergencyContacts();
                },
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                label: 'Language',
                assetPath: 'assets/images/MUNDO.png',
                icon: Icons.language,
                isActive: _bottomSelectedIndex == 1,
                onTap: () {
                  setState(() => _bottomSelectedIndex = 1);
                  _manageLanguage();
                },
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                label: 'GPS Sender',
                assetPath: 'assets/images/GG.png',
                iconSize: 55,
                iconContainerWidth: 60,
                iconContainerHeight: 55,
                isActive: _bottomSelectedIndex == 2,
                onTap: () {
                  setState(() => _bottomSelectedIndex = 2);
                  _manageGpsSender();
                },
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(color: pageBg),
            ),
            Positioned.fill(
              child: Container(color: Colors.transparent),
            ),
            Column(
              children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.menu, color: menuIconColor, size: 38),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFFF7FBF8),
                          surfaceTintColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(color: darkGreen.withOpacity(0.15)),
                          ),
                          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                          contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          title: const Text(
                            'Menu',
                            style: TextStyle(
                              color: darkGreen,
                              fontFamily: 'Georgia',
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Material(
                                color: const Color(0xFFEAF4EE),
                                borderRadius: BorderRadius.circular(18),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  leading: const Icon(Icons.settings, color: darkGreen),
                                  title: const Text(
                                    'Settings',
                                    style: TextStyle(
                                      color: darkGreen,
                                      fontFamily: 'Georgia',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const SettingsPage(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              Material(
                                color: const Color(0xFFFFF4F4),
                                borderRadius: BorderRadius.circular(18),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  leading: const Icon(Icons.logout, color: Color(0xFFB23A3A)),
                                  title: const Text(
                                    'Logout',
                                    style: TextStyle(
                                      color: Color(0xFF7A2E2E),
                                      fontFamily: 'Georgia',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    logout();
                                  },
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: darkGreen,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 2),
                    Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: Color(0xFFB8B8BB),
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: _photoUrl == null
                            ? const Icon(
                                Icons.person,
                                size: 58,
                                color: Colors.white,
                              )
                            : Image.network(
                                _photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    size: 58,
                                    color: Colors.white,
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _displayName,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Georgia',
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 5,
                      childAspectRatio: 0.98,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        InkWell(
                          onTap: () async {
                            try {
                              await _firebaseService.setOledMode('battery');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Battery set to OLED screen'),
                                    backgroundColor: Colors.green,
                                    
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: softBg,
                                  child: Image.asset(
                                    'assets/images/bat.png',
                                    width: 70,
                                    height: 65,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Battery',
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '67%',
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Current cane battery level',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 10.5, color: secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            try {
                              await _firebaseService.setOledMode('sensor');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Sensor distance set to OLED screen'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundColor: softBg,
                                      child: Image.asset(
                                        'assets/images/ultra.png',
                                        width: 70,
                                        height: 65,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'Ultrasonic toggle',
                                      enabled: !_ultrasonicSaving,
                                      color: isDark ? const Color(0xFF26303A) : Colors.white,
                                      icon: Icon(
                                        _ultrasonicEnabled
                                            ? Icons.toggle_on_rounded
                                            : Icons.toggle_off_rounded,
                                        color: _ultrasonicEnabled
                                            ? darkGreen
                                            : secondaryText,
                                        size: 35,
                                      ),
                                      onSelected: (value) async {
                                        final enable = value == 'on';
                                        setState(() => _ultrasonicSaving = true);
                                        try {
                                          await _saveCaneControl(
                                            ultrasonicEnabled: enable,
                                          );
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Ultrasonic ${enable ? 'enabled' : 'disabled'}',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        } catch (e) {
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text('Save failed: $e'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        } finally {
                                          if (mounted) {
                                            setState(() => _ultrasonicSaving = false);
                                          }
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'on',
                                          child: Text('ON'),
                                        ),
                                        PopupMenuItem(
                                          value: 'off',
                                          child: Text('OFF'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  _ultrasonicEnabled ? 'Status: ON' : 'Status: OFF',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _ultrasonicEnabled
                                        ? activeStatusColor
                                        : secondaryText,
                                  ),
                                ),
                                Text(
                                  'Ultrasonic Sensor',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '50 CM',
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Obstacle distance detection',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 10.5, color: secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MapPage()),
                            );
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: softBg,
                                  child: Image.asset(
                                    'assets/images/google-maps.png',
                                    width: 70,
                                    height: 70,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.location_on_outlined,
                                        color: darkGreen,
                                        size: 22,
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Google Maps',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                Spacer(),
                                Text(
                                  'Store user location',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 10.5, color: secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            try {
                              await _firebaseService.setOledMode('connections');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Satellite set to OLED screen'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: softBg,
                                  child: Image.asset(
                                    'assets/images/sat.png',
                                    width: 65,
                                    height: 65,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.satellite_alt_outlined,
                                        color: darkGreen,
                                        size: 22,
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Satellite',
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: primaryText),
                                ),
                                Spacer(),
                                Text(
                                  'Store location via satellite/GNSS',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Georgia', fontSize: 10.5, color: secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: dividerColor),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(18, 14, 18, 8),
                            child: Text(
                              'Alerts & Feedback Controls',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Georgia',
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: innerPanelBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: innerPanelBorder),
                                    ),
                                    child: Column(
                                      children: [
                                        Image.asset(
                                          'assets/images/VA.png',
                                          width: 150,
                                          height: 110,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.record_voice_over,
                                              color: darkGreen,
                                              size: 24,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Voice Assistant',
                                          style: TextStyle(
                                            color: primaryText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Georgia',
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: innerPanelBorder,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: _VolumeChip(
                                                  label: 'L',
                                                  isSelected: volumeLabel == 'Low',
                                                  enabled: _audioEnabled && !_voiceSaving,
                                                  onTap: () async {
                                                    setState(() => _voiceSaving = true);
                                                    try {
                                                      await _saveCaneControl(
                                                        audioEnabled: true,
                                                        volume: 'low',
                                                      );
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() => _voiceSaving = false);
                                                      }
                                                    }
                                                  },
                                                ),
                                              ),
                                              Expanded(
                                                child: _VolumeChip(
                                                  label: 'M',
                                                  isSelected: volumeLabel == 'Medium',
                                                  enabled: _audioEnabled && !_voiceSaving,
                                                  onTap: () async {
                                                    setState(() => _voiceSaving = true);
                                                    try {
                                                      await _saveCaneControl(
                                                        audioEnabled: true,
                                                        volume: 'medium',
                                                      );
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() => _voiceSaving = false);
                                                      }
                                                    }
                                                  },
                                                ),
                                              ),
                                              Expanded(
                                                child: _VolumeChip(
                                                  label: 'H',
                                                  isSelected: volumeLabel == 'High',
                                                  enabled: _audioEnabled && !_voiceSaving,
                                                  onTap: () async {
                                                    setState(() => _voiceSaving = true);
                                                    try {
                                                      await _saveCaneControl(
                                                        audioEnabled: true,
                                                        volume: 'high',
                                                      );
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() => _voiceSaving = false);
                                                      }
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _StateButton(
                                                label: 'Enable',
                                                isActive: _audioEnabled,
                                                onTap: _voiceSaving
                                                    ? null
                                                    : () async {
                                                        setState(() => _voiceSaving = true);
                                                        try {
                                                          await _saveCaneControl(audioEnabled: true);
                                                        } finally {
                                                          if (mounted) {
                                                            setState(() => _voiceSaving = false);
                                                          }
                                                        }
                                                      },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _StateButton(
                                                label: 'Disable',
                                                isActive: !_audioEnabled,
                                                onTap: _voiceSaving
                                                    ? null
                                                    : () async {
                                                        setState(() => _voiceSaving = true);
                                                        try {
                                                          await _saveCaneControl(audioEnabled: false);
                                                        } finally {
                                                          if (mounted) {
                                                            setState(() => _voiceSaving = false);
                                                          }
                                                        }
                                                      },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Voice alerts and guidance volume.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: secondaryText,
                                            fontSize: 10.5,
                                            fontFamily: 'Georgia',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: innerPanelBg,
                                      borderRadius: BorderRadius.all(Radius.circular(12)),
                                      border: Border.fromBorderSide(BorderSide(color: innerPanelBorder)),
                                    ),
                                    child: Column(
                                      children: [
                                        Image.asset(
                                          'assets/images/vibration.png',
                                          width: 150  ,
                                          height: 120,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.vibration_rounded,
                                              color: darkGreen,
                                              size: 24,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Vibration',
                                          style: TextStyle(
                                            color: primaryText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Georgia',
                                          ),
                                        ),
                                        SizedBox(height: 12),
                                        _StateButton(
                                          label: 'Enable',
                                          isActive: _motorEnabled,
                                          onTap: _vibrationSaving
                                              ? null
                                              : () async {
                                                  setState(() => _vibrationSaving = true);
                                                  try {
                                                    await _saveCaneControl(motorEnabled: true);
                                                  } finally {
                                                    if (mounted) {
                                                      setState(() => _vibrationSaving = false);
                                                    }
                                                  }
                                                },
                                        ),
                                        SizedBox(height: 8),
                                        _StateButton(
                                          label: 'Disable',
                                          isActive: !_motorEnabled,
                                          onTap: _vibrationSaving
                                              ? null
                                              : () async {
                                                  setState(() => _vibrationSaving = true);
                                                  try {
                                                    await _saveCaneControl(motorEnabled: false);
                                                  } finally {
                                                    if (mounted) {
                                                      setState(() => _vibrationSaving = false);
                                                    }
                                                  }
                                                },
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Haptic alert on obstacle detection',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: secondaryText,
                                            fontSize: 10.5,
                                            fontFamily: 'Georgia',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
              ],
            ),
            ],
        ),
      ),
    );
  }
}