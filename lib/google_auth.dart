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

/// آخر سبب فشل — بيتعرض للمستخدم بدل ما الزرار يبان كأنه مابيعملش حاجة.
String lastGoogleError = '';

bool _inited = false;

/// يفتح نافذة اختيار حساب جوجل ويرجّع بيانات الحساب.
Future<GoogleAccountInfo?> pickGoogleAccount() async {
  lastGoogleError = '';
  if (!googleConfigured) {
    lastGoogleError = 'إعداد جوجل مش موجود في التطبيق';
    return null;
  }
  final g = GoogleSignIn.instance;
  if (!_inited) {
    try {
      await g.initialize(serverClientId: kGoogleWebClientId);
    } catch (e) {
      // التهيئة بتفشل لو كانت اتعملت قبل كده — بنكمّل عادي
      debugPrint('google init: $e');
    }
    _inited = true;
  }
  try {
    final acc = await g.authenticate();
    return GoogleAccountInfo(
      id: acc.id,
      email: acc.email,
      name: (acc.displayName ?? '').trim().isEmpty ? acc.email.split('@').first : acc.displayName!,
      photo: acc.photoUrl ?? '',
    );
  } on GoogleSignInException catch (e) {
    lastGoogleError = 'جوجل رجّع خطأ (${e.code.name})${(e.description ?? '').isEmpty ? '' : ': ${e.description}'}';
    debugPrint('google sign-in failed: $e');
    return null;
  } catch (e) {
    lastGoogleError = 'تعذّر فتح نافذة جوجل: $e';
    debugPrint('google sign-in failed: $e');
    return null;
  }
}
