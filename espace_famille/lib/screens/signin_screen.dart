import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:flutter/material.dart';
import '../generated/l10n.dart';
import '../utils/error_handling_service.dart';
import '../utils/form_controllers.dart';

const Color _accentColor = Color(0xFF008DA8);

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

bool isLoading = false;

class _SignInScreenState extends State<SignInScreen> {
  final _connexionFormKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SharedAppBar(
          title: S.of(context).buttonConnexion,
          showProfileAction: false,
          titleColor: _accentColor),
      body: buildBody(),
    );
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
        final double cardMinHeight =
            (baseHeight - (verticalPadding * 2)).clamp(0, double.infinity);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDarkMode
                  ? [
                      theme.scaffoldBackgroundColor,
                      theme.scaffoldBackgroundColor
                    ]
                  : [
                      _accentColor.withOpacity(0.08),
                      Colors.white
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: verticalPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: cardMinHeight),
                    child: Card(
                      color: isDarkMode
                          ? theme.colorScheme.surface
                          : Colors.white,
                      elevation: isDarkMode ? 3 : 10,
                      shadowColor: _accentColor.withOpacity(0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: CircleAvatar(
                                radius: 32,
                                backgroundColor:
                                    _accentColor.withOpacity(0.15),
                                child: const Icon(
                                  Icons.lock_outline,
                                  color: _accentColor,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              S.of(context).connexionPageTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              S.of(context).buttonConnexion,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Form(
                              key: _connexionFormKey,
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller:
                                        FormController.username_controller,
                                    cursorColor: _accentColor,
                                    keyboardType: TextInputType.name,
                                    maxLength: 16,
                                    decoration: _buildInputDecoration(
                                      label: S.of(context).labelUsername,
                                      icon: Icons.person_outline,
                                    ).copyWith(counterText: ''),
                                    validator: (value) => ErrorHandling()
                                        .errorUsernameController(
                                            FormController
                                                .username_controller.text),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller:
                                        FormController.password_controller,
                                    cursorColor: _accentColor,
                                    obscureText: !_isPasswordVisible,
                                    keyboardType:
                                        TextInputType.visiblePassword,
                                    decoration: _buildInputDecoration(
                                      label: S.of(context).labelPassword,
                                      icon: Icons.lock_outline,
                                      suffix: IconButton(
                                        onPressed: () {
                                          setState(() {
                                            _isPasswordVisible =
                                                !_isPasswordVisible;
                                          });
                                        },
                                        icon: Icon(
                                          _isPasswordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: _accentColor,
                                        ),
                                      ),
                                    ),
                                    validator: (value) => ErrorHandling()
                                        .errorEmptyField(FormController
                                            .password_controller.text),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    if (!isLoading) {
                                      buttonConnectionRequest();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _accentColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                      : Text(S.of(context).buttonConnexion),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton(
                                  onPressed: () async {},
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _accentColor,
                                    backgroundColor: isDarkMode
                                        ? Colors.black87
                                        : Colors.white,
                                    side: BorderSide(
                                      color: _accentColor.withOpacity(0.4),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          S.of(context).buttonConnexionWith,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        height: 20,
                                        child: Image.asset(
                                          'assets/images/google_image_logo.png',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        thickness: 1,
                                        color: _accentColor.withOpacity(0.2),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      S.of(context).labelOr,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.textTheme.bodyMedium?.color
                                            ?.withOpacity(0.7),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Divider(
                                        thickness: 1,
                                        color: _accentColor.withOpacity(0.2),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: () async {
                                    FormController().clearAllControllers();
                                    Navigator.pushNamed(
                                        context, '/inscription');
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: _accentColor,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    S.of(context).buttonCreateAccont,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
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
          ),
        );
      },
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    return InputDecoration(
      labelText: label,
      hintText: label,
      prefixIcon: Icon(icon, color: _accentColor),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.05)
          : _accentColor.withOpacity(0.08),
      contentPadding:
          const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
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

  void buttonConnectionRequest() async {
    setState(() {
      isLoading = true;
    });
    if (_connexionFormKey.currentState!.validate()) {
      LogInRequest logInRequest = LogInRequest(
          FormController.username_controller.text,
          FormController.password_controller.text);
      try {
        await SharedService().logIn(logInRequest);
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }
}
