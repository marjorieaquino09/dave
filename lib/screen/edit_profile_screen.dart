import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Para sa Online Database
import 'package:shared_preferences/shared_preferences.dart'; // Para sa Local Memory
import 'package:game_1/screen/menu_screen.dart';
import 'package:game_1/screen/settings_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _usernameController = TextEditingController();
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUsername(); // I-load ang dating name kung meron na sa storage
  }

  // 1. Kuhanin ang saved name mula sa phone storage (Shared Preferences)
  Future<void> _loadCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _usernameController.text = prefs.getString('playerName') ?? "User Name";
    });
  }

  // 2. Pagpili ng Image mula sa Gallery
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  // 3. Pag-save sa Firebase at Local Storage
  Future<void> _saveProfile() async {
    String name = _usernameController.text.trim();

    if (name.isEmpty || name == "User Name") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid username")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // --- SAVE TO FIREBASE ---
      // Gagawa ito ng collection na 'players' sa iyong Firebase project
      await FirebaseFirestore.instance.collection('players').add({
        'username': name,
        'createdAt': FieldValue.serverTimestamp(),
        'platform': Platform.isWindows ? 'Windows' : 'Mobile',
      });

      // --- SAVE TO LOCAL (Shared Preferences) ---
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('playerName', name);

      debugPrint("Profile Saved: $name");

      if (!mounted) return;

      // --- NAVIGATE TO MENU SCREEN ---
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MenuScreen(userName: name)),
      );
    } catch (e) {
      debugPrint("Firebase Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2EB086), // Green background
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(8),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.yellow, // Inner yellow card
            borderRadius: BorderRadius.circular(30),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 10),
                        Text(
                          "Edit Profile",
                          style: GoogleFonts.fredoka(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- AVATAR SECTION ---
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 85,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 80,
                                backgroundColor: const Color(0xFF9B59B6),
                                backgroundImage: _image != null
                                    ? FileImage(_image!)
                                    : null,
                                child: _image == null
                                    ? const Icon(
                                        Icons.person,
                                        size: 100,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Color(0xFF3B82F6),
                                    size: 25,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // --- INPUT & SAVE SECTION ---
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 40,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFFD1D5DB), // Grey bottom container
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(50),
                              topRight: Radius.circular(50),
                            ),
                          ),
                          child: Column(
                            children: [
                              // Username TextField
                              Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF60A5FA,
                                  ), // Blue input box
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 2,
                                  ),
                                ),
                                child: TextField(
                                  controller: _usernameController,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: "Enter Username",
                                    hintStyle: TextStyle(color: Colors.white70),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Save Button
                              GestureDetector(
                                onTap: _isLoading ? null : _saveProfile,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 80,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _isLoading
                                        ? Colors.grey
                                        : const Color(0xFF2EB086),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : Text(
                                          "Save",
                                          style: GoogleFonts.fredoka(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF5AB68C),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.settings, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}
