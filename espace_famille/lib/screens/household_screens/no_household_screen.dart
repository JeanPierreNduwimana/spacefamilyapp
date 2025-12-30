import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_screen.dart';
import 'package:espace_famille/screens/main_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/loading_circle.dart';
import 'package:flutter/material.dart';

class NoHouseholdScreen extends StatefulWidget {
  const NoHouseholdScreen({super.key});

  @override
  State<NoHouseholdScreen> createState() => _NoHouseholdScreenState();
}

class _NoHouseholdScreenState extends State<NoHouseholdScreen> {
  final ButtonsBusyGate _gate = ButtonsBusyGate();
  bool _isLoadingOkButton = false;
  bool _showFailedErrorMessage = false;

  @override
  void dispose() {
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (baseContext) {
        return Scaffold(
          appBar: SharedAppBar(title: '', titleColor: Colors.cyan),
          body: _buidBody(baseContext),
        );
      },
    );
  }

  Widget _buidBody(BaseContext baseContext) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.2), blurRadius: 20, spreadRadius: 5)],
              ),
              child: const Icon(Icons.home_work_rounded, size: 80, color: Colors.cyan),
            ),
            const SizedBox(height: 48),
            const Text(
              "Tu n'es encore dans aucun ménage.\n"
              "Pas de panique 😎\n\n"
              "Rejoins une famille existante ou crée la tienne pour commencer à organiser votre quotidien ensemble !",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.5),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: MainButton(
                busyGate: _gate,
                onPressed: () async {
                  setState(() {
                    _showFailedErrorMessage = false;
                  });
                  _dialogJoinOrganizationDialog(baseContext);
                },
                buttonLabel: "Rejoindre un ménage",
                icon: const Icon(Icons.group_add_rounded),
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                borderRadius: 16,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: MainButton(
                busyGate: _gate,
                onPressed: () async {
                  _dialogCreateOrganizationDialog();
                },
                buttonLabel: "Créer un ménage",
                icon: const Icon(Icons.add_home_rounded, color: Colors.cyan),
                mainButton: false,
                bordered: true,
                backgroundColor: Colors.white,
                foregroundColor: Colors.cyan,
                padding: const EdgeInsets.symmetric(vertical: 18),
                borderRadius: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog to create an organization
  void _dialogCreateOrganizationDialog() {
    final TextEditingController orgNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            'Create Organization',
            style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: orgNameController,
            cursorColor: Colors.cyan,
            decoration: InputDecoration(
              labelText: 'Organization Name',
              labelStyle: const TextStyle(color: Colors.grey),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.cyan, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          actions: [
            MainButton(
              busyGate: _gate,
              onPressed: () async => Navigator.pop(context),
              buttonLabel: 'Cancel',
              mainButton: false,
              foregroundColor: Colors.cyan,
              backgroundColor: Colors.grey.shade200,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              borderRadius: 12,
            ),
            MainButton(
              busyGate: _gate,
              onPressed: () async {
                String organizationName = orgNameController.text.trim();
                if (organizationName.isNotEmpty) {
                  Navigator.pop(context);
                }
              },
              buttonLabel: 'Create',
              backgroundColor: Colors.cyan,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              borderRadius: 12,
            ),
          ],
        );
      },
    );
  }

  // Dialog to join an organization using a code
  void _dialogJoinOrganizationDialog(BaseContext baseContext) {
    final TextEditingController orgCodeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter dialogSetState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Text(
                'Join Organization',
                style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: orgCodeController,
                    cursorColor: Colors.cyan,
                    decoration: InputDecoration(
                      labelText: 'Enter Code',
                      labelStyle: const TextStyle(color: Colors.grey),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.cyan, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  _showFailedErrorMessage
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, color: Colors.cyan),
                            SizedBox(height: 4),
                            Text('Failed to join'),
                          ],
                        )
                      : SizedBox.shrink(),
                ],
              ),
              actions: [
                MainButton(
                  busyGate: _gate,
                  onPressed: () async => Navigator.pop(context),
                  buttonLabel: 'Cancel',
                  mainButton: false,
                  foregroundColor: Colors.cyan,
                  backgroundColor: Colors.grey.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  borderRadius: 12,
                ),
                MainButton(
                  busyGate: _gate,
                  onPressed: () async {
                    if (!_isLoadingOkButton) {
                      dialogSetState(() {
                        _isLoadingOkButton = true;
                      });

                      String organizationCode = orgCodeController.text.trim();
                      if (organizationCode.isNotEmpty) {
                        final isResultSucceded = await HouseholdService().joinHouseholdWithCode(
                          organizationCode,
                          baseContext.member.id,
                        );
                        dialogSetState(() {
                          _isLoadingOkButton = false;
                        });
                        if (isResultSucceded) {
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainScreen()), (route) => false);
                        } else {
                          dialogSetState(() {
                            _showFailedErrorMessage = true;
                          });
                        }
                      }
                    }
                  },
                  buttonLabel: 'Join',
                  icon: _isLoadingOkButton ? LoadingCircle() : const Icon(Icons.login),
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  borderRadius: 12,
                ),
              ],
            );
          },
        );
      },
    );
  }
}
