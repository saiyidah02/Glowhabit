
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;

  bool _isSaving = false;

  static const Color background = Color(0xFF170D28);
  static const Color purple = Color(0xFF321A5E);
  static const Color cardColor = Color(0xFF23143E);
  static const Color gold = Color(0xFFFFD700);

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    // Display the existing Firebase user name.
    _nameController = TextEditingController(
      text: user?.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // save profile info
  Future<void> _saveProfile() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    // ensure the user is logged in.
    if (user == null) {
      _showMessage('Please log in again.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {

      // update firebase
      await user.updateDisplayName(
        _nameController.text.trim(),
      );

      await user.reload();

      if (!mounted) return;

      _showMessage('Profile updated successfully!');

      // return to the prev page
      Navigator.pop(context, true);

    } on FirebaseAuthException catch (error) {

      if (!mounted) return;

      _showMessage(
        error.message ?? 'Unable to update profile.',
      );

    } catch (error) {

      if (!mounted) return;

      _showMessage('Something went wrong.');

    } finally {

      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(

      backgroundColor: background,

      appBar: AppBar(

        title: const Text('Edit Profile'),

        backgroundColor: purple,
        foregroundColor: Colors.white,

        elevation: 0,
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Form(

            key: _formKey,

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                const Text(
                  'Personal Information',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Update your personal information below.',

                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 30),


                // profile pic
                Center(

                  child: CircleAvatar(

                    radius: 45,

                    backgroundColor: const Color(0xFF6B4FA1),

                    backgroundImage:
                        user?.photoURL != null
                            ? NetworkImage(user!.photoURL!)
                            : null,

                    child: user?.photoURL == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 45,
                          )
                        : null,
                  ),
                ),

                const SizedBox(height: 30),


                // name
                const Text(
                  'Full Name',

                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(

                  controller: _nameController,

                  textCapitalization:
                      TextCapitalization.words,

                  style: const TextStyle(
                    color: Colors.white,
                  ),

                  decoration: _inputDecoration(
                    'Enter your full name',
                    Icons.person_outline,
                  ),

                  validator: (value) {

                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter your name.';
                    }

                    if (value.trim().length < 2) {
                      return 'Name must contain at least 2 characters.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 22),


                // email
                const Text(
                  'Email Address',

                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(

                  initialValue:
                      user?.email ?? 'No email available',

                  readOnly: true,

                  style: const TextStyle(
                    color: Colors.white60,
                  ),

                  decoration: _inputDecoration(
                    'Email address',
                    Icons.email_outlined,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Your email is linked to your Google sign-in account.',

                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 35),


                // save button
                SizedBox(

                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(

                    onPressed: _isSaving
                        ? null
                        : _saveProfile,

                    style: ElevatedButton.styleFrom(

                      backgroundColor: gold,
                      foregroundColor: purple,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(13),
                      ),
                    ),

                    child: _isSaving

                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )

                        : const Text(
                            'SAVE CHANGES',

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {

    return InputDecoration(

      hintText: hint,

      hintStyle: const TextStyle(
        color: Colors.white38,
      ),

      prefixIcon: Icon(
        icon,
        color: const Color(0xFFB1A0D8),
      ),

      filled: true,

      fillColor: cardColor,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: gold,
          width: 1.5,
        ),
      ),
    );
  }
}
