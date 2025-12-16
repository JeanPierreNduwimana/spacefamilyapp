import 'dart:io';

import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class MemberProfileEditScreen extends StatefulWidget {
  const MemberProfileEditScreen({super.key});

  @override
  State<MemberProfileEditScreen> createState() => _MemberProfileEditScreenState();
}

class _MemberProfileEditScreenState extends State<MemberProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final MemberService _memberService = MemberService();
  final SharedService _sharedService = SharedService();
  final _screenColor = Colors.red;
  File? _selectedImage;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void dispose() {
    FormController().clearProfileControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) {
        _prefillFields(screenContext.member);
        return Scaffold(
          appBar: SharedAppBar(
            title: 'Editer mon profil',
            backgroundColor: _screenColor,
            titleColor: Colors.white,
            showProfileAction: false,
            connectionState: screenContext.connectionCheck,
            currentMember: screenContext.member,
            showLeading: true,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(screenContext.member),
                const SizedBox(height: 20),
                _buildEditForm(screenContext),
                const SizedBox(height: 18),
                _buildHelperCard(),
              ],
            ),
          ),
          bottomNavigationBar: WidgetService().navigationBar(context, 0, setState),
        );
      },
    );
  }

  void _prefillFields(Member member) {
    if (_initialized) return;
    FormController.displayNameProfile_controller.text = member.displayName;
    FormController.descriptionProfile_controller.text = member.profileDescr;
    _initialized = true;
  }

  Widget _buildHeaderCard(Member member) {
    final displayName = member.displayName.trim().isEmpty ? member.username : member.displayName.trim();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_screenColor.shade400, _screenColor.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 12))],
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(0.35)),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Builder(
                      builder: (context) {
                        if (_selectedImage != null) {
                          return ImageDisplay(imageFile: _selectedImage, size: 120, ovalShaped: true);
                        }

                        return ImageDisplay(imageUrl: member.profileImgUrl, size: 120, ovalShaped: true);
                      },
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: Icon(Icons.camera_alt_rounded, color: _screenColor.shade400),
                          onPressed: _isSaving ? null : _pickNewImage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                displayName,
                style:
                    Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold) ??
                    const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(24)),
                child: Text(
                  'Personnalise ton profil pour ta famille',
                  style: TextStyle(color: Colors.white.withOpacity(0.95), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Positioned(top: -14, left: 20, child: Icon(Icons.family_restroom, color: Colors.white.withOpacity(0.26), size: 46)),
        Positioned(bottom: -16, right: 32, child: Icon(Icons.star_rounded, color: Colors.white.withOpacity(0.32), size: 40)),
      ],
    );
  }

  Widget _buildEditForm(BaseContext screenContext) {
    final cardColor = Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: _screenColor.shade400, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Informations principales',
                  style:
                      Theme.of(context).textTheme.titleMedium?.copyWith(color: _screenColor, fontWeight: FontWeight.w700) ??
                      TextStyle(color: _screenColor, fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: FormController.displayNameProfile_controller,
              decoration: InputDecoration(
                labelText: 'Nom affiché',
                hintText: 'Ton surnom préféré',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: _screenColor.shade100),
                ),
              ),
              maxLength: 40,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: FormController.descriptionProfile_controller,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'En quelques mots (max 80 caractères)',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: _screenColor.shade100),
                ),
              ),
              maxLines: 3,
              maxLength: 80,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.length > 80) return 'Maximum 80 caractères';
                return null;
              },
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: _screenColor.withOpacity(0.07), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: _screenColor.shade400, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ajoute un nom, une description et une photo pour que tes proches te reconnaissent facilement.',
                      style: TextStyle(color: _screenColor.shade700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _screenColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isSaving ? null : () => _saveProfile(screenContext),
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isSaving ? 'Enregistrement...' : 'Enregistrer les modifications'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelperCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.1), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _screenColor.withOpacity(0.08), shape: BoxShape.circle),
            child: Icon(Icons.tips_and_updates, color: _screenColor.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Conseil rapide', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 6),
                Text(
                  'Choisis une photo récente et une courte description pour aider ta famille à te trouver rapidement.',
                  style: TextStyle(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickNewImage() async {
    final image = await ImageUploader.getImage();
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _saveProfile(BaseContext screenContext) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    String profileImageUrl = screenContext.member.profileImgUrl;

    if (_selectedImage != null) {
      final uploadedUrl = await _sharedService.uploadImage(FirebaseCollections.storageProfileImagesPath, _selectedImage!);
      if (uploadedUrl != null) {
        if (profileImageUrl.isNotEmpty) {
          await _sharedService.deleteImage(profileImageUrl);
        }
        profileImageUrl = uploadedUrl;
      }
    }

    final updatedMember = Member(
      id: screenContext.member.id,
      username: screenContext.member.username,
      displayName: FormController.displayNameProfile_controller.text.trim(),
      profileDescr: FormController.descriptionProfile_controller.text.trim(),
      profileImgUrl: profileImageUrl,
      birthday: screenContext.member.birthday,
      lastHouseholdSelected: screenContext.member.lastHouseholdSelected,
    );

    await _memberService.updateMemberProfile(
      updatedMember: updatedMember,
      currentImgUrl: screenContext.member.profileImgUrl,
    );

    screenContext.member
      ..displayName = updatedMember.displayName
      ..profileDescr = updatedMember.profileDescr
      ..profileImgUrl = updatedMember.profileImgUrl;

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil mis à jour avec succès')));
      Navigator.pop(context);
    }
  }
}
