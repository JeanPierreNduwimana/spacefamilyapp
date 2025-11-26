import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/date_picker.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';

const Color _accentColor = Color(0xFF008DA8);

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _signUpFormKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  final LoadingController _loadingController = LoadingController();

  Future<void> _withLoading(Future<void> Function() task) async {
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadingController.startLoading());
    try {
      await task();
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadingController.stopLoading());
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: buildBody());
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  Widget buildBody() {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        const double verticalPadding = 24;
        final double baseHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.of(context).size.height;
        final double cardMinHeight = (baseHeight - (verticalPadding * 2)).clamp(0, double.infinity);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDarkMode
                  ? [theme.scaffoldBackgroundColor, theme.scaffoldBackgroundColor]
                  : [_accentColor.withOpacity(0.08), Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: verticalPadding),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: cardMinHeight),
                  child: Card(
                    color: isDarkMode ? theme.colorScheme.surface : Colors.white,
                    elevation: isDarkMode ? 3 : 10,
                    shadowColor: _accentColor.withOpacity(0.25),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: CircleAvatar(
                              radius: 32,
                              backgroundColor: _accentColor.withOpacity(0.15),
                              child: const Icon(Icons.person_add_alt_1_outlined, color: _accentColor, size: 32),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            S.of(context).labelRegisterPageTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            S.of(context).buttonCreateAccont,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _signUpFormKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: FormController.username_controller,
                                  keyboardType: TextInputType.name,
                                  cursorColor: _accentColor,
                                  maxLength: 16,
                                  decoration: _buildInputDecoration(
                                    label: S.of(context).labelUsername,
                                    icon: Icons.person_outline,
                                  ).copyWith(counterText: ''),
                                  validator: (value) =>
                                      ErrorHandling.errorUsernameController(FormController.username_controller.text),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: FormController.dateController,
                                  readOnly: true,
                                  cursorColor: _accentColor,
                                  decoration: _buildInputDecoration(
                                    label: S.of(context).labelRegisterPageBirthDate,
                                    icon: Icons.cake_outlined,
                                    suffix: const Icon(Icons.calendar_today_outlined, color: _accentColor),
                                  ),
                                  validator: (value) => ErrorHandling.errorEmptyField(FormController.dateController.text),
                                  onTap: () async {
                                    FocusScope.of(context).requestFocus(FocusNode());
                                    String date = await DatePicker.open(context, _accentColor, false);
                                    if (date != "") {
                                      FormController.dateController.text = date;
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: FormController.password_controller,
                                  obscureText: !_isPasswordVisible,
                                  cursorColor: _accentColor,
                                  keyboardType: TextInputType.visiblePassword,
                                  decoration: _buildInputDecoration(
                                    label: S.of(context).labelPassword,
                                    icon: Icons.lock_outline,
                                    suffix: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                      icon: Icon(
                                        _isPasswordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                        color: _accentColor,
                                      ),
                                    ),
                                  ),
                                  validator: (value) => ErrorHandling.errorpasswordController(
                                    FormController.password_controller.text,
                                    FormController.passwordConfirm_controller.text,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: FormController.passwordConfirm_controller,
                                  obscureText: !_isConfirmPasswordVisible,
                                  cursorColor: _accentColor,
                                  keyboardType: TextInputType.visiblePassword,
                                  decoration: _buildInputDecoration(
                                    label: S.of(context).labelPasswordConfirm,
                                    icon: Icons.verified_user_outlined,
                                    suffix: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                        });
                                      },
                                      icon: Icon(
                                        _isConfirmPasswordVisible
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: _accentColor,
                                      ),
                                    ),
                                  ),
                                  validator: (value) => ErrorHandling.errorpasswordController(
                                    FormController.password_controller.text,
                                    FormController.passwordConfirm_controller.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              MainButton(
                                buttonLabel: S.of(context).buttonCreateAccont,
                                onPressed: () async => _withLoading(_signUpRequest),
                                loadingController: _loadingController,
                              ),
                              const SizedBox(height: 16),
                              MainButton(
                                onPressed: null,
                                buttonLabel: S.of(context).labelRegisterWith,
                                icon: Image.asset('assets/images/google_image_logo.png'),
                                iconAlignment: IconAlignment.end,
                                mainButton: false,
                                bordered: true,
                                elevation: 0,
                                loadingController: _loadingController,
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(child: Divider(thickness: 1, color: _accentColor.withOpacity(0.2))),
                                  const SizedBox(width: 16),
                                  Text(
                                    S.of(context).labelOr,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(child: Divider(thickness: 1, color: _accentColor.withOpacity(0.2))),
                                ],
                              ),
                              const SizedBox(height: 16),
                              MainButton(
                                onPressed: () async {
                                  FormController().clearAllControllers();
                                  NavigationService.navigateTo(SignInScreen(), navType: NavType.pushRemoveUntil);
                                },
                                buttonLabel: S.of(context).buttonConnexion,
                                mainButton: false,
                                elevation: 0,
                                loadingController: _loadingController,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _buildInputDecoration({required String label, required IconData icon, Widget? suffix}) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    return InputDecoration(
      labelText: label,
      floatingLabelStyle: TextStyle(color: _accentColor),
      hintText: label,
      prefixIcon: Icon(icon, color: _accentColor),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDarkMode ? Colors.white.withOpacity(0.05) : _accentColor.withOpacity(0.08),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _accentColor.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _accentColor, width: 2),
      ),
    );
  }

  Future<void> _signUpRequest() async {
    if (!_signUpFormKey.currentState!.validate()) {
      return;
    }

    SignUpRequest signUpRequest = SignUpRequest(
      FormController.username_controller.text,
      FormController.dateController.text,
      FormController.password_controller.text,
      FormController.passwordConfirm_controller.text,
    );

    await SharedService().signUp(signUpRequest, context);
  }
}
