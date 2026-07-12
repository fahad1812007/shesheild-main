import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../services/user_service.dart';
import '../main.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _statusController;
  late TextEditingController _addressController;
  late TextEditingController _emergencyNoteController;
  
  // ✅ Dropdown/Selection Variables
  String _selectedBloodGroup = 'A+';
  String _selectedGender = 'Female';
  String _selectedCountryCode = '+92';
  DateTime? _selectedDateOfBirth;
  
  bool _isEditing = false;
  bool _isLoading = false;
  File? _selectedImage;
  String? _selectedAvatar;
  UserProfile _currentProfile = UserProfile();
  
  final ImagePicker _picker = ImagePicker();

  // ✅ Blood Groups List
  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  // ✅ Genders List
  final List<String> _genders = [
    'Female', 'Male', 'Other', 'Prefer not to say'
  ];

  // ✅ Country Codes List
  final List<Map<String, String>> _countryCodes = [
    {'code': '+92', 'flag': '🇵🇰', 'name': 'Pakistan'},
    {'code': '+91', 'flag': '🇮🇳', 'name': 'India'},
    {'code': '+1', 'flag': '🇺🇸', 'name': 'USA'},
    {'code': '+44', 'flag': '🇬🇧', 'name': 'UK'},
    {'code': '+61', 'flag': '🇦🇺', 'name': 'Australia'},
    {'code': '+971', 'flag': '🇦🇪', 'name': 'UAE'},
    {'code': '+966', 'flag': '🇸🇦', 'name': 'Saudi Arabia'},
    {'code': '+880', 'flag': '🇧🇩', 'name': 'Bangladesh'},
    {'code': '+86', 'flag': '🇨🇳', 'name': 'China'},
    {'code': '+81', 'flag': '🇯🇵', 'name': 'Japan'},
    {'code': '+49', 'flag': '🇩🇪', 'name': 'Germany'},
    {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
    {'code': '+55', 'flag': '🇧🇷', 'name': 'Brazil'},
    {'code': '+234', 'flag': '🇳🇬', 'name': 'Nigeria'},
  ];

  @override
  void initState() {
    super.initState();
    _currentProfile = ref.read(userProfileProvider);
    _initializeControllers();
    _initializeSelections();
    _requestPermissions();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: _currentProfile.name);
    _emailController = TextEditingController(text: _currentProfile.email);
    _phoneController = TextEditingController(text: _currentProfile.phone);
    _statusController = TextEditingController(text: _currentProfile.status);
    _addressController = TextEditingController(text: _currentProfile.address);
    _emergencyNoteController = TextEditingController(text: _currentProfile.emergencyNote);
    _selectedImage = _currentProfile.profileImageFile;
    _selectedAvatar = _currentProfile.avatar;
  }

  void _initializeSelections() {
    // Blood Group
    if (_currentProfile.bloodGroup.isNotEmpty) {
      _selectedBloodGroup = _currentProfile.bloodGroup;
    }
    
    // Gender
    if (_currentProfile.gender.isNotEmpty) {
      _selectedGender = _currentProfile.gender;
    }
    
    // Country Code (extract from phone if exists)
    if (_currentProfile.phone.isNotEmpty) {
      for (var code in _countryCodes) {
        if (_currentProfile.phone.startsWith(code['code']!)) {
          _selectedCountryCode = code['code']!;
          _phoneController.text = _currentProfile.phone.substring(code['code']!.length);
          break;
        }
      }
    }
    
    // Date of Birth
    if (_currentProfile.dateOfBirth.isNotEmpty) {
      try {
        _selectedDateOfBirth = DateFormat('dd/MM/yyyy').parse(_currentProfile.dateOfBirth);
      } catch (e) {
        _selectedDateOfBirth = null;
      }
    }
  }

  // ✅ WEB PERMISSION FIX
  Future<void> _requestPermissions() async {
    try {
      // ✅ Skip permissions on web
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        print('🌐 Web platform - permissions skipped');
        return;
      }

      final permissions = <Permission>[
        Permission.camera,
        Permission.photos,
      ];
      
      await permissions.request();
    } catch (e) {
      print('Permission error: $e');
    }
  }

  // ============================================================
  // 📸 IMAGE PICKER METHODS (WEB FIX)
  // ============================================================

  Future<void> _pickImageFromGallery() async {
    try {
      // ✅ Skip on web
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        _showSnackBar('Gallery picker not available on web', Colors.orange);
        return;
      }

      final status = await Permission.photos.request();
      if (!status.isGranted) {
        _showSnackBar('Gallery permission required', Colors.red);
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() => _selectedImage = File(image.path));
        _saveImageToProfile(File(image.path));
        _showSnackBar('📸 Profile photo updated!', const Color(0xFFFF4A73));
      }
    } catch (e) {
      print('Error picking image: $e');
      _showSnackBar('Error: ${e.toString()}', Colors.red);
    }
  }

  Future<void> _takePhotoFromCamera() async {
    try {
      // ✅ Skip on web
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        _showSnackBar('Camera not available on web', Colors.orange);
        return;
      }

      final status = await Permission.camera.request();
      if (!status.isGranted) {
        _showSnackBar('Camera permission required', Colors.red);
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() => _selectedImage = File(image.path));
        _saveImageToProfile(File(image.path));
        _showSnackBar('📸 Photo captured!', const Color(0xFFFF4A73));
      }
    } catch (e) {
      print('Error taking photo: $e');
      _showSnackBar('Error: ${e.toString()}', Colors.red);
    }
  }

  Future<void> _saveImageToProfile(File imageFile) async {
    final updatedProfile = _currentProfile.copyWith(
      profileImageFile: imageFile,
    );
    
    ref.read(userProfileProvider.notifier).state = updatedProfile;
    final userService = ref.read(userServiceProvider);
    await userService.saveUserProfile(updatedProfile);
  }

  // ============================================================
  // 📅 DATE PICKER
  // ============================================================

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Select Date of Birth',
      cancelText: 'Cancel',
      confirmText: 'OK',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF4A73),
              onPrimary: Colors.white,
              onSurface: Color(0xFF3D1E29),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDateOfBirth) {
      setState(() {
        _selectedDateOfBirth = picked;
      });
    }
  }

  // ============================================================
  // 💾 SAVE PROFILE
  // ============================================================

  void _saveProfile() async {
    setState(() => _isLoading = true);

    // Build full phone number with country code
    final fullPhone = '$_selectedCountryCode${_phoneController.text.trim()}';
    
    // Format date of birth
    final dobString = _selectedDateOfBirth != null 
        ? DateFormat('dd/MM/yyyy').format(_selectedDateOfBirth!)
        : '';

    final updatedProfile = _currentProfile.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: fullPhone,
      status: _statusController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      dateOfBirth: dobString,
      gender: _selectedGender,
      address: _addressController.text.trim(),
      emergencyNote: _emergencyNoteController.text.trim(),
      avatar: _selectedAvatar ?? '👩',
      profileImageFile: _selectedImage,
    );

    ref.read(userProfileProvider.notifier).state = updatedProfile;
    
    final userService = ref.read(userServiceProvider);
    await userService.saveUserProfile(updatedProfile);

    setState(() {
      _isEditing = false;
      _isLoading = false;
    });

    _showSnackBar('✅ Profile updated successfully!', const Color(0xFFFF4A73));
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _nameController.text = _currentProfile.name;
      _emailController.text = _currentProfile.email;
      _phoneController.text = _currentProfile.phone;
      _statusController.text = _currentProfile.status;
      _addressController.text = _currentProfile.address;
      _emergencyNoteController.text = _currentProfile.emergencyNote;
      _selectedImage = _currentProfile.profileImageFile;
      _selectedAvatar = _currentProfile.avatar;
      _initializeSelections();
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // 📤 SHARE EMERGENCY INFO
  // ============================================================

  void _shareEmergencyInfo() {
    final info = ref.read(userServiceProvider).getEmergencyInfo(_currentProfile);
    
    final message = '''
🚨 EMERGENCY INFORMATION - SAFIRA GUARDIAN 🚨

Personal Information:
• Name: ${info['name']}
• Email: ${info['email']}
• Phone: ${info['phone']}
• Gender: ${info['gender']}
• Date of Birth: ${info['dateOfBirth']}
• Blood Group: ${info['bloodGroup']}

Location:
• Address: ${info['address']}

Medical Notes:
${info['emergencyNote']}

Emergency Contacts:
${(info['emergencyContacts'] as List).join('\n')}

⚠️ This information is for emergency response teams only.
📱 Generated from Safira Guardian App
🕐 Last Updated: ${info['lastUpdated']}
''';

    Share.share(message);
  }

  // ============================================================
  // 🏗️ BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final Color primaryText = isDark ? const Color(0xFFFFE4E1) : const Color(0xFF3D1E29);
    final Color secondaryText = isDark ? const Color(0xFFB3929D) : const Color(0xFF7A5864);
    final Color panelColor = isDark 
        ? const Color(0xFF321622).withValues(alpha: 0.45) 
        : const Color(0xFFFFEBF2).withValues(alpha: 0.7);
    final Color borderColor = isDark 
        ? const Color(0xFFFFD1DC).withValues(alpha: 0.08) 
        : const Color(0xFFE8CBD4);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1F0C13) : const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Safety Profile',
          style: GoogleFonts.spaceGrotesk(
            color: primaryText,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: primaryText),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.share_outlined, color: Color(0xFFFF4A73)),
              onPressed: _shareEmergencyInfo,
              tooltip: 'Share Emergency Info',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Photo Section
            _buildProfilePhotoSection(panelColor, secondaryText),
            
            const SizedBox(height: 20),

            // Emergency ID Card
            _buildEmergencyCard(secondaryText),
            
            const SizedBox(height: 20),

            // Personal Information
            _buildPersonalInfoCard(primaryText, secondaryText, panelColor, borderColor),
            
            const SizedBox(height: 14),

            // Address
            _buildAddressCard(primaryText, secondaryText, panelColor, borderColor),
            
            const SizedBox(height: 14),

            // Emergency Information
            _buildEmergencyInfoCard(primaryText, secondaryText),
            
            const SizedBox(height: 20),

            // Investigation Kit
            _buildInvestigationKit(),
            
            const SizedBox(height: 20),

            // Save/Cancel Buttons
            if (_isEditing) _buildActionButtons(),
            
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🧩 WIDGET BUILDERS
  // ============================================================

  Widget _buildProfilePhotoSection(Color panelColor, Color secondaryText) {
    return Center(
      child: Stack(
        children: [
          GestureDetector(
            onTap: _showImagePickerOptions,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFF4A73).withValues(alpha: 0.4),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF4A73).withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipOval(
                child: _selectedImage != null
                    ? Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        width: 130,
                        height: 130,
                      )
                    : Container(
                        color: panelColor,
                        child: Center(
                          child: Text(
                            _selectedAvatar ?? '👩',
                            style: const TextStyle(fontSize: 50),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFF4A73),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shield_outlined, color: Colors.white, size: 10),
                  const SizedBox(width: 4),
                  Text(
                    'Investigation',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard(Color secondaryText) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF4A73).withValues(alpha: 0.1),
            const Color(0xFFFF4A73).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFF4A73).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emergency_outlined,
            color: Color(0xFFFF4A73),
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency Ready',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF4A73),
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Profile info is investigation-ready',
                  style: GoogleFonts.plusJakartaSans(
                    color: secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_rounded,
            color: Colors.green,
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(Color primaryText, Color secondaryText, Color panelColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, color: Color(0xFFFF4A73), size: 18),
              const SizedBox(width: 8),
              Text(
                'Personal Information',
                style: GoogleFonts.spaceGrotesk(
                  color: primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          
          // Full Name
          _buildProfileField(
            label: 'Full Name',
            controller: _nameController,
            enabled: _isEditing,
            icon: Icons.person_outline_rounded,
            hint: 'Enter your full name',
          ),
          const SizedBox(height: 12),
          
          // Email
          _buildProfileField(
            label: 'Email Address',
            controller: _emailController,
            enabled: _isEditing,
            icon: Icons.email_outlined,
            hint: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          
          // Phone with Country Code
          _buildPhoneField(primaryText, secondaryText),
          const SizedBox(height: 12),
          
          // Date of Birth with Picker
          _buildDateOfBirthField(primaryText, secondaryText),
          const SizedBox(height: 12),
          
          // Gender Dropdown
          _buildGenderDropdown(primaryText, secondaryText),
          const SizedBox(height: 12),
          
          // Blood Group Dropdown
          _buildBloodGroupDropdown(primaryText, secondaryText),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Color primaryText, Color secondaryText, Color panelColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFFFF4A73), size: 18),
              const SizedBox(width: 8),
              Text(
                'Location & Address',
                style: GoogleFonts.spaceGrotesk(
                  color: primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildProfileField(
            label: 'Home Address',
            controller: _addressController,
            enabled: _isEditing,
            icon: Icons.home_outlined,
            hint: 'Enter your address',
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyInfoCard(Color primaryText, Color secondaryText) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emergency_rounded, color: Colors.red, size: 18),
              const SizedBox(width: 8),
              Text(
                'Emergency Information',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildProfileField(
            label: 'Medical Notes / Allergies',
            controller: _emergencyNoteController,
            enabled: _isEditing,
            icon: Icons.medical_services_outlined,
            hint: 'Any medical conditions, allergies, or notes',
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: Colors.red[700], size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Helps investigation teams & emergency responders',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.red[700],
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestigationKit() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔍 Investigation Kit',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.blue[700],
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          _buildInvestigationButton(
            icon: Icons.share_rounded,
            label: 'Share with Investigation Team',
            color: Colors.blue[700]!,
            onTap: _shareEmergencyInfo,
          ),
          const SizedBox(height: 8),
          _buildInvestigationButton(
            icon: Icons.download_rounded,
            label: 'Export Profile Data',
            color: Colors.green[700]!,
            onTap: () {
              ref.read(userServiceProvider).getEmergencyInfo(_currentProfile);
              _showSnackBar('Profile data exported successfully!', Colors.green);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _cancelEditing,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFF4A73),
              side: const BorderSide(color: Color(0xFFFF4A73)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4A73),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Save Profile',
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 🧩 CUSTOM FIELDS
  // ============================================================

  Widget _buildProfileField({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final Color primaryText = isDark ? const Color(0xFFFFE4E1) : const Color(0xFF3D1E29);
    final Color secondaryText = isDark ? const Color(0xFFB3929D) : const Color(0xFF7A5864);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: GoogleFonts.plusJakartaSans(
            color: primaryText,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.plusJakartaSans(
              color: secondaryText.withValues(alpha: 0.5),
              fontSize: 12,
            ),
            prefixIcon: Icon(icon, color: const Color(0xFFFF4A73), size: 18),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: enabled ? const Color(0xFFFF4A73).withValues(alpha: 0.3) : Colors.transparent,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFFF4A73), width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
            ),
            filled: true,
            fillColor: enabled ? Colors.transparent : Colors.grey.withValues(alpha: 0.05),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField(Color primaryText, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phone Number',
          style: GoogleFonts.plusJakartaSans(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            // Country Code Dropdown
            Container(
              width: 110,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isEditing 
                      ? const Color(0xFFFF4A73).withValues(alpha: 0.3) 
                      : Colors.transparent,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedCountryCode,
                isExpanded: _isEditing,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.flag_rounded, color: Color(0xFFFF4A73), size: 18),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  isDense: true,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _isEditing ? const Color(0xFFFF4A73).withValues(alpha: 0.3) : Colors.transparent,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFFF4A73), width: 2),
                  ),
                ),
                style: GoogleFonts.plusJakartaSans(
                  color: primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                dropdownColor: Theme.of(context).brightness == Brightness.dark 
                    ? const Color(0xFF1F0C13) 
                    : Colors.white,
                items: _countryCodes.map((code) {
                  return DropdownMenuItem<String>(
                    value: code['code'],
                    child: Text(
                      '${code['flag']} ${code['code']}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCountryCode = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            
            // Phone Number
            Expanded(
              child: TextField(
                controller: _phoneController,
                enabled: _isEditing,
                keyboardType: TextInputType.phone,
                style: GoogleFonts.plusJakartaSans(
                  color: primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: '3XXXXXXXXX',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: secondaryText.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _isEditing ? const Color(0xFFFF4A73).withValues(alpha: 0.3) : Colors.transparent,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFFF4A73), width: 2),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                  ),
                  filled: true,
                  fillColor: _isEditing ? Colors.transparent : Colors.grey.withValues(alpha: 0.05),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateOfBirthField(Color primaryText, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date of Birth',
          style: GoogleFonts.plusJakartaSans(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: _isEditing ? () => _selectDate(context) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: _isEditing 
                    ? const Color(0xFFFF4A73).withValues(alpha: 0.3) 
                    : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(10),
              color: _isEditing ? Colors.transparent : Colors.grey.withValues(alpha: 0.05),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: Color(0xFFFF4A73), size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedDateOfBirth != null
                        ? DateFormat('dd/MM/yyyy').format(_selectedDateOfBirth!)
                        : 'Select Date of Birth',
                    style: GoogleFonts.plusJakartaSans(
                      color: _selectedDateOfBirth != null ? primaryText : secondaryText.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                ),
                if (_isEditing)
                  const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFFFF4A73)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderDropdown(Color primaryText, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: GoogleFonts.plusJakartaSans(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _isEditing 
                  ? const Color(0xFFFF4A73).withValues(alpha: 0.3) 
                  : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedGender,
            isExpanded: _isEditing,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.wc_outlined, color: Color(0xFFFF4A73), size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: _isEditing ? const Color(0xFFFF4A73).withValues(alpha: 0.3) : Colors.transparent,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFFF4A73), width: 2),
              ),
            ),
            style: GoogleFonts.plusJakartaSans(
              color: primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            dropdownColor: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF1F0C13) 
                : Colors.white,
            items: _genders.map((gender) {
              return DropdownMenuItem<String>(
                value: gender,
                child: Text(gender),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedGender = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBloodGroupDropdown(Color primaryText, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Blood Group',
          style: GoogleFonts.plusJakartaSans(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _isEditing 
                  ? const Color(0xFFFF4A73).withValues(alpha: 0.3) 
                  : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedBloodGroup,
            isExpanded: _isEditing,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.bloodtype_outlined, color: Color(0xFFFF4A73), size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: _isEditing ? const Color(0xFFFF4A73).withValues(alpha: 0.3) : Colors.transparent,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFFF4A73), width: 2),
              ),
            ),
            style: GoogleFonts.plusJakartaSans(
              color: primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            dropdownColor: Theme.of(context).brightness == Brightness.dark 
                ? const Color(0xFF1F0C13) 
                : Colors.white,
            items: _bloodGroups.map((bg) {
              return DropdownMenuItem<String>(
                value: bg,
                child: Text(bg),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedBloodGroup = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInvestigationButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 14),
          ],
        ),
      ),
    );
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 280,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark 
              ? const Color(0xFF1F0C13) 
              : const Color(0xFFFFF5F8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Update Profile Photo',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white 
                      : const Color(0xFF3D1E29),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImagePickerOption(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  subtitle: 'Choose from gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                _buildImagePickerOption(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  subtitle: 'Take a photo',
                  onTap: () {
                    Navigator.pop(context);
                    _takePhotoFromCamera();
                  },
                ),
                _buildImagePickerOption(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove',
                  subtitle: 'Remove photo',
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImage = null;
                      _selectedAvatar = '👩';
                    });
                    final updatedProfile = _currentProfile.copyWith(
                      profileImageFile: null,
                      avatar: '👩',
                    );
                    ref.read(userProfileProvider.notifier).state = updatedProfile;
                    _showSnackBar('Profile photo removed', const Color(0xFFFF4A73));
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '⚠️ For investigation purposes, please use a clear photo',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: isDark 
                  ? const Color(0xFF321622).withValues(alpha: 0.45) 
                  : const Color(0xFFFFEBF2).withValues(alpha: 0.7),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark 
                    ? const Color(0xFFFFD1DC).withValues(alpha: 0.08) 
                    : const Color(0xFFE8CBD4),
              ),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFFF4A73),
              size: 30,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white : const Color(0xFF3D1E29),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _statusController.dispose();
    _addressController.dispose();
    _emergencyNoteController.dispose();
    super.dispose();
  }
}