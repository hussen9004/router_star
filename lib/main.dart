import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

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
              return const HomeScreen();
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
