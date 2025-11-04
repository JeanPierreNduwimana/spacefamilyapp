import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/home_page_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class NoHouseholdScreen extends StatefulWidget {
  const NoHouseholdScreen({super.key});

  @override
  State<NoHouseholdScreen> createState() => _NoHouseholdScreenState();
}

bool _isLoadingOkButton = false;
bool _showFailedErrorMessage = false;

class _NoHouseholdScreenState extends State<NoHouseholdScreen> {
  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(screenToBuild: (baseContext) {
      return Scaffold(
        appBar: SharedAppBar(title: '', titleColor: Colors.cyan),
        body: _buidBody(baseContext),
        bottomNavigationBar:
            WidgetService().navigationBar(context, 2, setState),
      );
    });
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.home_work_rounded,
                size: 80,
                color: Colors.cyan,
              ),
            ),
            const SizedBox(height: 48),
            const Text(
              "Tu n'es encore dans aucun ménage.\n"
              "Pas de panique 😎\n\n"
              "Rejoins une famille existante ou crée la tienne pour commencer à organiser votre quotidien ensemble !",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16), color: Colors.cyan),
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _showFailedErrorMessage = false;
                  });
                  _dialogJoinOrganizationDialog(baseContext);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.group_add_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Text(
                      "Rejoindre un ménage",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.cyan.withOpacity(0.4),
                  width: 2,
                ),
              ),
              child: OutlinedButton(
                onPressed: () {
                  _dialogCreateOrganizationDialog();
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.add_home_rounded,
                      color: Colors.cyan,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Text(
                      "Créer un ménage",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                      ),
                    ),
                  ],
                ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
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
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
              ),
              onPressed: () {
                String organizationName = orgNameController.text.trim();
                if (organizationName.isNotEmpty) {
                  Navigator.pop(context);
                }
              },
              child:
                  const Text('Create', style: TextStyle(color: Colors.white)),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: const Text(
                'Join Organization',
                style:
                    TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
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
                        borderSide:
                            const BorderSide(color: Colors.cyan, width: 2),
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
                      : SizedBox.shrink()
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.black)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.white),
                  onPressed: () async {
                    if (!_isLoadingOkButton) {
                      dialogSetState(() {
                        _isLoadingOkButton = true;
                      });

                      String organizationCode = orgCodeController.text.trim();
                      if (organizationCode.isNotEmpty) {
                        final isResultSucceded = await HouseholdService()
                            .joinHouseholdWithCode(
                                organizationCode, baseContext.user.uid);
                        dialogSetState(() {
                          _isLoadingOkButton = false;
                        });
                        if (isResultSucceded) {
                          NavigationService.navigateTo(HomePageScreen(),
                              navType: NavType.pushRemoveUntil);
                        } else {
                          dialogSetState(() {
                            _showFailedErrorMessage = true;
                          });
                        }
                      }
                    }
                  },
                  child: _isLoadingOkButton
                      ? WidgetService().loadingCircle()
                      : const Text('Join'),
                ),
              ],
            );
          });
        });
  }
}
