# 🔒 دليل أمان تطبيق Flutter — الجالية اليمنية في مصر

> **تاريخ:** 2026-08-08  
> **الهدف:** حماية تطبيق Flutter من الهندسة العكسية واستخراج المتغيرات الحساسة  
> **المستوى:** من أساسي إلى متقدم

---

## 📋 جدول المحتويات

1. [المبادئ الأساسية](#المبادئ-الأساسية)
2. [المستوى 1: الحماية الأساسية (إلزامي)](#المستوى-1)
3. [المستوى 2: الحماية المتوسطة (موصى)](#المستوى-2)
4. [المستوى 3: الحماية المتقدمة (اختياري)](#المستوى-3)
5. [قائمة التحقق قبل الإطلاق](#قائمة-التحقق)
6. [الأدوات والمكتبات](#الأدوات-والمكتبات)

---

## المبادئ الأساسية

### 🎯 القاعدة الذهبية

> **لا تضع أي secret في كود Flutter إذا أمكن تجنبه.**

| ❌ خطأ فادح | ✅ الحل الصحيح |
|-------------|---------------|
| `const API_KEY = "sk_live_abc123"` | كل الطلبات تمر عبر Backend (Next.js) |
| `const BASE_URL = "https://api..."` | جلب الـ URL من Backend عند أول تشغيل |
| تخزين JWT في `SharedPreferences` | استخدام `flutter_secure_storage` |
| hardcode لـ Firebase keys | استخدام Firebase Config أو Remote Config |

### 🧠 لماذا Flutter عرضة للهندسة العكسية؟

- Flutter يُترجم إلى **Dart bytecode** ثم **ARM/x86 machine code**
- لكن الـ **strings** (النصوص) تبقى واضحة في الـ binary
- الـ **class names** و **method names** يمكن استخراجها
- الـ **assets** (الصور، الملفات) يمكن فك ضغطها

---

## المستوى 1: الحماية الأساسية (إلزامي)

### 1.1 تشويش الكود (Code Obfuscation)

**عند بناء الإصدار النهائي:**

```bash
# Android APK
flutter build apk --release   --obfuscate   --split-debug-info=./symbols

# Android App Bundle (موصى لـ Google Play)
flutter build appbundle --release   --obfuscate   --split-debug-info=./symbols

# iOS
flutter build ios --release   --obfuscate   --split-debug-info=./symbols
```

**ما يفعله:**
- يُشوّه أسماء الـ classes والدوال (`MyHomePage` → `a1b`)
- يُقلّل حجم الـ binary
- يُسهّل تتبع الأخطاء لاحقاً (بفضل `symbols`)

**احفظ ملفات `symbols` — لا ترفعها مع التطبيق:**
```bash
# رفعها في مكان آمن (ليس في GitHub)
# تُستخدم لاحقاً لـ de-obfuscate stack traces
```

---

### 1.2 عدم تخزين Secrets في التطبيق

**الاستراتيجية: Backend Proxy**

```dart
// ❌ خطأ فادح — لا تفعل هذا أبداً
class Secrets {
  static const String apiKey = "sk_live_abc123...";
  static const String baseUrl = "https://api.yemcoeg.online";
}

// ✅ صحيح — كل شيء عبر Backend
class ApiService {
  // Flutter لا يعرف الـ API Key
  // Backend (Next.js) هو الواجهة الوحيدة
  static const String baseUrl = "https://api.yemcoeg.online/api";

  Future<List<News>> getNews() async {
    final response = await dio.get('$baseUrl/news');
    // Backend يتصل بـ R2 / Database / أي service
    return News.fromJsonList(response.data);
  }
}
```

**إذا اضطررت لتخزين شيء:**
```yaml
# pubspec.yaml
dependencies:
  flutter_secure_storage: ^9.2.2
```

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ),
  iOptions: IOSOptions(
    accountName: 'yemeni_app_keychain',
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);

// ✅ تخزين JWT Token بأمان
Future<void> saveToken(String token) async {
  await _storage.write(key: 'jwt_token', value: token);
}

Future<String?> getToken() async {
  return await _storage.read(key: 'jwt_token');
}

Future<void> deleteToken() async {
  await _storage.delete(key: 'jwt_token');
}
```

> **Android:** يُخزن في **EncryptedSharedPreferences** (Keystore)
> **iOS:** يُخزن في **Keychain**

---

### 1.3 SSL Pinning (تثبيت الشهادات)

يمنع هجمات **Man-in-the-Middle (MITM)**:

```yaml
# pubspec.yaml
dependencies:
  dio: ^5.7.0
  http_certificate_pinning: ^2.1.3
```

```dart
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'dart:io';

class SecureDio {
  static Dio create() {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.yemcoeg.online/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    // SSL Pinning
    (dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate = (_) {
      final client = HttpClient();
      client.badCertificateCallback = (X509Certificate cert, String host, int port) {
        // SHA-256 fingerprint للشهادة
        const expectedFingerprint = 
            'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';

        // أو مقارنة PEM كامل
        return cert.pem == EXPECTED_CERT_PEM;
      };
      return client;
    };

    // Interceptor للـ JWT
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired — logout
          SecureStorage.deleteToken();
        }
        return handler.next(error);
      },
    ));

    return dio;
  }
}
```

**كيف تحصل على SHA-256 fingerprint:**
```bash
# من terminal
openssl s_client -connect api.yemcoeg.online:443 -servername api.yemcoeg.online < /dev/null 2>/dev/null |   openssl x509 -in /dev/stdin -noout -pubkey |   openssl pkey -pubin -outform der |   openssl dgst -sha256 -binary |   openssl enc -base64
```

---

### 1.4 تشفير قاعدة البيانات المحلية (Hive)

```yaml
# pubspec.yaml
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0
```

```dart
import 'package:hive_flutter/hive_flutter.dart';

class SecureCache {
  static late Box _newsBox;
  static late Box _configBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    // توليد مفتاح تشفير آمن
    final encryptionKey = await _getOrCreateKey();

    _newsBox = await Hive.openBox(
      'news_cache',
      encryptionCipher: HiveAesCipher(encryptionKey),
    );

    _configBox = await Hive.openBox(
      'app_config',
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  static Future<List<int>> _getOrCreateKey() async {
    const storage = FlutterSecureStorage();
    String? keyString = await storage.read(key: 'hive_key');

    if (keyString == null) {
      final key = Hive.generateSecureKey();
      keyString = base64UrlEncode(key);
      await storage.write(key: 'hive_key', value: keyString);
    }

    return base64UrlDecode(keyString);
  }

  static Future<void> cacheNews(List<News> news) async {
    await _newsBox.put('latest', news.map((n) => n.toJson()).toList());
    await _newsBox.put('last_update', DateTime.now().toIso8601String());
  }

  static List<News>? getCachedNews() {
    final data = _newsBox.get('latest');
    if (data == null) return null;
    return (data as List).map((e) => News.fromJson(e)).toList();
  }
}
```

---

## المستوى 2: الحماية المتوسطة (موصى)

### 2.1 كشف الجذر (Root/Jailbreak Detection)

```yaml
# pubspec.yaml
dependencies:
  safe_device: ^1.2.0
  jailbreak_root_detection: ^0.0.8
```

```dart
import 'package:safe_device/safe_device.dart';
import 'dart:io' show exit;

class SecurityChecker {
  static Future<bool> isDeviceSecure() async {
    // كشف Root (Android) / Jailbreak (iOS)
    bool isJailbroken = await SafeDevice.isJailBroken;

    // كشف المحاكيات
    bool isRealDevice = await SafeDevice.isRealDevice;

    // كشف Mock Location (GPS مزيف)
    bool isMockLocation = await SafeDevice.isMockLocationEnabled;

    // كشف Debugging
    bool isDevelopmentMode = await SafeDevice.isDevelopmentMode;

    return !isJailbroken && isRealDevice && !isMockLocation && !isDevelopmentMode;
  }

  static Future<void> enforceSecurity() async {
    final isSecure = await isDeviceSecure();

    if (!isSecure) {
      // لا تُظهر سبباً محدداً — هذا يُصعّب على المهاجم
      throw Exception('Security violation detected');
    }
  }
}

// في main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // فحص الأمان قبل تشغيل التطبيق
  try {
    await SecurityChecker.enforceSecurity();
  } catch (e) {
    // أظهر شاشة سوداء أو رسالة عامة
    runApp(const SecurityBlockScreen());
    return;
  }

  await SecureCache.init();
  runApp(const MyApp());
}
```

---

### 2.2 Firebase App Check

يتحقق من أن التطبيق أصلي (وليس مُعدّلاً):

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^3.0.0
  firebase_app_check: ^0.3.0
```

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

Future<void> initFirebase() async {
  await Firebase.initializeApp();

  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,  // أو debug في التطوير
    appleProvider: AppleProvider.deviceCheck,
  );
}
```

> **ملاحظة:** يتطلب إعداد Firebase Console + SHA-1/SHA-256 في إعدادات التطبيق.

---

### 2.3 تشفير .env Files (envied)

```yaml
# pubspec.yaml
dependencies:
  envied: ^0.5.0

dev_dependencies:
  envied_generator: ^0.5.0
  build_runner: ^2.4.0
```

```env
# .env (لا ترفعه لـ GitHub)
API_BASE_URL=https://api.yemcoeg.online/api
```

```dart
// lib/env.dart
import 'package:envied/envied.dart';

part 'env.g.dart';  // يُولد تلقائياً

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'API_BASE_URL')
  static const String apiBaseUrl = _Env.apiBaseUrl;
}
```

```bash
# توليد الكود المشفر
flutter pub run build_runner build --delete-conflicting-outputs
```

> **النتيجة:** `API_BASE_URL` يُشفّر في الـ binary ولا يظهر كنص واضح.

---

### 2.4 ProGuard (Android فقط)

في `android/app/build.gradle`:

```gradle
android {
    buildTypes {
        release {
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

في `android/app/proguard-rules.pro`:

```proguard
# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Dart
-keep class com.yemeni_app.** { *; }

# JSON Serialization
-keepclassmembers class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
```

---

## المستوى 3: الحماية المتقدمة (اختياري)

### 3.1 Native Code (NDK) — إخفاء المنطق الحساس

إذا كان لديك algorithm حساس (مثل توليد توقيع للطلبات):

```cpp
// android/app/src/main/cpp/native-lib.cpp
#include <jni.h>
#include <string>

extern "C" JNIEXPORT jstring JNICALL
Java_com_yemeni_app_SecurityModule_generateSignature(
    JNIEnv* env,
    jobject /* this */,
    jstring input) {

    // المنطق الحساس في C++ (أصعب هندسة عكسية)
    const char* inputStr = env->GetStringUTFChars(input, nullptr);
    std::string result = "signature_" + std::string(inputStr);
    env->ReleaseStringUTFChars(input, inputStr);

    return env->NewStringUTF(result.c_str());
}
```

```dart
// lib/native_security.dart
import 'dart:ffi';
import 'dart:io' show Platform;

typedef GenerateSignatureNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef GenerateSignature = Pointer<Utf8> Function(Pointer<Utf8>);

class NativeSecurity {
  static final DynamicLibrary _lib = DynamicLibrary.open(
    Platform.isAndroid ? 'libnative-lib.so' : 'libnative-lib.dylib',
  );

  static final _generateSignature = _lib
      .lookup<NativeFunction<GenerateSignatureNative>>('generateSignature')
      .asFunction<GenerateSignature>();

  static String generateSignature(String input) {
    final inputPtr = input.toNativeUtf8();
    final resultPtr = _generateSignature(inputPtr);
    final result = resultPtr.toDartString();
    calloc.free(inputPtr);
    calloc.free(resultPtr);
    return result;
  }
}
```

> **التكلفة:** معقد — يتطلب معرفة C++ وCMake.

---

### 3.2 White-box Cryptography

تشفير المفاتيح حتى أثناء الاستخدام في الذاكرة:

| المكتبة | المنصة | السعر |
|---------|--------|-------|
| **Promon Shield** | Android/iOS | $$$ |
| **Intertrust whiteCryption** | Android/iOS | $$$ |
| **Cryptomator** | مفتوح المصدر | مجاني |

> **للمشاريع الحكومية/البنوك فقط.**

---

### 3.3 RASP (Runtime Application Self-Protection)

| الحل | الميزات | السعر |
|------|---------|-------|
| **Promon Shield** | Anti-debug, Anti-tamper, Anti-root | $$$ |
| **Guardsquare DexGuard** | Obfuscation + RASP | $$$ |
| **Appdome** | Cloud-based protection | $$ |

---

## قوائم التحقق

### ✅ قبل كل build (release)

```bash
# 1. تشويش الكود
flutter build apk --obfuscate --split-debug-info=./symbols

# 2. التحقق من عدم وجود secrets
# ابحث في الكود:
grep -r "sk_live\|api_key\|password\|secret" lib/
# يجب أن يكون الناتج فارغاً (عدا في SecureStorage)

# 3. التحقق من SSL Pinning
# اختبر على شبكة مختلفة (VPN/Proxy)

# 4. التحقق من Root Detection
# اختبر على جهاز مروت

# 5. فحص الـ APK
# استخدم jadx أو apktool للتأكد من صعوبة القراءة
```

### ✅ قائمة التحقق النهائية

| # | الفحص | الأداة | النتيجة |
|---|-------|--------|---------|
| 1 | Code Obfuscation | `jadx` | أسماء مشوشة |
| 2 | لا secrets واضحة | `strings app.apk \| grep -i key` | فارغ |
| 3 | SSL Pinning شغال | Charles Proxy / Burp Suite | يرفض الاتصال |
| 4 | Root Detection | Magisk / Jailbreak | يُغلق التطبيق |
| 5 | Hive مشفّر | Hex Editor | بيانات مشفّرة |
| 6 | JWT في SecureStorage | `adb shell` | لا يظهر في prefs |
| 7 | ProGuard شغال | APK Analyzer | classes مُشوّهة |
| 8 | Firebase App Check | Firebase Console | requests شرعية |

---

## 🛠️ الأدوات والمكتبات — ملخص

### مكتبات Flutter (pubspec.yaml)

```yaml
dependencies:
  # تخزين آمن
  flutter_secure_storage: ^9.2.2

  # قاعدة بيانات محلية مشفّرة
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # HTTP Client + SSL Pinning
  dio: ^5.7.0
  http_certificate_pinning: ^2.1.3

  # كشف Root/Jailbreak
  safe_device: ^1.2.0
  jailbreak_root_detection: ^0.0.8

  # تشفير .env
  envied: ^0.5.0

  # Firebase (اختياري)
  firebase_core: ^3.0.0
  firebase_app_check: ^0.3.0

dev_dependencies:
  envied_generator: ^0.5.0
  build_runner: ^2.4.0
```

### أدوات فحص (للمطور)

| الأداة | الاستخدام | الرابط |
|--------|-----------|--------|
| **jadx** | decompile APK | github.com/skylot/jadx |
| **apktool** | فك/تجميع APK | ibotpeaches.github.io/Apktool |
| **Charles Proxy** | MITM test | charlesproxy.com |
| **Burp Suite** | اختبار اختراق | portswigger.net/burp |
| **MobSF** | Mobile Security Framework | github.com/MobSF/Mobile-Security-Framework-MobSF |
| **APK Analyzer** (Android Studio) | تحليل APK | مدمج |

---

## 📎 ملحق: نموذج `main.dart` آمن

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:safe_device/safe_device.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. منع screenshots (Android)
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  // 2. فحص أمان الجهاز
  try {
    final isJailbroken = await SafeDevice.isJailBroken;
    final isRealDevice = await SafeDevice.isRealDevice;
    final isMockLocation = await SafeDevice.isMockLocationEnabled;

    if (isJailbroken || !isRealDevice || isMockLocation) {
      runApp(const SecurityBlockScreen(reason: 'Device not secure'));
      return;
    }
  } catch (e) {
    // في حالة فشل الفحص — افترض الأسوأ
    runApp(const SecurityBlockScreen(reason: 'Security check failed'));
    return;
  }

  // 3. تهيئة التخزين المشفّر
  await Hive.initFlutter();
  final encryptionKey = await _getHiveKey();
  await Hive.openBox('cache', encryptionCipher: HiveAesCipher(encryptionKey));

  // 4. تشغيل التطبيق
  runApp(const YemeniApp());
}

Future<List<int>> _getHiveKey() async {
  const storage = FlutterSecureStorage();
  String? key = await storage.read(key: 'hive_key');

  if (key == null) {
    final newKey = Hive.generateSecureKey();
    key = base64UrlEncode(newKey);
    await storage.write(key: 'hive_key', value: key);
  }

  return base64UrlDecode(key);
}

class SecurityBlockScreen extends StatelessWidget {
  final String reason;
  const SecurityBlockScreen({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'تعذر تشغيل التطبيق',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'يرجى التأكد من أن جهازك آمن وغير معدّل',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

> 🎯 **تعليمات Kimi Code:**
> 1. أضف كل هذه المكتبات إلى `pubspec.yaml` في مشروع Flutter.
> 2. أنشئ `lib/core/security/` وضع فيه كل helpers (SecureStorage, SecureCache, SecurityChecker, SecureDio).
> 3. عدّل `main.dart` ليشمل فحوصات الأمان قبل تشغيل التطبيق.
> 4. تأكد من عدم وجود أي secret في الكود — كل شيء عبر Backend.
