import 'package:clue_byok/auth/logic/auth_extensions.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/themes/app_fonts.dart';
import 'package:clue_byok/shared/ui/src/buttons/ui_button.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

class Auth extends ConsumerStatefulWidget {
  const Auth({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AuthState();
}

class _AuthState extends ConsumerState<Auth> {
  bool isLoadingGoogle = false;
  bool isLoadingEmail = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 5),
              Text(
                'room06 presents',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  children: [
                    Image.asset(
                      ref.theme.brightness == .dark
                          ? 'assets/icons/app_image_transparent_white.png'
                          : 'assets/icons/app_image_transparent.png',
                      //  color: ref.theme.colorScheme.surface,
                      width: 150,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Clue BYOK",
                      style: TextStyle(
                        fontFamily: AppFonts.lobsterTwo,
                        fontSize: 40,
                        fontWeight: .bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Point, snap, understand.",
                      textAlign: .center,

                      style: TextStyle(
                        fontSize: 24,

                        letterSpacing: 0.2,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              UI.button.button(
                size: ButtonSize.large,
                prefix: Image.asset(
                  'assets/images/google.png',
                  width: 20,
                  height: 20,
                ),
                onPressed: () async {
                  setState(() {
                    isLoadingGoogle = true;
                  });
                  try {
                    await ref.auth.continueWithGoogle();
                  } catch (err) {
                    UI.overlay.show(title: err.toString());
                  } finally {
                    setState(() {
                      isLoadingGoogle = false;
                    });
                  }
                },
                radius: 12,
                text: 'Continue with Google',
                variant:ButtonVariant.opposite,
                suffix: isLoadingGoogle ? UI.loader.circular() : null,
              ),
              const SizedBox(height: 20),
              UI.button.button(
                size: ButtonSize.large,
                prefix: Icon(HugeIconsSolid.mail01),
                radius: 12,
                text: 'Continue with email',
                variant:ButtonVariant .primary,
                suffix: isLoadingEmail ? UI.loader.circular() : null,
              ),
              const SizedBox(height: 20),
              Text.rich(
                TextSpan(
                  text: "By continuing, you agree to our ",
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.6),
                  ),
                  children: [
                    TextSpan(
                      text: "Terms of Service",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    const TextSpan(text: " and "),
                    TextSpan(
                      text: "Privacy Policy",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    const TextSpan(text: "."),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
