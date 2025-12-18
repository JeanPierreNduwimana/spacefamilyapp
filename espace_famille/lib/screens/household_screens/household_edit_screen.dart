import 'dart:io';

import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class HouseholdEditScreen extends StatefulWidget {
  final Household household;

  const HouseholdEditScreen({super.key, required this.household});

  @override
  State<HouseholdEditScreen> createState() => _HouseholdEditScreenState();
}

class _HouseholdEditScreenState extends State<HouseholdEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _householdService = HouseholdService();
  final _sharedService = SharedService();
  final _screenColor = Colors.red;
  late TextEditingController _nameController;
  File? _selectedImage;
  bool _isSaving = false;

  @override
  void initState() {
    _nameController = TextEditingController(text: widget.household.name)..addListener(() => setState(() {}));
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenManager(
      screenToBuild: (screenContext) {
        screenContext.household = widget.household;
        return Scaffold(
          appBar: SharedAppBar(
            title: 'Modifier le ménage',
            backgroundColor: _screenColor,
            titleColor: Colors.white,
            currentMember: screenContext.member,
            connectionState: screenContext.connectionCheck,
            showProfileAction: false,
            showLeading: true,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 20),
                _buildEditForm(),
                const SizedBox(height: 18),
                _buildInfoCard(),
              ],
            ),
          ),
          bottomNavigationBar: WidgetService().navigationBar(context, 2, setState),
        );
      },
    );
  }

  Widget _buildHeaderCard() {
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
                    ClipOval(
                      child: SizedBox(
                        width: 120,
                        height: 120,
                        child: _selectedImage != null
                            ? Image.file(_selectedImage!, fit: BoxFit.cover)
                            : ImageDisplay(imageUrl: widget.household.imgUrl, size: 120, ovalShaped: true),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: Icon(Icons.camera_alt_rounded, color: _screenColor.shade400),
                          onPressed: _isSaving ? null : _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _nameController.text.trim().isEmpty ? widget.household.name : _nameController.text.trim(),
                style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold) ??
                    const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(24)),
                child: const Text(
                  'Mets à jour les infos partagées avec ta famille',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Positioned(top: -14, left: 20, child: Icon(Icons.house_rounded, color: Colors.white.withOpacity(0.26), size: 46)),
        Positioned(bottom: -16, right: 32, child: Icon(Icons.star_rounded, color: Colors.white.withOpacity(0.32), size: 40)),
      ],
    );
  }

  Widget _buildEditForm() {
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
                Icon(Icons.home_outlined, color: _screenColor.shade400, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Informations du ménage',
                  style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: _screenColor, fontWeight: FontWeight.w700) ??
                      TextStyle(color: _screenColor, fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nom du ménage',
                hintText: 'Nom visible par tous',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: _screenColor.shade100),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le nom du ménage est requis';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.vpn_key_outlined, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text('Code : ${widget.household.code}', style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save_outlined),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _screenColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isSaving
                    ? null
                    : () async {
                        await _saveChanges();
                      },
                label: _isSaving
                    ? WidgetService().loadingCircle(color: Colors.white)
                    : const Text('Enregistrer les modifications', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _screenColor.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: _screenColor.shade400),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Conseil', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 6),
                Text(
                  'Un nom clair et une photo récente aident les membres à reconnaître rapidement votre ménage.',
                  style: TextStyle(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final file = await ImageUploader.getImage();
    if (file != null) {
      setState(() {
        _selectedImage = file;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    String newImageUrl = widget.household.imgUrl;

    if (_selectedImage != null) {
      final uploaded = await _sharedService.uploadImage(
        FirebaseCollections.storageHouseholdImagesPath,
        _selectedImage!,
      );

      if (uploaded != null) {
        newImageUrl = uploaded;
      }
    }

    final updatedHousehold = Household(
      widget.household.id,
      _nameController.text.trim(),
      widget.household.code,
      newImageUrl,
    );

    await _householdService.updateHouseholdProfile(
      updatedHousehold: updatedHousehold,
      currentImgUrl: widget.household.imgUrl,
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    MessageDisplay.showSnackBarMessage(message: 'Ménage mis à jour', buildContext: context, duration: 4);
    NavigationService.pop(updatedHousehold);
  }
}
