import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// معرّف عميل الويب من Google Cloud Console (بيتيح idToken، ومش بيمس حاجة تانية).
const String kGoogleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '534741488811-tk2m5qcpd75bsm014skrdcjlvob7n5v3.apps.googleusercontent.com',
);

class GoogleAccountInfo {
  final String id;
  final String email;
  final String name;
  final String photo;
  const GoogleAccountInfo({required this.id, required this.email, required this.name, required this.photo});
}

bool get googleConfigured => kGoogleWebClientId.isNotEmpty;

/// يفتح نافذة اختيار حساب جوجل ويرجّع بيانات الحساب.
Future<GoogleAccountInfo?> pickGoogleAccount() async {
  if (!googleConfigured) return null;
  try {
    final g = GoogleSignIn.instance;
    await g.initialize(serverClientId: kGoogleWebClientId);
    final acc = await g.authenticate();
    return GoogleAccountInfo(
      id: acc.id,
      email: acc.email,
      name: (acc.displayName ?? '').trim().isEmpty ? acc.email.split('@').first : acc.displayName!,
      photo: acc.photoUrl ?? '',
    );
  } catch (e) {
    debugPrint('google sign-in failed: $e');
    return null;
  }
}
