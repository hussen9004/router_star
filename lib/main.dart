import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const RouterStarApp());
}

class RouterStarApp extends StatelessWidget {
  const RouterStarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نجم الراوتر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFD700),
          surface: Color(0xFF1A1F3A),
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return const AppShell();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// تسجيل الدخول
// ---------------------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = _getErrorMsg(e.code));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _register() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = _getErrorMsg(e.code));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getErrorMsg(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'البريد مستخدم بالفعل';
      case 'invalid-email':
        return 'بريد غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة (6 أحرف على الأقل)';
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد أو كلمة المرور غير صحيحة';
      case 'network-request-failed':
        return 'لا يوجد اتصال بالإنترنت';
      default:
        return 'حدث خطأ: $code';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0E21), Color(0xFF1A1F3A)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, size: 80, color: Color(0xFFFFD700)),
                const SizedBox(height: 20),
                const Text(
                  'نجم الراوتر',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    labelStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(Icons.email, color: Color(0xFFFFD700)),
                    filled: true,
                    fillColor: Color(0xFF1A1F3A),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور',
                    labelStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(Icons.lock, color: Color(0xFFFFD700)),
                    filled: true,
                    fillColor: Color(0xFF1A1F3A),
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('تسجيل الدخول',
                            style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _register,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFFD700)),
                      foregroundColor: const Color(0xFFFFD700),
                    ),
                    child: const Text('إنشاء حساب جديد',
                        style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// أدوات الشبكة
// ---------------------------------------------------------------------------

class PingResult {
  final double? avgMs;
  final int sent;
  final int received;
  const PingResult(this.avgMs, this.sent, this.received);
  double get lossPercent =>
      sent == 0 ? 100 : (sent - received) * 100 / sent;
}

/// قياس زمن الاتصال بعنوان ومنفذ معين عدة مرات.
Future<PingResult> tcpPing(String host, int port, {int count = 4}) async {
  final times = <int>[];
  for (var i = 0; i < count; i++) {
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(host, port,
          timeout: const Duration(seconds: 2));
      sw.stop();
      times.add(sw.elapsedMilliseconds);
      socket.destroy();
    } on SocketException catch (e) {
      sw.stop();
      // رفض الاتصال بسرعة يعني أن الجهاز موجود ويرد.
      if (e.osError?.errorCode == 111 && sw.elapsedMilliseconds < 1900) {
        times.add(sw.elapsedMilliseconds);
      }
    } catch (_) {
      // تجاهل
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  if (times.isEmpty) return PingResult(null, count, 0);
  final avg = times.reduce((a, b) => a + b) / times.length;
  return PingResult(avg, count, times.length);
}

/// عنوان IP المحلي على شبكة الواي فاي إن وجد.
Future<String?> localIpAddress() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    String? fallback;
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (ip.startsWith('192.168.') ||
            ip.startsWith('10.') ||
            RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip)) {
          return ip;
        }
        fallback ??= ip;
      }
    }
    return fallback;
  } catch (_) {
    return null;
  }
}

/// هل يوجد جهاز يرد على هذا العنوان؟
Future<bool> hostAlive(String ip) async {
  for (final port in [80, 443]) {
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(ip, port,
          timeout: const Duration(milliseconds: 350));
      socket.destroy();
      return true;
    } on SocketException catch (e) {
      sw.stop();
      if (e.osError?.errorCode == 111 && sw.elapsedMilliseconds < 340) {
        return true; // الجهاز رد برفض الاتصال = موجود
      }
    } catch (_) {
      // تابع
    }
  }
  return false;
}

/// مسح الشبكة المحلية /24 وإرجاع عناوين الأجهزة التي ترد.
Future<List<String>> scanDevices(String localIp,
    {void Function(int done, int total)? onProgress}) async {
  final parts = localIp.split('.');
  if (parts.length != 4) return [];
  final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
  final self = int.tryParse(parts[3]) ?? -1;
  final found = <String>[];
  final targets = <int>[
    for (var i = 1; i <= 254; i++)
      if (i != self) i,
  ];
  var done = 0;
  const batchSize = 32;
  for (var start = 0; start < targets.length; start += batchSize) {
    final batch = targets.sublist(
        start, min(start + batchSize, targets.length));
    final results = await Future.wait(batch.map((i) async {
      final ip = '$prefix.$i';
      final alive = await hostAlive(ip);
      return alive ? ip : null;
    }));
    found.addAll(results.whereType<String>());
    done += batch.length;
    onProgress?.call(done, targets.length);
  }
  found.sort((a, b) =>
      int.parse(a.split('.').last).compareTo(int.parse(b.split('.').last)));
  return found;
}

/// قياس سرعة التنزيل بالميغابت/ثانية.
Future<double?> measureDownload(
    {void Function(double mbps)? onProgress}) async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(
        Uri.parse('https://speed.cloudflare.com/__down?bytes=50000000'));
    final response = await request.close();
    var bytes = 0;
    final sw = Stopwatch()..start();
    await for (final chunk in response) {
      bytes += chunk.length;
      final secs = sw.elapsedMilliseconds / 1000;
      if (secs > 0.5) {
        onProgress?.call(bytes * 8 / secs / 1000000);
      }
      if (sw.elapsedMilliseconds > 10000) break;
    }
    sw.stop();
    final secs = sw.elapsedMilliseconds / 1000;
    if (secs <= 0 || bytes == 0) return null;
    return bytes * 8 / secs / 1000000;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

/// قياس سرعة الرفع بالميغابت/ثانية.
Future<double?> measureUpload() async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 10);
  try {
    const totalBytes = 10 * 1024 * 1024;
    final request =
        await client.postUrl(Uri.parse('https://speed.cloudflare.com/__up'));
    request.headers.contentType = ContentType.binary;
    request.contentLength = totalBytes;
    final chunk = Uint8List(256 * 1024);
    final sw = Stopwatch()..start();
    var sent = 0;
    while (sent < totalBytes) {
      final n = min(chunk.length, totalBytes - sent);
      request.add(Uint8List.sublistView(chunk, 0, n));
      sent += n;
      if (sw.elapsedMilliseconds > 15000) break;
    }
    final response = await request.close();
    await response.drain<void>();
    sw.stop();
    final secs = sw.elapsedMilliseconds / 1000;
    if (secs <= 0) return null;
    return sent * 8 / secs / 1000000;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

// ---------------------------------------------------------------------------
// الشاشة الرئيسية: الفحص والتشخيص
// ---------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _running = false;
  String _status = '';

  double? _downloadMbps;
  double? _uploadMbps;
  PingResult? _internetPing;
  PingResult? _gatewayPing;
  String? _localIp;
  List<String>? _devices;
  List<String> _diagnosis = [];

  Future<void> _runFullCheck() async {
    setState(() {
      _running = true;
      _status = 'جاري قياس البينق...';
      _downloadMbps = null;
      _uploadMbps = null;
      _internetPing = null;
      _gatewayPing = null;
      _devices = null;
      _diagnosis = [];
    });

    _localIp = await localIpAddress();
    String? gateway;
    if (_localIp != null) {
      final p = _localIp!.split('.');
      if (p.length == 4) gateway = '${p[0]}.${p[1]}.${p[2]}.1';
    }

    final internetPing = await tcpPing('1.1.1.1', 443);
    if (!mounted) return;
    setState(() => _internetPing = internetPing);

    if (gateway != null) {
      final gp = await tcpPing(gateway, 80);
      if (!mounted) return;
      setState(() => _gatewayPing = gp);
    }

    setState(() => _status = 'جاري قياس سرعة التنزيل...');
    final download = await measureDownload(onProgress: (mbps) {
      if (mounted) setState(() => _downloadMbps = mbps);
    });
    if (!mounted) return;
    setState(() => _downloadMbps = download);

    setState(() => _status = 'جاري قياس سرعة الرفع...');
    final upload = await measureUpload();
    if (!mounted) return;
    setState(() => _uploadMbps = upload);

    if (_localIp != null) {
      setState(() => _status = 'جاري فحص الأجهزة المتصلة بالراوتر...');
      final devices = await scanDevices(_localIp!, onProgress: (done, total) {
        if (mounted) {
          setState(() => _status = 'فحص الأجهزة: $done من $total');
        }
      });
      if (!mounted) return;
      setState(() => _devices = devices);
    }

    setState(() {
      _diagnosis = _buildDiagnosis(gateway);
      _status = 'اكتمل الفحص ✅';
      _running = false;
    });
  }

  List<String> _buildDiagnosis(String? gateway) {
    final notes = <String>[];
    final dl = _downloadMbps;
    final ip = _internetPing;
    final gp = _gatewayPing;
    final deviceCount = _devices?.length;

    if (_localIp == null) {
      notes.add(
          '📵 هاتفك غير متصل بشبكة واي فاي محلية، أو لم يسمح النظام بقراءة الشبكة. اتصل بالراوتر وجرّب مرة أخرى.');
    }
    if (gp != null) {
      if (gp.avgMs == null) {
        notes.add(
            '⚠️ الراوتر لا يرد على الفحص. قد تكون بعيدًا عنه أو إشارة الواي فاي ضعيفة، قرّب من الراوتر وجرّب.');
      } else if (gp.avgMs! > 50 || gp.lossPercent > 0) {
        notes.add(
            '⚠️ الاتصال بين هاتفك والراوتر بطيء أو متقطع (بينق الراوتر ${gp.avgMs!.toStringAsFixed(0)}ms). السبب غالبًا: بُعدك عن الراوتر أو حواجز/جدران، أو ازدحام قناة الواي فاي.');
      } else {
        notes.add(
            '✅ الاتصال بالراوتر ممتاز (بينق ${gp.avgMs!.toStringAsFixed(0)}ms)، فإشارة الواي فاي ليست المشكلة.');
      }
    }
    if (ip != null) {
      if (ip.avgMs == null) {
        notes.add('❌ لا يوجد اتصال فعلي بالإنترنت رغم الاتصال بالراوتر. '
            'جرّب إعادة تشغيل الراوتر، وإذا استمرت المشكلة فهي من مزوّد الخدمة.');
      } else if (ip.avgMs! > 120) {
        notes.add(
            '⚠️ بينق الإنترنت مرتفع (${ip.avgMs!.toStringAsFixed(0)}ms). إذا كان بينق الراوتر منخفضًا فالمشكلة من مزوّد الخدمة أو ازدحام الشبكة خارج منزلك.');
      }
    }
    if (dl != null) {
      if (dl < 5) {
        notes.add(
            '🐌 سرعة التنزيل ضعيفة جدًا (${dl.toStringAsFixed(1)} Mbps). قارنها بسرعة اشتراكك: إذا كانت أقل بكثير، جرّب قرب الراوتر، ثم تواصل مع المزوّد.');
      } else if (dl < 25) {
        notes.add(
            'ℹ️ سرعة التنزيل متوسطة (${dl.toStringAsFixed(1)} Mbps)، تكفي للتصفح والفيديو بجودة متوسطة، وقد تضعف مع عدة أجهزة نشطة.');
      } else {
        notes.add(
            '🚀 سرعة التنزيل جيدة (${dl.toStringAsFixed(1)} Mbps).');
      }
    }
    if (deviceCount != null) {
      if (deviceCount > 15) {
        notes.add(
            '👥 يوجد $deviceCount جهازًا يرد على الشبكة، وهذا عدد كبير قد يسبب بطئًا وقت الذروة، خصوصًا مع التحميل أو البث.');
      } else {
        notes.add(
            '👥 عدد الأجهزة التي ترد على الشبكة: $deviceCount جهازًا (تقريبًا، بعض الأجهزة لا ترد على الفحص).');
      }
    }
    if (notes.isEmpty) {
      notes.add('لم تكتمل بيانات كافية للتشخيص، جرّب الفحص مرة أخرى.');
    }
    return notes;
  }

  Widget _resultCard({
    required IconData icon,
    required String title,
    required String value,
    String? subtitle,
  }) {
    return Card(
      color: const Color(0xFF1A1F3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFFFD700), size: 32),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            if (subtitle != null)
              Text(subtitle,
                  style:
                      const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  String _fmt(double? v, String unit) =>
      v == null ? '—' : '${v.toStringAsFixed(1)} $unit';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('نجم الراوتر ⭐'),
        backgroundColor: const Color(0xFF0A0E21),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'مرحباً: ${user?.email ?? "مستخدم"}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _running ? null : _runFullCheck,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: _running
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.black, strokeWidth: 3),
                      )
                    : const Icon(Icons.network_check),
                label: Text(
                  _running ? _status : 'ابدأ فحص الشبكة الكامل',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (!_running && _status.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.15,
              children: [
                _resultCard(
                  icon: Icons.download,
                  title: 'سرعة التنزيل',
                  value: _fmt(_downloadMbps, 'Mbps'),
                ),
                _resultCard(
                  icon: Icons.upload,
                  title: 'سرعة الرفع',
                  value: _fmt(_uploadMbps, 'Mbps'),
                ),
                _resultCard(
                  icon: Icons.timer,
                  title: 'بينق الإنترنت',
                  value: _internetPing?.avgMs == null
                      ? '—'
                      : '${_internetPing!.avgMs!.toStringAsFixed(0)} ms',
                  subtitle: _internetPing == null
                      ? null
                      : 'فقدان الحزم: ${_internetPing!.lossPercent.toStringAsFixed(0)}%',
                ),
                _resultCard(
                  icon: Icons.router,
                  title: 'بينق الراوتر',
                  value: _gatewayPing?.avgMs == null
                      ? '—'
                      : '${_gatewayPing!.avgMs!.toStringAsFixed(0)} ms',
                  subtitle: _localIp == null
                      ? 'غير متصل بواي فاي'
                      : 'عنوان هاتفك: $_localIp',
                ),
                _resultCard(
                  icon: Icons.devices,
                  title: 'الأجهزة المتصلة',
                  value: _devices == null ? '—' : '${_devices!.length} جهاز',
                  subtitle: 'تقريبًا، حسب رد الأجهزة',
                ),
                _resultCard(
                  icon: Icons.health_and_safety,
                  title: 'حالة الشبكة',
                  value: _diagnosis.isEmpty
                      ? '—'
                      : (_downloadMbps != null && _downloadMbps! >= 25
                          ? 'جيدة 🚀'
                          : 'تحتاج نظر ⚠️'),
                ),
              ],
            ),
            if (_devices != null && _devices!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('عناوين الأجهزة التي ردت على الفحص:',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _devices!
                    .map((ip) => Chip(
                          label: Text(ip),
                          backgroundColor: const Color(0xFF1A1F3A),
                          labelStyle: const TextStyle(color: Colors.white),
                        ))
                    .toList(),
              ),
            ],
            if (_diagnosis.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('تشخيص سبب ضعف الشبكة:',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._diagnosis.map(
                (note) => Card(
                  color: const Color(0xFF1A1F3A),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(note,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.5)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// الاشتراكات والحسابات والإدارة
// ---------------------------------------------------------------------------

const String kAdminEmail = 'hussen9004@gmail.com';
const String kAppVersion = '1.1.0';

bool get isAdmin =>
    FirebaseAuth.instance.currentUser?.email?.toLowerCase() == kAdminEmail;

class UserProfile {
  final DateTime? trialStart;
  final DateTime? subscriptionUntil;
  final String? plan;
  const UserProfile({this.trialStart, this.subscriptionUntil, this.plan});

  bool get hasActiveSubscription =>
      subscriptionUntil != null &&
      subscriptionUntil!.isAfter(DateTime.now());

  bool get trialExpired =>
      trialStart != null &&
      DateTime.now().isAfter(trialStart!.add(const Duration(hours: 1)));

  bool get locked => !isAdmin && !hasActiveSubscription && trialExpired;

  Duration? get trialRemaining => trialStart == null
      ? null
      : trialStart!.add(const Duration(hours: 1)).difference(DateTime.now());
}

Future<UserProfile> loadProfile() async {
  final user = FirebaseAuth.instance.currentUser!;
  final prefs = await SharedPreferences.getInstance();
  var trialStartMs = prefs.getInt('trial_start_${user.uid}');
  DateTime? subscriptionUntil;
  String? plan;
  try {
    final ref =
        FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      trialStartMs ??= DateTime.now().millisecondsSinceEpoch;
      await ref.set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'trialStart': Timestamp.fromMillisecondsSinceEpoch(trialStartMs),
        'subscriptionUntil': null,
        'plan': null,
      });
    } else {
      final data = snap.data()!;
      final ts = data['trialStart'] as Timestamp?;
      if (ts != null) trialStartMs = ts.millisecondsSinceEpoch;
      final until = data['subscriptionUntil'] as Timestamp?;
      if (until != null) subscriptionUntil = until.toDate();
      plan = data['plan'] as String?;
      await ref.set({
        'email': user.email,
        'lastSeenAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  } catch (_) {
    trialStartMs ??= DateTime.now().millisecondsSinceEpoch;
  }
  await prefs.setInt('trial_start_${user.uid}', trialStartMs);
  return UserProfile(
    trialStart: DateTime.fromMillisecondsSinceEpoch(trialStartMs),
    subscriptionUntil: subscriptionUntil,
    plan: plan,
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  UserProfile? _profile;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final p = await loadProfile();
    if (mounted) setState(() => _profile = p);
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }
    if (profile.locked) {
      return PayScreen(profile: profile, onActivated: _refresh);
    }
    final pages = <Widget>[
      const HomeScreen(),
      const ImproveScreen(),
      PayScreen(profile: profile, onActivated: _refresh),
      const AccountScreen(),
      if (isAdmin) const AdminScreen(),
    ];
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
          icon: Icon(Icons.network_check), label: 'الفحص'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.tips_and_updates), label: 'التحسين'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.workspace_premium), label: 'الاشتراك'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.person), label: 'حسابي'),
      if (isAdmin)
        const BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings), label: 'الإدارة'),
    ];
    if (_index >= pages.length) _index = 0;
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: const Color(0xFF1A1F3A),
        selectedItemColor: const Color(0xFFFFD700),
        unselectedItemColor: Colors.white60,
        type: BottomNavigationBarType.fixed,
        items: items,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// شاشة الدفع والاشتراك
// ---------------------------------------------------------------------------

class PayScreen extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onActivated;
  const PayScreen(
      {super.key, required this.profile, required this.onActivated});
  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  final _codeController = TextEditingController();
  bool _busy = false;
  String _message = '';

  Future<void> _requestSubscription(String plan, int amount) async {
    setState(() => _busy = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      await FirebaseFirestore.instance
          .collection('subscription_requests')
          .add({
        'uid': user.uid,
        'email': user.email,
        'plan': plan,
        'amount': amount,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() => _message =
          'تم إرسال طلب الاشتراك إلى صاحب التطبيق ✅\nحوّل مبلغ $amount ريال إلى الحساب البنكي الموضح، وبعد تأكيد التحويل سيصلك كود التفعيل أو يُفعَّل اشتراكك مباشرة.');
    } catch (e) {
      setState(() => _message = 'تعذر إرسال الطلب، تأكد من الإنترنت وحاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _activateCode() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _message = '';
    });
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final db = FirebaseFirestore.instance;
      final codeRef = db.collection('activation_codes').doc(code);
      final result = await db.runTransaction<String>((tx) async {
        final snap = await tx.get(codeRef);
        if (!snap.exists) return 'الكود غير صحيح';
        final data = snap.data()!;
        if (data['usedBy'] != null) return 'هذا الكود مستخدم من قبل';
        final months = (data['months'] as num?)?.toInt() ?? 1;
        final now = DateTime.now();
        final until = DateTime(now.year, now.month + months, now.day);
        tx.update(codeRef, {
          'usedBy': user.uid,
          'usedEmail': user.email,
          'usedAt': FieldValue.serverTimestamp(),
        });
        tx.set(
          db.collection('users').doc(user.uid),
          {
            'subscriptionUntil': Timestamp.fromDate(until),
            'plan': months >= 12 ? 'yearly' : 'monthly',
          },
          SetOptions(merge: true),
        );
        return 'تم تفعيل اشتراكك بنجاح 🎉';
      });
      setState(() => _message = result);
      if (result.contains('بنجاح')) widget.onActivated();
    } catch (e) {
      setState(() => _message = 'تعذر التفعيل، تأكد من الكود والإنترنت.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final remaining = p.trialRemaining;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الاشتراك والدفع'),
        backgroundColor: const Color(0xFF0A0E21),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (p.hasActiveSubscription)
              _infoCard(
                Icons.verified,
                'اشتراكك مفعّل ✅',
                'ينتهي في ${p.subscriptionUntil!.day}/${p.subscriptionUntil!.month}/${p.subscriptionUntil!.year}',
              )
            else if (p.locked)
              _infoCard(
                Icons.lock,
                'انتهت الساعة المجانية 🔒',
                'اشترك لمتابعة استخدام التطبيق: شهري 10 ريال أو سنوي 100 ريال.',
              )
            else if (remaining != null && !remaining.isNegative)
              _infoCard(
                Icons.timer,
                'أنت في الساعة المجانية',
                'المتبقي تقريبًا ${remaining.inMinutes} دقيقة، وبعدها يُقفل التطبيق بدون اشتراك.',
              ),
            const SizedBox(height: 16),
            _planCard('اشتراك شهري', '10 ريال / شهر', () {
              _requestSubscription('monthly', 10);
            }),
            const SizedBox(height: 12),
            _planCard('اشتراك سنوي', '100 ريال / سنة (وفّر 20 ريال)', () {
              _requestSubscription('yearly', 100);
            }),
            const SizedBox(height: 20),
            _infoCard(
              Icons.account_balance,
              'معلومات الدفع — تحويل بنكي',
              'حوّل المبلغ إلى حساب صاحب التطبيق البنكي، ثم اضغط زر الاشتراك أعلاه لإرسال طلبك. '
                  'بيانات الحساب (الآيبان) تُعرض هنا بعد إضافتها من صاحب التطبيق، أو تواصل معه لاستلامها.',
            ),
            const SizedBox(height: 20),
            const Text('عندك كود تفعيل؟',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _codeController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'كود التفعيل',
                labelStyle: TextStyle(color: Colors.white70),
                prefixIcon: Icon(Icons.key, color: Color(0xFFFFD700)),
                filled: true,
                fillColor: Color(0xFF1A1F3A),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _busy ? null : _activateCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('تفعيل الكود',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            if (_busy) ...[
              const SizedBox(height: 14),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(_message,
                  style: const TextStyle(color: Colors.white, height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String body) {
    return Card(
      color: const Color(0xFF1A1F3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFFFD700), size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(body,
                      style: const TextStyle(
                          color: Colors.white70, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _planCard(String title, String price, VoidCallback onTap) {
    return Card(
      color: const Color(0xFF1A1F3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium,
                color: Color(0xFFFFD700), size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text(price,
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _busy ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
              ),
              child: const Text('ادفع واشترك'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// شاشة التحسين والنصائح والراوتر
// ---------------------------------------------------------------------------

class ImproveScreen extends StatefulWidget {
  const ImproveScreen({super.key});
  @override
  State<ImproveScreen> createState() => _ImproveScreenState();
}

class _ImproveScreenState extends State<ImproveScreen> {
  String _signalResult = '';
  bool _busy = false;

  Future<void> _measureHere() async {
    setState(() {
      _busy = true;
      _signalResult = 'جاري القياس في هذا المكان...';
    });
    final ip = await localIpAddress();
    if (ip == null) {
      setState(() {
        _busy = false;
        _signalResult = 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
      });
      return;
    }
    final p = ip.split('.');
    final gateway = '${p[0]}.${p[1]}.${p[2]}.1';
    final ping = await tcpPing(gateway, 80, count: 6);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ping.avgMs == null) {
        _signalResult =
            '❌ الإشارة هنا ضعيفة جدًا، الراوتر لا يرد. هذا المكان غير مناسب.';
      } else if (ping.avgMs! <= 10 && ping.lossPercent == 0) {
        _signalResult =
            '✅ ممتاز! بينق الراوتر هنا ${ping.avgMs!.toStringAsFixed(0)}ms بدون فقدان. هذا مكان قوي للإشارة.';
      } else if (ping.avgMs! <= 40) {
        _signalResult =
            'ℹ️ الإشارة هنا متوسطة (بينق ${ping.avgMs!.toStringAsFixed(0)}ms، فقدان ${ping.lossPercent.toStringAsFixed(0)}%). جرّب مكانًا أقرب للراوتر وقارن.';
      } else {
        _signalResult =
            '⚠️ الإشارة هنا ضعيفة (بينق ${ping.avgMs!.toStringAsFixed(0)}ms، فقدان ${ping.lossPercent.toStringAsFixed(0)}%). قرّب الراوتر أو أبعده عن الجدران والمعادن.';
      }
    });
  }

  Future<void> _openRouterPage() async {
    final ip = await localIpAddress();
    String gateway = '192.168.1.1';
    if (ip != null) {
      final p = ip.split('.');
      if (p.length == 4) gateway = '${p[0]}.${p[1]}.${p[2]}.1';
    }
    final uri = Uri.parse('http://$gateway');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('افتح المتصفح واكتب: $gateway')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحسين الشبكة والنصائح'),
        backgroundColor: const Color(0xFF0A0E21),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _busy ? null : _measureHere,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.wifi_find),
              label: const Text('قياس قوة الإشارة في مكاني الآن',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (_signalResult.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(_signalResult,
                  style: const TextStyle(color: Colors.white, height: 1.6)),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _openRouterPage,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFFD700),
                side: const BorderSide(color: Color(0xFFFFD700)),
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.router),
              label: const Text('الدخول على صفحة إعدادات الراوتر (ID)',
                  style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),
            ..._tips.map((t) => _tipCard(t.$1, t.$2)),
          ],
        ),
      ),
    );
  }

  Widget _tipCard(String title, String body) {
    return Card(
      color: const Color(0xFF1A1F3A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        iconColor: const Color(0xFFFFD700),
        collapsedIconColor: Colors.white60,
        title: Text(title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(body,
                  style: const TextStyle(color: Colors.white70, height: 1.7)),
            ),
          ),
        ],
      ),
    );
  }

  static const _tips = <(String, String)>[
    (
      '📍 أفضل مكان للراوتر داخل المنزل',
      'ضع الراوتر في وسط المنزل ومرتفعًا (على رف)، بعيدًا عن الجدران السميكة والمعادن والأجهزة الكهربائية الكبيرة والميكروويف. استخدم زر قياس الإشارة في كل غرفة وقارن النتائج لاختيار أفضل مكان.'
    ),
    (
      '📡 اختيار أفضل تردد وقناة',
      'تردد 5GHz أسرع لكن مداه أقصر، مناسب قرب الراوتر. تردد 2.4GHz أبعد مدى وأبطأ، مناسب للغرف البعيدة. من صفحة إعدادات الراوتر اختر قناة قليلة الازدحام: في 2.4GHz القنوات 1 أو 6 أو 11، وفي 5GHz جرّب 36 أو 44 أو 149 حسب المتاح.'
    ),
    (
      '💪 تقوية الإرسال',
      'حدّث نظام الراوتر من صفحته الرسمية، فعّل عرض قناة 80MHz في 5GHz إن كان متاحًا، أعد تشغيل الراوتر أسبوعيًا، وإذا بقيت غرف ضعيفة فالحل مقوّي إشارة أو نظام Mesh.'
    ),
    (
      '🔄 تحديثات الراوتر وضبط المصنع',
      'ابحث عن التحديث من صفحة إعدادات الراوتر أو موقع الشركة الرسمي فقط، وتجنب التحديثات المعدّلة من مصادر مجهولة لأنها قد تعطل الجهاز أو تفتح ثغرات. ضبط المصنع يكون من الإعدادات أو زر Reset، وسيعيد اسم الشبكة وكلمة المرور للافتراضي، فلا تستخدمه إلا عند الحاجة.'
    ),
    (
      '🔌 فحص كيبل الإيثرنت',
      'تأكد أن الكيبل مثبت جيدًا من الطرفين، وجرّب منفذًا آخر في الراوتر، وابحث عن تلف أو انثناء حاد في الكيبل. كيبل Cat6 أو أعلى أفضل للسرعات العالية. إذا اشتغل الواي فاي ولم يعمل السلكي فالمشكلة غالبًا الكيبل أو المنفذ.'
    ),
    (
      '🌡️ حرارة الجهاز',
      'لا تضع الراوتر في مكان مغلق أو فوق أجهزة ساخنة أو تحت الشمس، واترك حوله تهوية. الحرارة العالية تسبب بطئًا وانقطاعات وإعادة تشغيل.'
    ),
    (
      '📶 اختيار أفضل شبكة 4G أو 5G',
      'إذا كان راوترك بشريحة: ضعه قرب نافذة باتجاه أقرب برج، وجرّب 5G للسرعة و4G للثبات إذا كانت إشارة 5G ضعيفة، وقارن باختبار السرعة في أوقات مختلفة. ازدحام البرج يظهر عادة في أوقات الذروة مساءً.'
    ),
    (
      '🛠️ حل المشاكل الشائعة',
      'بطء مفاجئ: أعد تشغيل الراوتر وافصله عن الكهرباء 30 ثانية. انقطاعات: قرّب من الراوتر وغيّر القناة. جهاز واحد بطيء: انسَ الشبكة وأعد الاتصال. لا إنترنت رغم الاتصال: المشكلة غالبًا من المزوّد، انتظر أو تواصل معه.'
    ),
  ];
}

// ---------------------------------------------------------------------------
// شاشة حسابي
// ---------------------------------------------------------------------------

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  String _message = '';
  bool _busy = false;

  Future<void> _changePassword() async {
    final user = FirebaseAuth.instance.currentUser!;
    if (_newPassword.text.length < 6) {
      setState(() => _message = 'كلمة المرور الجديدة 6 أحرف على الأقل.');
      return;
    }
    setState(() => _busy = true);
    try {
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: _currentPassword.text);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(_newPassword.text);
      setState(() => _message = 'تم تغيير كلمة المرور بنجاح ✅');
    } catch (_) {
      setState(() =>
          _message = 'تعذر التغيير، تأكد من كلمة المرور الحالية.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReset() async {
    final user = FirebaseAuth.instance.currentUser!;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
      setState(() =>
          _message = 'أرسلنا رابط إعادة تعيين كلمة المرور إلى بريدك 📧');
    } catch (_) {
      setState(() => _message = 'تعذر إرسال الرابط، حاول لاحقًا.');
    }
  }

  Future<void> _checkUpdate() async {
    setState(() {
      _busy = true;
      _message = 'جاري التحقق من التحديثات...';
    });
    try {
      final snap = await FirebaseFirestore.instance
          .collection('config')
          .doc('app')
          .get();
      final data = snap.data();
      final latest = data?['latestVersion'] as String?;
      final url = data?['updateUrl'] as String?;
      if (latest == null || latest == kAppVersion) {
        setState(() => _message = 'تطبيقك محدّث، الإصدار الحالي $kAppVersion ✅');
      } else {
        setState(() => _message = 'يوجد إصدار جديد: $latest');
        if (url != null && url.isNotEmpty) {
          await launchUrl(Uri.parse(url),
              mode: LaunchMode.externalApplication);
        }
      }
    } catch (_) {
      setState(() => _message = 'تعذر التحقق من التحديثات الآن.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي'),
        backgroundColor: const Color(0xFF0A0E21),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('البريد: ${user.email}',
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('إصدار التطبيق: $kAppVersion',
                style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 24),
            const Text('تغيير كلمة المرور',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _currentPassword,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration('كلمة المرور الحالية'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _newPassword,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration('كلمة المرور الجديدة'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _busy ? null : _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('تغيير كلمة المرور'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _sendReset,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFFD700),
                side: const BorderSide(color: Color(0xFFFFD700)),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('إرسال رابط إعادة تعيين إلى بريدي'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _checkUpdate,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFFD700),
                side: const BorderSide(color: Color(0xFFFFD700)),
                minimumSize: const Size.fromHeight(50),
              ),
              icon: const Icon(Icons.system_update),
              label: const Text('التحقق من تحديث التطبيق'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => FirebaseAuth.instance.signOut(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                minimumSize: const Size.fromHeight(50),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(_message,
                  style: const TextStyle(color: Colors.white, height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: const Icon(Icons.lock, color: Color(0xFFFFD700)),
      filled: true,
      fillColor: const Color(0xFF1A1F3A),
      border: const OutlineInputBorder(),
    );
  }
}

// ---------------------------------------------------------------------------
// شاشة الإدارة لصاحب التطبيق
// ---------------------------------------------------------------------------

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String _stats = 'جاري تحميل الإحصائيات...';
  String _lastCode = '';
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _requests = [];
  final _updateUrlController = TextEditingController();
  final _versionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = FirebaseFirestore.instance;
      final users = await db.collection('users').get();
      final now = DateTime.now();
      var subscribers = 0;
      var expiringSoon = 0;
      for (final doc in users.docs) {
        final until =
            (doc.data()['subscriptionUntil'] as Timestamp?)?.toDate();
        if (until != null && until.isAfter(now)) {
          subscribers++;
          if (until.difference(now).inDays <= 3) expiringSoon++;
        }
      }
      final requests = await db
          .collection('subscription_requests')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      var income = 0;
      for (final doc in requests.docs) {
        if (doc.data()['status'] == 'approved') {
          income += (doc.data()['amount'] as num?)?.toInt() ?? 0;
        }
      }
      if (!mounted) return;
      setState(() {
        _requests = requests.docs
            .where((d) => d.data()['status'] == 'pending')
            .toList();
        _stats = '👥 المستخدمون: ${users.docs.length}\n'
            '⭐ المشتركون النشطون: $subscribers\n'
            '⏰ اشتراكات تنتهي خلال 3 أيام: $expiringSoon\n'
            '💰 الدخل من الاشتراكات المعتمدة: $income ريال\n'
            '📩 طلبات بانتظار الاعتماد: ${_requests.length}';
      });
    } catch (e) {
      if (mounted) {
        setState(() => _stats =
            'تعذر تحميل الإحصائيات. تأكد أن قاعدة بيانات Firestore مفعّلة وقواعدها مضبوطة.');
      }
    }
  }

  Future<void> _generateCode(int months) async {
    final random = Random.secure();
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final code = List.generate(
        10, (_) => chars[random.nextInt(chars.length)]).join();
    try {
      await FirebaseFirestore.instance
          .collection('activation_codes')
          .doc(code)
          .set({
        'months': months,
        'usedBy': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() => _lastCode =
          'كود تفعيل ${months >= 12 ? 'سنوي' : 'شهري'} جديد:\n$code\nأرسله للمشترك بعد تأكيد تحويله.');
    } catch (_) {
      setState(() => _lastCode = 'تعذر إنشاء الكود.');
    }
  }

  Future<void> _approveRequest(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    final data = doc.data();
    final months = data['plan'] == 'yearly' ? 12 : 1;
    final now = DateTime.now();
    final until = DateTime(now.year, now.month + months, now.day);
    try {
      final db = FirebaseFirestore.instance;
      await db.collection('users').doc(data['uid'] as String).set({
        'subscriptionUntil': Timestamp.fromDate(until),
        'plan': data['plan'],
      }, SetOptions(merge: true));
      await doc.reference.update({'status': 'approved'});
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر اعتماد الطلب')));
      }
    }
  }

  Future<void> _saveUpdateLink() async {
    try {
      await FirebaseFirestore.instance.collection('config').doc('app').set({
        'latestVersion': _versionController.text.trim(),
        'updateUrl': _updateUrlController.text.trim(),
      }, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('تم حفظ رابط التحديث، سيصل للمستخدمين داخل التطبيق ✅')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر حفظ رابط التحديث')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة صاحب التطبيق'),
        backgroundColor: const Color(0xFF0A0E21),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFF1A1F3A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_stats,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.9)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('طلبات الاشتراك الجديدة:',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            if (_requests.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('لا توجد طلبات جديدة.',
                    style: TextStyle(color: Colors.white60)),
              ),
            ..._requests.map((doc) {
              final d = doc.data();
              return Card(
                color: const Color(0xFF1A1F3A),
                child: ListTile(
                  title: Text('${d['email']}',
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(
                      '${d['plan'] == 'yearly' ? 'سنوي' : 'شهري'} — ${d['amount']} ريال',
                      style: const TextStyle(color: Colors.white70)),
                  trailing: ElevatedButton(
                    onPressed: () => _approveRequest(doc),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('اعتماد وتفعيل'),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            const Text('إنشاء كود تفعيل:',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _generateCode(1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text('كود شهري'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _generateCode(12),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text('كود سنوي'),
                  ),
                ),
              ],
            ),
            if (_lastCode.isNotEmpty) ...[
              const SizedBox(height: 12),
              SelectableText(_lastCode,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.7)),
            ],
            const SizedBox(height: 20),
            const Text('رابط تحديث التطبيق (Drive):',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _versionController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'رقم الإصدار الجديد مثال 1.2.0',
                labelStyle: TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Color(0xFF1A1F3A),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _updateUrlController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'رابط تحميل التحديث من Drive',
                labelStyle: TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Color(0xFF1A1F3A),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _saveUpdateLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('حفظ وإرسال التحديث للمستخدمين'),
            ),
          ],
        ),
      ),
    );
  }
}
