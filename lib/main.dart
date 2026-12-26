import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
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
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFB8860B),
          surface: Color(0xFFF1F4F8),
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
            colors: [Color(0xFFFFFFFF), Color(0xFFFFF8E1)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, size: 80, color: Color(0xFFB8860B)),
                const SizedBox(height: 20),
                const Text(
                  'نجم الراوتر',
                  style: TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    labelStyle: TextStyle(color: Colors.black54),
                    prefixIcon: Icon(Icons.email, color: Color(0xFFB8860B)),
                    filled: true,
                    fillColor: Color(0xFFF1F4F8),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور',
                    labelStyle: TextStyle(color: Colors.black54),
                    prefixIcon: Icon(Icons.lock, color: Color(0xFFB8860B)),
                    filled: true,
                    fillColor: Color(0xFFF1F4F8),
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
                      side: const BorderSide(color: Color(0xFFB8860B)),
                      foregroundColor: const Color(0xFFB8860B),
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

/// معلومات الشبكة المحلية: يفضّل واجهة الواي فاي على بيانات الجوال.
Future<({String ip, String iface})?> localNetworkInfo() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    ({String ip, String iface})? best;
    var bestScore = -100000;
    for (final iface in interfaces) {
      final name = iface.name.toLowerCase();
      var score = 0;
      if (name.contains('wlan') || name.contains('wifi')) {
        score += 1000;
      } else if (name.contains('rmnet') ||
          name.contains('ccmni') ||
          name.contains('mobile') ||
          name.contains('cellular') ||
          name.contains('pdp')) {
        score -= 1000; // بيانات جوال، ليست شبكة الراوتر
      } else if (name.contains('eth')) {
        score += 500;
      }
      for (final addr in iface.addresses) {
        final ip = addr.address;
        var s2 = score;
        if (ip.startsWith('192.168.')) {
          s2 += 100;
        } else if (ip.startsWith('10.') ||
            RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip)) {
          s2 += 50;
        }
        if (s2 > bestScore) {
          bestScore = s2;
          best = (ip: ip, iface: iface.name);
        }
      }
    }
    return best;
  } catch (_) {
    return null;
  }
}

/// عنوان IP المحلي على شبكة الواي فاي إن وجد.
Future<String?> localIpAddress() async =>
    (await localNetworkInfo())?.ip;

/// بادئة الشبكة /24 لعرضها للمستخدم، مثال 192.168.1.x
String networkLabel(String ip) {
  final parts = ip.split('.');
  return parts.length == 4
      ? '${parts[0]}.${parts[1]}.${parts[2]}.x'
      : ip;
}

Future<bool> _portResponds(String ip, int port, int timeoutMs) async {
  final sw = Stopwatch()..start();
  try {
    final socket = await Socket.connect(ip, port,
        timeout: Duration(milliseconds: timeoutMs));
    socket.destroy();
    return true;
  } on SocketException catch (e) {
    sw.stop();
    // رفض الاتصال (RST) بسرعة يعني أن الجهاز موجود ويرد،
    // حتى لو كان المنفذ مغلقًا. أما انتهاء المهلة فيعني لا رد.
    return e.osError?.errorCode == 111 &&
        sw.elapsedMilliseconds < timeoutMs;
  } catch (_) {
    return false;
  }
}

/// هل يوجد جهاز يرد على هذا العنوان؟ يجرّب منافذ شائعة بالتوازي.
Future<bool> hostAlive(String ip,
    {List<int> ports = const [80, 443, 53, 8080],
    int timeoutMs = 800}) async {
  final results = await Future.wait(
      ports.map((port) => _portResponds(ip, port, timeoutMs)));
  return results.any((r) => r);
}

/// اكتشاف أجهزة عبر SSDP وmDNS (UDP multicast) دون مكتبات إضافية.
Future<Set<String>> discoverUdpDevices(String localIp) async {
  final found = <String>{};
  RawDatagramSocket? socket;
  StreamSubscription<RawSocketEvent>? sub;
  try {
    socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    socket.broadcastEnabled = true;
    final sock = socket;
    sub = sock.listen((event) {
      if (event == RawSocketEvent.read) {
        final dg = sock.receive();
        if (dg != null) found.add(dg.address.address);
      }
    }, onError: (_) {});
    const ssdp = 'M-SEARCH * HTTP/1.1\r\n'
        'HOST: 239.255.255.250:1900\r\n'
        'MAN: "ssdp:discover"\r\n'
        'MX: 2\r\n'
        'ST: ssdp:all\r\n\r\n';
    final ssdpBytes = utf8.encode(ssdp);
    sock.send(ssdpBytes, InternetAddress('239.255.255.250'), 1900);
    final parts = localIp.split('.');
    if (parts.length == 4) {
      sock.send(ssdpBytes,
          InternetAddress('${parts[0]}.${parts[1]}.${parts[2]}.255'), 1900);
    }
    // استعلام mDNS عن _services._dns-sd._udp.local
    final mdns = <int>[0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0];
    for (final label in ['_services', '_dns-sd', '_udp', 'local']) {
      mdns.add(label.length);
      mdns.addAll(utf8.encode(label));
    }
    mdns.addAll([0, 0, 12, 0, 1]);
    sock.send(mdns, InternetAddress('224.0.0.251'), 5353);
    await Future<void>.delayed(const Duration(seconds: 3));
    // جولة ثانية لبطيئة الرد
    sock.send(ssdpBytes, InternetAddress('239.255.255.250'), 1900);
    sock.send(mdns, InternetAddress('224.0.0.251'), 5353);
    await Future<void>.delayed(const Duration(seconds: 2));
  } catch (_) {
    // الاكتشاف عبر UDP إضافة اختيارية؛ نتجاهل أخطاءه بصمت
  } finally {
    await sub?.cancel();
    socket?.close();
  }
  found.remove(localIp);
  return found;
}

/// مسح الشبكة المحلية /24 وإرجاع عناوين الأجهزة التي ترد،
/// شاملًا الراوتر نفسه إن ردّ. يدمج اكتشاف UDP مع مسح TCP بجولتين.
Future<List<String>> scanDevices(String localIp,
    {void Function(int done, int total)? onProgress}) async {
  final parts = localIp.split('.');
  if (parts.length != 4) return [];
  final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
  final self = int.tryParse(parts[3]) ?? -1;
  final found = <String>{};
  final targets = <int>[
    for (var i = 1; i <= 254; i++)
      if (i != self) i,
  ];
  onProgress?.call(0, targets.length);

  // اكتشاف UDP أولًا (SSDP/mDNS) بالتوازي مع بدء المسح
  final udpFuture = discoverUdpDevices(localIp);

  Future<void> scanRound(List<int> hosts, List<int> ports, int timeoutMs,
      int progressBase) async {
    const batchSize = 24;
    var done = 0;
    for (var start = 0; start < hosts.length; start += batchSize) {
      final batch =
          hosts.sublist(start, min(start + batchSize, hosts.length));
      final results = await Future.wait(batch.map((i) async {
        final ip = '$prefix.$i';
        final alive =
            await hostAlive(ip, ports: ports, timeoutMs: timeoutMs);
        return alive ? ip : null;
      }));
      found.addAll(results.whereType<String>());
      done += batch.length;
      onProgress?.call(
          min(progressBase + done, targets.length), targets.length);
    }
  }

  // الجولة الأولى: منافذ شائعة
  await scanRound(targets, const [80, 443, 53, 8080], 700, 0);
  // الجولة الثانية: منافذ إضافية لمن لم يرد
  final remaining = targets
      .where((i) => !found.contains('$prefix.$i'))
      .toList();
  if (remaining.isNotEmpty) {
    await scanRound(
        remaining, const [22, 8009, 62078, 5353, 1900, 8443], 800, 0);
  }

  // دمج نتائج UDP الواقعة في نفس الشبكة
  try {
    final udp = await udpFuture;
    found.addAll(udp.where((ip) => ip.startsWith('$prefix.')));
  } catch (_) {}
  onProgress?.call(targets.length, targets.length);

  final list = found.toList()
    ..sort((a, b) => int.parse(a.split('.').last)
        .compareTo(int.parse(b.split('.').last)));
  return list;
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
  final UserProfile profile;
  final VoidCallback onGoSubscribe;
  const HomeScreen(
      {super.key, required this.profile, required this.onGoSubscribe});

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


  String _actionResult = '';

  bool get _paidUnlocked =>
      isAdmin ||
      widget.profile.hasActiveSubscription ||
      !widget.profile.trialExpired;

  Future<String?> _gateway() async {
    _localIp ??= await localIpAddress();
    if (_localIp == null) return null;
    final parts = _localIp!.split('.');
    if (parts.length != 4) return null;
    return '${parts[0]}.${parts[1]}.${parts[2]}.1';
  }

  Future<void> _runAction(
      String label, Future<String> Function() body) async {
    if (_running) return;
    setState(() {
      _running = true;
      _status = 'جاري تنفيذ: $label...';
      _actionResult = '';
    });
    try {
      final result = await body();
      if (!mounted) return;
      setState(() {
        _actionResult = result;
        _status = 'اكتمل: $label ✅';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actionResult = 'تعذر تنفيذ «$label». تأكد أنك متصل بواي فاي الراوتر وحاول مرة أخرى.';
        _status = '';
      });
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  void _paidAction(String label, Future<String> Function() body) {
    if (!_paidUnlocked) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('ميزة للمشتركين 🔒'),
          content: const Text(
              'هذه الميزة متقدمة ومتاحة للمشتركين (شهري 10 ريال أو سنوي 100 ريال). الفحص الأساسي واختبار السرعة والأجهزة المتصلة مجانية.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('لاحقًا')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                widget.onGoSubscribe();
              },
              child: const Text('الذهاب للاشتراك'),
            ),
          ],
        ),
      );
      return;
    }
    _runAction(label, body);
  }

  Future<String> _speedOnly() async {
    _internetPing = await tcpPing('1.1.1.1', 443);
    _downloadMbps = await measureDownload(onProgress: (v) {
      if (mounted) setState(() => _downloadMbps = v);
    });
    _uploadMbps = await measureUpload();
    return 'التنزيل ${_fmt(_downloadMbps, 'Mbps')}، الرفع ${_fmt(_uploadMbps, 'Mbps')}، '
        'بينق الإنترنت ${_internetPing?.avgMs?.toStringAsFixed(0) ?? '—'}ms '
        '(فقدان ${_internetPing?.lossPercent.toStringAsFixed(0) ?? '—'}%).';
  }

  Future<String> _devicesOnly() async {
    final ip = await localIpAddress();
    if (ip == null) return 'غير متصل بشبكة واي فاي محلية، اتصل بالراوتر أولًا.';
    _localIp = ip;
    _devices = await scanDevices(ip, onProgress: (done, total) {
      if (mounted) {
        setState(() => _status =
            'فحص أجهزة شبكة ${networkLabel(ip)}: $done من $total');
      }
    });
    return 'وجدت ${_devices!.length} جهازًا يرد على شبكة ${networkLabel(ip)} (شاملًا الراوتر نفسه إن ردّ؛ وبعض الأجهزة قد لا ترد على الفحص). عناوينها ظاهرة أسفل الشاشة.';
  }

  Future<String> _diagnosisOnly() async {
    _localIp = await localIpAddress();
    final gateway = await _gateway();
    _internetPing = await tcpPing('1.1.1.1', 443);
    if (gateway != null) _gatewayPing = await tcpPing(gateway, 80);
    _downloadMbps ??= await measureDownload();
    _diagnosis = _buildDiagnosis(gateway);
    return _diagnosis.join('\n\n');
  }

  Future<String> _channelAction() async {
    final gateway = await _gateway();
    if (gateway == null) return 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
    final ping = await tcpPing(gateway, 80, count: 8);
    _gatewayPing = ping;
    if (ping.avgMs == null) {
      return 'الراوتر لا يرد من مكانك الحالي؛ الإشارة ضعيفة جدًا. قرّب منه ثم أعد القياس قبل تغيير القناة.';
    }
    final quality = ping.avgMs! <= 10 && ping.lossPercent == 0
        ? 'ممتازة، قناتك الحالية تعمل جيدًا من هذا المكان ولا حاجة لتغييرها الآن.'
        : ping.avgMs! <= 40
            ? 'متوسطة؛ قد يكون هناك ازدحام قنوات. جرّب تغيير القناة من صفحة الراوتر.'
            : 'ضعيفة أو متقطعة؛ غالبًا ازدحام قناة أو بُعد عن الراوتر.';
    return 'بينق الراوتر ${ping.avgMs!.toStringAsFixed(0)}ms وفقدان ${ping.lossPercent.toStringAsFixed(0)}% — الإشارة $quality\n\n'
        'الأفضل عمليًا: قرب الراوتر استخدم 5GHz (قنوات 36/44/149)، وللغرف البعيدة 2.4GHz (قنوات 1/6/11 فقط). '
        'لتطبيق التغيير فعليًا افتح «دخول الراوتر وإصلاح الإعدادات» وسجّل دخول إدارة راوترك.';
  }

  Future<String> _placeAction() async {
    final gateway = await _gateway();
    if (gateway == null) return 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
    final ping = await tcpPing(gateway, 80, count: 8);
    _gatewayPing = ping;
    if (ping.avgMs == null) {
      return '❌ هذا المكان ضعيف جدًا، الراوتر لا يرد. جرّب غرفة أقرب أو مكانًا مرتفعًا بلا جدران سميكة بينك وبين الراوتر، ثم أعد القياس.';
    }
    final verdict = ping.avgMs! <= 10 && ping.lossPercent == 0
        ? '✅ مكان ممتاز للإشارة.'
        : ping.avgMs! <= 40
            ? 'ℹ️ مكان متوسط، جرّب مكانًا آخر وقارن الرقم.'
            : '⚠️ مكان ضعيف، ابحث عن موقع أقرب لوسط المنزل ومرتفع.';
    return '$verdict\nبينق الراوتر هنا ${ping.avgMs!.toStringAsFixed(0)}ms، فقدان ${ping.lossPercent.toStringAsFixed(0)}%. '
        'كرر القياس في كل غرفة؛ المكان صاحب أقل بينق وبدون فقدان هو الأفضل للراوتر.';
  }

  Future<String> _boostAction() async {
    final gateway = await _gateway();
    if (gateway == null) return 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
    final ping = await tcpPing(gateway, 80, count: 8);
    _gatewayPing = ping;
    _downloadMbps = await measureDownload();
    final weak = ping.avgMs == null || ping.avgMs! > 40 || ping.lossPercent > 0;
    return 'نتيجة الفحص: بينق الراوتر ${ping.avgMs?.toStringAsFixed(0) ?? '—'}ms، '
        'فقدان ${ping.lossPercent.toStringAsFixed(0)}%، تنزيل ${_fmt(_downloadMbps, 'Mbps')}.\n\n'
        '${weak ? 'الإرسال عندك ضعيف من هذا المكان. خطوات التقوية الفعلية: انقل الراوتر لوسط المنزل وارفعه، بدّل القناة من إعداداته، فعّل 5GHz بعرض 80MHz إن توفر، وأبعد الراوتر عن المعادن والميكروويف. افتح «دخول الراوتر» لتطبيق إعدادات القناة والتردد.' : 'الإرسال جيد من هذا المكان، لا تحتاج تقوية هنا. إذا كانت غرفة أخرى ضعيفة قِس فيها بزر «أفضل مكان للراوتر».'}';
  }

  Future<String> _routerUpdateAction() async {
    final gateway = await _gateway();
    if (gateway == null) return 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
    final reachable = await hostAlive(gateway);
    return reachable
        ? 'الراوتر يرد على العنوان $gateway ✅\nللبحث عن تحديث نظامه: افتح «دخول الراوتر وإصلاح الإعدادات» ثم صفحة الإعدادات وابحث عن Firmware Update / تحديث النظام، وحدّث من موقع الشركة الرسمي فقط. لا أستطيع تأكيد وجود تحديث دون معرفة موديل راوترك وتسجيل دخول إدارته.'
        : 'الراوتر لا يرد على $gateway من هنا. تأكد من اتصالك بواي فاي الراوتر وقربك منه ثم حاول.';
  }

  Future<String> _cableAction() async {
    final gateway = await _gateway();
    if (gateway == null) {
      return 'لا يوجد اتصال محلي بالراوتر. إذا كنت موصلًا بكيبل إيثرنت فافحص تثبيت الكيبل من الطرفين وجرّب منفذًا آخر؛ الهاتف لا يقيس الكيبل مباشرة، لكن غياب الاتصال المحلي علامة على الكيبل أو المنفذ أو الراوتر.';
    }
    final ping = await tcpPing(gateway, 80, count: 10);
    _gatewayPing = ping;
    if (ping.avgMs != null && ping.lossPercent == 0 && ping.avgMs! <= 10) {
      return 'الاتصال المحلي بالراوتر مستقر (بينق ${ping.avgMs!.toStringAsFixed(0)}ms بدون فقدان) ✅ فلا علامة على مشكلة كيبل أو منفذ من هذا الفحص.';
    }
    return 'الاتصال المحلي غير مستقر (بينق ${ping.avgMs?.toStringAsFixed(0) ?? '—'}ms، فقدان ${ping.lossPercent.toStringAsFixed(0)}%). '
        'إذا كان اتصالك سلكيًا فالاحتمال الأقوى: كيبل تالف/غير مثبت أو منفذ راوتر ضعيف — بدّل الكيبل والمنفذ وأعد الفحص. وإذا كان واي فاي فالسبب غالبًا الإشارة أو القناة.';
  }

  Future<String> _heatAction() async {
    final gateway = await _gateway();
    if (gateway == null) return 'غير متصل بالواي فاي، اتصل بالراوتر أولًا.';
    final ping = await tcpPing(gateway, 80, count: 10);
    _gatewayPing = ping;
    final unstable = ping.avgMs == null || ping.lossPercent > 0;
    return 'الهاتف لا يقيس حرارة الراوتر مباشرة، ففحصت استقرار رده: بينق ${ping.avgMs?.toStringAsFixed(0) ?? '—'}ms، فقدان ${ping.lossPercent.toStringAsFixed(0)}%.\n\n'
        '${unstable ? '⚠️ الرد غير مستقر، والحرارة العالية أحد الأسباب المحتملة مع ضعف الإشارة. انقل الراوتر لمكان مفتوح مهوّى بعيد عن الشمس والأجهزة الساخنة، واتركه يبرد ثم أعد الفحص.' : '✅ رد الراوتر مستقر، لا علامة على مشكلة حرارة الآن. أبقِ حوله تهوية ولا تضعه في مكان مغلق.'}';
  }

  Future<String> _mobileNetAction() async {
    _internetPing = await tcpPing('1.1.1.1', 443, count: 6);
    _downloadMbps = await measureDownload();
    final dl = _downloadMbps ?? 0;
    final ping = _internetPing?.avgMs ?? 999;
    final verdict = dl >= 50 && ping <= 60
        ? 'اتصالك الحالي سريع ومستقر، مناسب كخيار 5G.'
        : dl >= 15
            ? 'اتصالك متوسط؛ جرّب 5G قرب نافذة باتجاه البرج وقارن، وإذا تقطّع فثبّت 4G للاستقرار.'
            : 'اتصالك ضعيف حاليًا؛ جرّب نقل الجهاز قرب نافذة، وبدّل بين 4G و5G وقارن بهذا القياس في وقتين مختلفين، فازدحام البرج يشتد مساءً.';
    return 'القياس الآن: تنزيل ${_fmt(_downloadMbps, 'Mbps')}، بينق ${ping == 999 ? '—' : ping.toStringAsFixed(0)}ms.\n$verdict';
  }

  Widget _tile(IconData icon, String label, bool paid, VoidCallback onTap) {
    final locked = paid && !_paidUnlocked;
    return InkWell(
      onTap: _running ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F4F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3E8EF)),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 34, color: const Color(0xFFB8860B)),
                if (locked)
                  const Positioned(
                    left: -10,
                    top: -8,
                    child: Icon(Icons.lock, size: 16, color: Colors.redAccent),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    height: 1.3)),
            const SizedBox(height: 4),
            Text(paid ? 'للمشتركين' : 'مجاني',
                style: TextStyle(
                    color: paid ? Colors.redAccent : Colors.green,
                    fontSize: 11)),
          ],
        ),
      ),
    );
  }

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
      color: const Color(0xFFF1F4F8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFB8860B), size: 32),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(color: Colors.black54, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            if (subtitle != null)
              Text(subtitle,
                  style:
                      const TextStyle(color: Colors.black45, fontSize: 12)),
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
        backgroundColor: const Color(0xFFFFFFFF),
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
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              _paidUnlocked
                  ? 'كل المزايا مفتوحة لك ✅'
                  : 'المزايا الأساسية مجانية، والمتقدمة للمشتركين 🔒',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.92,
              children: [
                _tile(Icons.network_check, 'فحص كامل', false, _runFullCheck),
                _tile(Icons.speed, 'اختبار السرعة', false,
                    () => _runAction('اختبار السرعة', _speedOnly)),
                _tile(Icons.devices, 'الأجهزة المتصلة', false,
                    () => _runAction('الأجهزة المتصلة', _devicesOnly)),
                _tile(Icons.troubleshoot, 'سبب ضعف الشبكة', false,
                    () => _runAction('سبب ضعف الشبكة', _diagnosisOnly)),
                _tile(Icons.router, 'دخول الراوتر وإصلاح الإعدادات', true,
                    () => _paidAction('دخول الراوتر', () async {
                          if (!mounted) return '';
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => RouterLoginScreen(
                                    onGoSubscribe: widget.onGoSubscribe)),
                          );
                          return 'أغلقت شاشة دخول الراوتر. إذا عدّلت القناة أو التردد أعد «فحص كامل» لقياس الفرق.';
                        })),
                _tile(Icons.settings_input_antenna, 'أفضل قناة وتردد', true,
                    () => _paidAction('أفضل قناة وتردد', _channelAction)),
                _tile(Icons.place, 'أفضل مكان للراوتر', true,
                    () => _paidAction('أفضل مكان للراوتر', _placeAction)),
                _tile(Icons.wifi_tethering, 'تقوية الإرسال', true,
                    () => _paidAction('تقوية الإرسال', _boostAction)),
                _tile(Icons.system_update, 'تحديثات الراوتر', true,
                    () => _paidAction('تحديثات الراوتر', _routerUpdateAction)),
                _tile(Icons.cable, 'فحص الكيبل', true,
                    () => _paidAction('فحص الكيبل', _cableAction)),
                _tile(Icons.thermostat, 'حرارة الجهاز', true,
                    () => _paidAction('حرارة الجهاز', _heatAction)),
                _tile(Icons.signal_cellular_alt, 'اختيار 4G / 5G', true,
                    () => _paidAction('اختيار 4G / 5G', _mobileNetAction)),
              ],
            ),
            if (_running) ...[
              const SizedBox(height: 14),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              Text(_status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54)),
            ],
            if (_actionResult.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                color: const Color(0xFFFFF8E1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_actionResult,
                      style: const TextStyle(
                          color: Color(0xFF1A1A1A), fontSize: 15, height: 1.7)),
                ),
              ),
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
                      color: Color(0xFF1A1A1A),
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _devices!
                    .map((ip) => Chip(
                          label: Text(ip),
                          backgroundColor: const Color(0xFFF1F4F8),
                          labelStyle: const TextStyle(color: Color(0xFF1A1A1A)),
                        ))
                    .toList(),
              ),
            ],
            if (_diagnosis.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('تشخيص سبب ضعف الشبكة:',
                  style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._diagnosis.map(
                (note) => Card(
                  color: const Color(0xFFF1F4F8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(note,
                        style: const TextStyle(
                            color: Color(0xFF1A1A1A), fontSize: 15, height: 1.5)),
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
const String kAppVersion = '1.4.0';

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
  int? trialStartMs;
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
  trialStartMs ??= DateTime.now().millisecondsSinceEpoch;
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
  bool _adminUnlocked = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final p = await loadProfile();
    if (mounted) setState(() => _profile = p);
  }


  Future<void> _onTap(int i) async {
    final adminIndex = isAdmin ? 5 : -1;
    if (i == adminIndex && !_adminUnlocked) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('حماية الإدارة 🔐'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'شاشة الإدارة خاصة بصاحب التطبيق فقط. أعد إدخال كلمة مرور حسابك لفتحها.'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة مرور حسابك',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء')),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('فتح الإدارة')),
          ],
        ),
      );
      if (ok != true) return;
      try {
        final user = FirebaseAuth.instance.currentUser!;
        final cred = EmailAuthProvider.credential(
            email: user.email!, password: controller.text);
        await user.reauthenticateWithCredential(cred);
        if (!mounted) return;
        setState(() {
          _adminUnlocked = true;
          _index = i;
        });
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('كلمة المرور غير صحيحة، لم تُفتح الإدارة')));
      }
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }
    final pages = <Widget>[
      RouterLoginScreen(
        onGoSubscribe: () => setState(() => _index = 3),
      ),
      HomeScreen(
        profile: profile,
        onGoSubscribe: () => setState(() => _index = 3),
      ),
      const ImproveScreen(),
      PayScreen(profile: profile, onActivated: _refresh),
      const AccountScreen(),
      if (isAdmin) const AdminScreen(),
    ];
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
          icon: Icon(Icons.router), label: 'بيانات الراوتر'),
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
        onTap: _onTap,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFB8860B),
        unselectedItemColor: Colors.black45,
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
        backgroundColor: const Color(0xFFFFFFFF),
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
                    color: Color(0xFF1A1A1A),
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _codeController,
              style: const TextStyle(color: Color(0xFF1A1A1A)),
              decoration: const InputDecoration(
                labelText: 'كود التفعيل',
                labelStyle: TextStyle(color: Colors.black54),
                prefixIcon: Icon(Icons.key, color: Color(0xFFB8860B)),
                filled: true,
                fillColor: Color(0xFFF1F4F8),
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
                  style: const TextStyle(color: Color(0xFF1A1A1A), height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String body) {
    return Card(
      color: const Color(0xFFF1F4F8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFB8860B), size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(body,
                      style: const TextStyle(
                          color: Colors.black54, height: 1.6)),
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
      color: const Color(0xFFF1F4F8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium,
                color: Color(0xFFB8860B), size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text(price,
                      style: const TextStyle(color: Colors.black54)),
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
        backgroundColor: const Color(0xFFFFFFFF),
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
                  style: const TextStyle(color: Color(0xFF1A1A1A), height: 1.6)),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _openRouterPage,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB8860B),
                side: const BorderSide(color: Color(0xFFB8860B)),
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
      color: const Color(0xFFF1F4F8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        iconColor: const Color(0xFFB8860B),
        collapsedIconColor: Colors.black45,
        title: Text(title,
            style: const TextStyle(
                color: Color(0xFF1A1A1A), fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(body,
                  style: const TextStyle(color: Colors.black54, height: 1.7)),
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
        backgroundColor: const Color(0xFFFFFFFF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('البريد: ${user.email}',
                style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 16)),
            const SizedBox(height: 6),
            const Text('إصدار التطبيق: $kAppVersion',
                style: TextStyle(color: Colors.black45)),
            const SizedBox(height: 24),
            const Text('تغيير كلمة المرور',
                style: TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _currentPassword,
              obscureText: true,
              style: const TextStyle(color: Color(0xFF1A1A1A)),
              decoration: _fieldDecoration('كلمة المرور الحالية'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _newPassword,
              obscureText: true,
              style: const TextStyle(color: Color(0xFF1A1A1A)),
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
                foregroundColor: const Color(0xFFB8860B),
                side: const BorderSide(color: Color(0xFFB8860B)),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('إرسال رابط إعادة تعيين إلى بريدي'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _checkUpdate,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB8860B),
                side: const BorderSide(color: Color(0xFFB8860B)),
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
                  style: const TextStyle(color: Color(0xFF1A1A1A), height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54),
      prefixIcon: const Icon(Icons.lock, color: Color(0xFFB8860B)),
      filled: true,
      fillColor: const Color(0xFFF1F4F8),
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
        backgroundColor: const Color(0xFFFFFFFF),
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
              color: const Color(0xFFF1F4F8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_stats,
                    style: const TextStyle(
                        color: Color(0xFF1A1A1A), fontSize: 16, height: 1.9)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('طلبات الاشتراك الجديدة:',
                style: TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            if (_requests.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('لا توجد طلبات جديدة.',
                    style: TextStyle(color: Colors.black45)),
              ),
            ..._requests.map((doc) {
              final d = doc.data();
              return Card(
                color: const Color(0xFFF1F4F8),
                child: ListTile(
                  title: Text('${d['email']}',
                      style: const TextStyle(color: Color(0xFF1A1A1A))),
                  subtitle: Text(
                      '${d['plan'] == 'yearly' ? 'سنوي' : 'شهري'} — ${d['amount']} ريال',
                      style: const TextStyle(color: Colors.black54)),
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
                    color: Color(0xFF1A1A1A),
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
                      color: Color(0xFF1A1A1A), fontSize: 16, height: 1.7)),
            ],
            const SizedBox(height: 20),
            const Text('رابط تحديث التطبيق (Drive):',
                style: TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _versionController,
              style: const TextStyle(color: Color(0xFF1A1A1A)),
              decoration: const InputDecoration(
                labelText: 'رقم الإصدار الجديد مثال 1.2.0',
                labelStyle: TextStyle(color: Colors.black54),
                filled: true,
                fillColor: Color(0xFFF1F4F8),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _updateUrlController,
              style: const TextStyle(color: Color(0xFF1A1A1A)),
              decoration: const InputDecoration(
                labelText: 'رابط تحميل التحديث من Drive',
                labelStyle: TextStyle(color: Colors.black54),
                filled: true,
                fillColor: Color(0xFFF1F4F8),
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

// ---------------------------------------------------------------------------
// شاشة دخول الراوتر: التعرف على النوع والإصلاح الموجه وملخص ضعف النت
// ---------------------------------------------------------------------------

class _BrandProfile {
  final String name;
  final List<String> keywords;
  final Map<String, String> paths;
  final List<String> steps;
  const _BrandProfile(this.name, this.keywords, this.paths, this.steps);
}

const _brands = <_BrandProfile>[
  _BrandProfile('Huawei', ['huawei', 'hg8', 'hg6', 'echolife', 'ont'], {
    'إعدادات الواي فاي والقناة': '/html/amp/wlanbasic/wlanbasic.asp',
    'تحديث النظام': '/html/ssmp/firmware/firmware.asp',
    'إعادة التشغيل': '/html/ssmp/reset/reset.asp',
  }, [
    'من صفحة الراوتر: WLAN ثم إعدادات WLAN الأساسية والمتقدمة.',
    'فعّل 5GHz للأجهزة القريبة و2.4GHz للبعيدة، واختر قناة 1 أو 6 أو 11 في 2.4GHz.',
    'من النظام (System) ابحث عن تحديث البرنامج الثابت الرسمي فقط.',
  ]),
  _BrandProfile('TP-Link', ['tp-link', 'tplink', 'archer', 'tl-wr', 'deco'], {
    'إعدادات الواي فاي والقناة': '/#wirelessSettings',
    'الإعدادات المتقدمة': '/#advanced',
    'تحديث النظام': '/#firmwareUpgrade',
  }, [
    'من صفحة الراوتر: Advanced ثم Wireless ثم Wireless Settings.',
    'غيّر القناة إلى 1 أو 6 أو 11 في 2.4GHz، و36 أو 44 أو 149 في 5GHz.',
    'من System Tools ثم Firmware Upgrade حدّث من المصدر الرسمي فقط.',
  ]),
  _BrandProfile('ZTE', ['zte', 'zxhn', 'f670', 'f660'], {
    'إعدادات الواي فاي': '/getpage.gch?pid=1002&nextpage=net_wlan_t.gch',
    'إدارة الجهاز': '/getpage.gch?pid=1002&nextpage=manager_dev_config_t.gch',
  }, [
    'من صفحة الراوتر: Network ثم WLAN ثم Basic/Advanced.',
    'اختر قناة قليلة الازدحام وفعّل الترددين 2.4 و5GHz إن وُجدا.',
    'من Administration ابحث عن تحديث النظام وإعادة التشغيل.',
  ]),
  _BrandProfile('Nokia', ['nokia', 'g-240', 'beacon'], {
    'إعدادات الواي فاي': '/wifi',
    'إدارة الجهاز': '/admin',
  }, [
    'من صفحة الراوتر: WiFi ثم إعدادات الشبكة والقناة.',
    'فعّل التوجيه الذكي بين الترددين إن وُجد، أو افصل 5GHz للأجهزة القريبة.',
    'من الإدارة ابحث عن تحديث البرنامج وإعادة التشغيل.',
  ]),
  _BrandProfile('D-Link', ['d-link', 'dlink', 'dir-'], {
    'إعدادات الواي فاي': '/Settings/Wireless.shtml',
    'إدارة الجهاز': '/Management/SystemAdmin.shtml',
  }, [
    'من صفحة الراوتر: Settings ثم Wireless.',
    'غيّر القناة وعرض القناة، وفعّل 5GHz للأجهزة القريبة.',
    'من Management ثم System Admin ابحث عن التحديث وإعادة التشغيل.',
  ]),
  _BrandProfile('Netgear', ['netgear', 'nighthawk', 'orbi', 'r6', 'r7'], {
    'إعدادات الواي فاي': '/WLG_wireless.htm',
    'الإعدادات المتقدمة': '/adv_index.htm',
  }, [
    'من صفحة الراوتر: ADVANCED ثم Setup ثم Wireless Setup.',
    'اختر قناة ثابتة قليلة الازدحام بدل Auto إن كان الازدحام واضحًا.',
    'من Administration ثم Firmware Update حدّث رسميًا فقط.',
  ]),
  _BrandProfile('ASUS', ['asus', 'rt-ac', 'rt-ax', 'asuswrt'], {
    'إعدادات الواي فاي': '/Advanced_Wireless_Content.asp',
    'إعدادات احترافية': '/Advanced_WAdvanced_Content.asp',
    'تحديث النظام': '/Advanced_FirmwareUpgrade_Content.asp',
  }, [
    'من صفحة الراوتر: Wireless ثم General لاختيار القناة والتردد.',
    'من Wireless ثم Professional اضبط قوة الإرسال إن لزم.',
    'من Administration ثم Firmware Upgrade حدّث رسميًا فقط.',
  ]),
  _BrandProfile('Linksys', ['linksys', 'velop', 'ea7', 'ea8', 'wrt'], {
    'إعدادات الواي فاي': '/ui/dynamic/home.html',
  }, [
    'من صفحة الراوتر: Wi-Fi Settings ثم Advanced Wi-Fi Settings.',
    'اختر قناة ثابتة قليلة الازدحام وفعّل 5GHz قرب الراوتر.',
    'من Connectivity ثم Basic ابحث عن تحديث البرنامج.',
  ]),
  _BrandProfile('Xiaomi', ['xiaomi', 'mi router', 'redmi router', 'miwifi'], {
    'إعدادات الواي فاي': '/cgi-bin/luci/web/setting/wifi',
    'إعدادات الشبكة': '/cgi-bin/luci/web/setting/network',
  }, [
    'من صفحة الراوتر: الإعدادات ثم إعدادات Wi-Fi.',
    'اختر قناة قليلة الازدحام وفعّل إشارة 5GHz للأجهزة القريبة.',
    'من الإعدادات الشائعة ابحث عن تحديث النظام.',
  ]),
  _BrandProfile('Tenda', ['tenda', 'ac10', 'ac6', 'f3', 'nova'], {
    'إعدادات الواي فاي': '/#wireless',
    'إدارة النظام': '/#system',
  }, [
    'من صفحة الراوتر: Wireless Settings ثم القناة والتردد.',
    'فعّل وضع الإشارة القوية إن وُجد واختر قناة ثابتة.',
    'من System Settings ابحث عن التحديث وإعادة التشغيل.',
  ]),
  _BrandProfile('Mercusys', ['mercusys', 'ac12', 'mr30'], {
    'إعدادات الواي فاي': '/#wirelessSettings',
    'الإعدادات المتقدمة': '/#advanced',
  }, [
    'من صفحة الراوتر: Advanced ثم Wireless ثم Wireless Settings.',
    'غيّر القناة إلى 1 أو 6 أو 11 في 2.4GHz.',
    'من System Tools ابحث عن تحديث البرنامج الثابت.',
  ]),
  _BrandProfile('FiberHome', ['fiberhome', 'hg624', 'an5506'], {
    'إعدادات الواي فاي': '/html/amp/wlanbasic/wlanbasic.asp',
  }, [
    'من صفحة الراوتر: Network ثم WLAN.',
    'اختر قناة قليلة الازدحام وفعّل الترددين إن وُجدا.',
    'من Management ابحث عن التحديث وإعادة التشغيل.',
  ]),
  _BrandProfile('Technicolor', ['technicolor', 'tg789', 'dga'], {
    'إعدادات الواي فاي': '/wireless',
    'بوابة الجهاز': '/gateway',
  }, [
    'من صفحة الراوتر: Wireless ثم إعدادات القناة والتردد.',
    'اختر قناة ثابتة وفعّل 5GHz للأجهزة القريبة.',
    'من Gateway ابحث عن معلومات النظام والتحديث.',
  ]),
  _BrandProfile('Sagemcom', ['sagemcom', 'fast 5', 'f@st'], {
    'إعدادات الواي فاي': '/wifi',
    'إدارة الجهاز': '/admin',
  }, [
    'من صفحة الراوتر: WiFi ثم إعدادات الشبكة والقناة.',
    'فعّل الترددين واختر قناة قليلة الازدحام.',
    'من الإدارة ابحث عن تحديث النظام وإعادة التشغيل.',
  ]),
  _BrandProfile('STC', ['stc', 'saudi telecom', 'hg8245', 'hg8145'], {
    'صفحة الراوتر': '/',
  }, [
    'راوترات STC غالبًا من Huawei أو ZTE أو Nokia؛ اتبع خطوات الشركة المصنّعة إن ظهرت.',
    'من WLAN اختر قناة قليلة الازدحام وفعّل 5GHz قرب الراوتر.',
    'حدّث النظام من صفحة الراوتر أو عبر STC فقط.',
  ]),
  _BrandProfile('Zain', ['zain', 'h122', 'h112', 'mc801'], {
    'صفحة الراوتر': '/',
  }, [
    'راوترات Zain غالبًا Huawei أو ZTE؛ اتبع خطوات الشركة المصنّعة إن ظهرت.',
    'ضع الراوتر قرب نافذة باتجاه البرج، وجرّب 5G و4G وقارن بالسرعة.',
    'من WLAN اختر قناة قليلة الازدحام.',
  ]),
  _BrandProfile('Mobily', ['mobily', 'huawei b', 'zte mf'], {
    'صفحة الراوتر': '/',
  }, [
    'راوترات Mobily غالبًا Huawei أو ZTE؛ اتبع خطوات الشركة المصنّعة إن ظهرت.',
    'ضع الراوتر قرب نافذة، وجرّب 5G للسرعة و4G للثبات.',
    'من WLAN اختر قناة قليلة الازدحام.',
  ]),
];

class RouterLoginScreen extends StatefulWidget {
  final VoidCallback? onGoSubscribe;
  const RouterLoginScreen({super.key, this.onGoSubscribe});
  @override
  State<RouterLoginScreen> createState() => _RouterLoginScreenState();
}

class _RouterLoginScreenState extends State<RouterLoginScreen> {
  final _nameController = TextEditingController();
  final _gatewayController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  bool _summaryBusy = false;
  bool _summaryDone = false;
  bool _showFixOffer = false;
  double? _scanProgress;
  String _result = 'جاري اكتشاف عنوان الراوتر...';
  String _summary = '';
  _BrandProfile? _brand;
  String _scheme = 'http';

  @override
  void initState() {
    super.initState();
    _detectGateway();
  }

  Future<void> _detectGateway() async {
    final ip = await localIpAddress();
    if (!mounted) return;
    if (ip == null) {
      setState(() => _result =
          'لم أجد شبكة واي فاي محلية. اتصل بواي فاي راوترك أولًا، أو اكتب عنوان الراوتر يدويًا (غالبًا 192.168.1.1 أو 192.168.0.1).');
      _gatewayController.text = '192.168.1.1';
      return;
    }
    final parts = ip.split('.');
    final gateway =
        parts.length == 4 ? '${parts[0]}.${parts[1]}.${parts[2]}.1' : ip;
    setState(() {
      _gatewayController.text = gateway;
      _result =
          'اكتشفت عنوان راوترك غالبًا: $gateway (عنوان هاتفك $ip على شبكة ${networkLabel(ip)}). أدخل موديل الراوتر وبيانات إدارته، ثم اضغط «اتصال وفحص الراوتر». إدخال البيانات والاتصال والفحص والملخص مجانية بالكامل.';
    });
  }

  ({_BrandProfile? brand, int score, List<String> evidence}) _detectBrand(
      String title, String server, String body) {
    final userName = _nameController.text.trim().toLowerCase();
    _BrandProfile? best;
    var bestScore = 0;
    var bestEvidence = <String>[];
    for (final brand in _brands) {
      var score = 0;
      final evidence = <String>[];
      for (final kw in brand.keywords) {
        if (title.contains(kw)) {
          score += 50;
          evidence.add('عنوان صفحة الراوتر يذكر «$kw»');
        }
        if (server.contains(kw)) {
          score += 50;
          evidence.add('ترويسة Server تذكر «$kw»');
        }
        if (body.contains(kw)) {
          score += 25;
          evidence.add('نص صفحة الراوتر يذكر «$kw»');
        }
        if (userName.isNotEmpty && userName.contains(kw)) {
          score += 40;
          evidence.add('اسم الراوتر الذي أدخلته يذكر «$kw»');
        }
      }
      if (score > bestScore) {
        best = brand;
        bestScore = score;
        bestEvidence = evidence;
      }
    }
    return (brand: best, score: bestScore, evidence: bestEvidence);
  }

  String _confidence(int score) =>
      score >= 70 ? 'عالية' : (score >= 40 ? 'متوسطة' : 'منخفضة');

  Future<void> _identifyAndCheck() async {
    final gateway = _gatewayController.text.trim();
    if (gateway.isEmpty) return;
    setState(() {
      _busy = true;
      _brand = null;
      _result = 'جاري الاتصال بالراوتر $gateway والتعرّف على نوعه...';
    });
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    for (final scheme in ['http', 'https']) {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 6);
      client.badCertificateCallback = (cert, host, port) => host == gateway;
      try {
        final request =
            await client.getUrl(Uri.parse('$scheme://$gateway/'));
        if (username.isNotEmpty || password.isNotEmpty) {
          final token = base64Encode(utf8.encode('$username:$password'));
          request.headers.set(HttpHeaders.authorizationHeader, 'Basic $token');
        }
        final response =
            await request.close().timeout(const Duration(seconds: 8));
        final bytes = <int>[];
        await for (final chunk in response) {
          bytes.addAll(chunk);
          if (bytes.length > 131072) break;
        }
        final body = utf8.decode(bytes, allowMalformed: true);
        final titleMatch =
            RegExp(r'<title[^>]*>([^<]+)</title>', caseSensitive: false)
                .firstMatch(body);
        final title = titleMatch?.group(1)?.trim() ?? '';
        final server = response.headers.value(HttpHeaders.serverHeader) ?? '';
        final detection = _detectBrand(
            title.toLowerCase(), server.toLowerCase(), body.toLowerCase());
        if (!mounted) return;
        final authNote = (response.statusCode == 401 ||
                response.statusCode == 403)
            ? 'وصلت إلى الراوتر لكنه رفض بيانات الدخول (رمز ${response.statusCode}). تأكد من بيانات الإدارة على ملصق الراوتر، فهي تختلف عن كلمة مرور الواي فاي غالبًا.'
            : 'اتصلت بالراوتر بنجاح (رمز الرد ${response.statusCode})${title.isNotEmpty ? '، وصفحة الراوتر: $title' : ''}${server.isNotEmpty ? '، ونظامه المعلن: $server' : ''}.';
        setState(() {
          _busy = false;
          _scheme = scheme;
          _brand = detection.brand;
          _result = detection.brand == null
              ? '$authNote\n\nلم أتعرّف على شركة الراوتر من صفحته. اكتب اسم الراوتر/الشركة في الحقل أعلاه وأعد الفحص، أو افتح صفحة الإعدادات مباشرة.'
              : '$authNote\n\n🔎 نوع الراوتر المكتشف: ${detection.brand!.name} (ثقة ${_confidence(detection.score)})\nاستندت إلى: ${detection.evidence.take(3).join('، ')}.\n\nإجراءات الإصلاح الموجهة لشركتك أسفل، وتفتح صفحات إعدادات الراوتر مباشرة. التفعيل النهائي داخل صفحة الراوتر ببياناتك، لأن واجهات الشركات تختلف ولا توجد واجهة موحدة آمنة يعدّل بها التطبيق الإعدادات تلقائيًا.';
        });
        client.close(force: true);
        return;
      } catch (_) {
        client.close(force: true);
      }
    }
    if (!mounted) return;
    // تعرّف من الاسم الذي أدخله المستخدم حتى لو تعذر الاتصال
    final detection = _detectBrand('', '', '');
    setState(() {
      _busy = false;
      _brand = detection.brand;
      _result =
          'تعذر الاتصال بالراوتر $gateway. تأكد أنك متصل بواي فاي هذا الراوتر وأن العنوان صحيح (جرّب 192.168.0.1).'
          '${detection.brand != null ? '\nمن الاسم الذي أدخلته يبدو أن راوترك ${detection.brand!.name}، وإجراءاته الموجهة أسفل.' : ''}';
    });
  }

  /// الاتصال بالراوتر ثم الفحص الكامل المجاني وعرض الملخص وعرض الإصلاح.
  Future<void> _connectAndFullCheck() async {
    setState(() {
      _summaryDone = false;
      _showFixOffer = false;
      _summary = '';
    });
    await _identifyAndCheck();
    if (!mounted) return;
    await _buildSummary();
  }

  Future<void> _openPath(String path) async {
    final gateway = _gatewayController.text.trim();
    final uri = Uri.parse('$_scheme://$gateway$path');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('افتح المتصفح واكتب: $uri')),
        );
      }
    }
  }

  Future<void> _buildSummary() async {
    setState(() {
      _summaryBusy = true;
      _summaryDone = false;
      _scanProgress = null;
      _summary = 'جاري الفحص الكامل المجاني: بينق الراوتر والإنترنت والسرعة والأجهزة المتصلة...';
    });
    final gateway = _gatewayController.text.trim();
    final localIp = await localIpAddress();
    final gatewayPing = await tcpPing(gateway, 80, count: 6);
    final internetPing = await tcpPing('1.1.1.1', 443);
    final download = await measureDownload();
    List<String>? devices;
    if (localIp != null) {
      devices = await scanDevices(localIp, onProgress: (done, total) {
        if (mounted) {
          setState(() {
            _scanProgress = total == 0 ? null : done / total;
            _summary =
                'جاري فحص الأجهزة المتصلة على شبكة ${networkLabel(localIp)}: $done من $total عنوانًا...';
          });
        }
      });
    }
    if (!mounted) return;
    final notes = <String>[];
    if (localIp == null) {
      notes.add('📵 هاتفك غير متصل بشبكة واي فاي محلية؛ اتصل بالراوتر وأعد الفحص.');
    }
    if (gatewayPing.avgMs == null) {
      notes.add(
          '⚠️ الراوتر لا يرد جيدًا: غالبًا بُعد أو حواجز أو ضعف إشارة. قرّب الراوتر لمكان مركزي مرتفع وأعد القياس.');
    } else if (gatewayPing.avgMs! > 50 || gatewayPing.lossPercent > 0) {
      notes.add(
          '⚠️ الاتصال بالراوتر متقطع (بينق ${gatewayPing.avgMs!.toStringAsFixed(0)}ms، فقدان ${gatewayPing.lossPercent.toStringAsFixed(0)}%): السبب المرجح مكان الراوتر أو ازدحام القناة. غيّر القناة من إجراءات الإصلاح أعلاه وقرّب الراوتر.');
    } else {
      notes.add(
          '✅ الاتصال بالراوتر ممتاز (بينق ${gatewayPing.avgMs!.toStringAsFixed(0)}ms)، فالإشارة المحلية ليست المشكلة.');
    }
    if (internetPing.avgMs == null) {
      notes.add(
          '❌ لا إنترنت فعلي رغم الاتصال بالراوتر: جرّب إعادة تشغيل الراوتر، وإن استمر فالمشكلة من المزوّد أو الكيبل/الخط الخارجي.');
    } else if (internetPing.avgMs! > 120 &&
        gatewayPing.avgMs != null &&
        gatewayPing.avgMs! <= 50) {
      notes.add(
          '⚠️ بينق الإنترنت مرتفع (${internetPing.avgMs!.toStringAsFixed(0)}ms) وبينق الراوتر منخفض: المشكلة خارج المنزل غالبًا، من المزوّد أو ازدحام البرج/الخط.');
    }
    if (download != null) {
      if (download < 5) {
        notes.add(
            '🐌 سرعة التنزيل ضعيفة جدًا (${download.toStringAsFixed(1)} Mbps): قارنها باشتراكك، وجرّب قرب الراوتر، ثم تواصل مع المزوّد إن بقيت أقل بكثير.');
      } else if (download < 25) {
        notes.add(
            'ℹ️ سرعة التنزيل متوسطة (${download.toStringAsFixed(1)} Mbps): قد تضعف مع أجهزة كثيرة أو بث متزامن.');
      } else {
        notes.add('🚀 سرعة التنزيل جيدة (${download.toStringAsFixed(1)} Mbps).');
      }
    }
    if (localIp != null) {
      notes.insert(0,
          '📶 الشبكة المفحوصة: ${networkLabel(localIp)} (عنوان هاتفك $localIp، وعنوان الراوتر $gateway). تأكد أنها شبكة راوترك.');
    }
    if (devices != null) {
      final includesRouter = devices.contains(gateway);
      notes.add(devices.length > 15
          ? '👥 ${devices.length} جهازًا يرد على الشبكة${includesRouter ? ' (شاملًا الراوتر نفسه)' : ''}، عدد كبير قد يبطئ الشبكة وقت الذروة. راجع الأجهزة غير المعروفة وغيّر كلمة مرور الواي فاي إن شككت.\nالعناوين: ${devices.join('، ')}'
          : '👥 الأجهزة المتصلة التي ردت على الفحص: ${devices.length} جهازًا${includesRouter ? ' (شاملًا الراوتر نفسه)' : ''}.\nالعناوين: ${devices.isEmpty ? 'لا شيء' : devices.join('، ')}');
      if (devices.isEmpty) {
        notes.add(
            '⚠️ لم يرد أي جهاز على الفحص رغم الاتصال. تأكد أنك على واي فاي الراوتر نفسه لا بيانات الجوال، وأن الشبكة المفحوصة أعلاه هي شبكتك، ثم أعد الفحص. بعض الراوترات تعزل الأجهزة عن بعضها (AP Isolation) فتمنع رؤيتها.');
      }
    }
    setState(() {
      _summaryBusy = false;
      _summaryDone = true;
      _showFixOffer = true;
      _scanProgress = null;
      _summary = notes.join('\n\n');
    });
  }

  @override
  Widget build(BuildContext context) {
    final brand = _brand;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إضافة بيانات الراوتر'),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1A1A1A),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_nameController,
                  'موديل الراوتر أو شركته',
                  Icons.badge, false),
              const SizedBox(height: 12),
              _field(_gatewayController, 'عنوان الراوتر (البوابة)',
                  Icons.router, false),
              const SizedBox(height: 12),
              _field(_usernameController, 'اسم مستخدم إدارة الراوتر (ID)',
                  Icons.person, false),
              const SizedBox(height: 12),
              _field(_passwordController, 'كلمة مرور إدارة الراوتر',
                  Icons.lock, true),
              const SizedBox(height: 8),
              const Text(
                'بيانات إدارة الراوتر تُستخدم داخل التطبيق فقط ولا تُحفظ ولا تُرسل لأي جهة.',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: (_busy || _summaryBusy) ? null : _connectAndFullCheck,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(60),
                ),
                icon: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.black, strokeWidth: 3))
                    : const Icon(Icons.search),
                label: const Text('اتصال وفحص الراوتر (مجانًا)',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _openPath('/'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB8860B),
                  side: const BorderSide(color: Color(0xFFB8860B)),
                  minimumSize: const Size.fromHeight(54),
                ),
                icon: const Icon(Icons.settings),
                label: const Text('فتح صفحة إعدادات الراوتر',
                    style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 16),
              _card(_result, const Color(0xFFFFF8E1)),
              if (brand != null) ...[
                const SizedBox(height: 20),
                Text('إجراءات إصلاح ${brand.name}:',
                    style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...brand.paths.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton.icon(
                      onPressed: () => _openPath(e.value),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB8860B),
                        side: const BorderSide(color: Color(0xFFB8860B)),
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: const Icon(Icons.open_in_browser),
                      label: Text(e.key,
                          style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                ),
                _card(
                  brand.steps.map((s) => '• $s').join('\n') +
                      '\n\nملاحظة: روابط الصفحات قد تختلف حسب الموديل وإصدار النظام؛ إن لم تفتح صفحة معينة افتح الصفحة الرئيسية واتبع الخطوات.',
                  const Color(0xFFF1F4F8),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _summaryBusy ? null : _buildSummary,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(54),
                ),
                icon: _summaryBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.black, strokeWidth: 3))
                    : const Icon(Icons.summarize),
                label: const Text('إعادة الفحص الكامل والملخص (مجانًا)',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              if (_scanProgress != null) ...[
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: _scanProgress,
                  color: const Color(0xFFB8860B),
                  backgroundColor: const Color(0xFFF1F4F8),
                  minHeight: 8,
                ),
              ],
              if (_summary.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('ملخص فحص الراوتر والمشاكل:',
                    style: TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _card(_summary, const Color(0xFFE8F5E9)),
              ],
              if (_summaryDone && _showFixOffer) ...[
                const SizedBox(height: 20),
                Card(
                  color: const Color(0xFFFFF8E1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('هل تريد إصلاح المشاكل؟ 🛠️',
                            style: TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          'الفحص والملخص مجانيان، وإصلاح المشاكل والإعدادات للمشتركين:\n'
                          '• اشتراك شهري: 10 ريال\n'
                          '• اشتراك سنوي: 100 ريال',
                          style: TextStyle(
                              color: Color(0xFF1A1A1A), height: 1.7),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context);
                                  }
                                  widget.onGoSubscribe?.call();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFD700),
                                  foregroundColor: Colors.black,
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                child: const Text('موافق',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(
                                    () => _showFixOffer = false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black54,
                                  side: const BorderSide(
                                      color: Colors.black26),
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                child: const Text('إلغاء',
                                    style: TextStyle(fontSize: 16)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(String text, Color color) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text,
            style: const TextStyle(
                color: Color(0xFF1A1A1A), fontSize: 15, height: 1.7)),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label,
      IconData icon, bool obscure) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        prefixIcon: Icon(icon, color: const Color(0xFFB8860B)),
        filled: true,
        fillColor: const Color(0xFFF1F4F8),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
