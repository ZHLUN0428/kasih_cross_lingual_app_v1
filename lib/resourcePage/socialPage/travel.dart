// lib/resourcePage/socialPage/travel.dart
// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'createActivity.dart';

class TravelPage extends StatefulWidget {
  const TravelPage({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  bool isJoinMode = true;
  String? _uid;
  String? _userName;
  late Future<List<Event>> _eventsFuture;

  final TextEditingController nameController  = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  static const String travelBaseUrl = 'http://140.116.245.157:5019/api/travel';
  static const String authBaseUrl   = 'http://140.116.245.157:5019/api/auth';
  static const String userApiUrl    = 'http://140.116.245.157:5019/api/users';

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final uid   = prefs.getString('uid');
    if (uid == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showAuthDialog());
    } else {
      _uid = uid;
      await _fetchUserName();
      _loadEvents();
    }
  }

  Future<void> _fetchUserName() async {
    if (_uid == null) return;
    final resp = await http.get(
      Uri.parse('$userApiUrl/profile?uid=$_uid'),
      headers: {'Content-Type': 'application/json'},
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      setState(() => _userName = data['name'] as String?);
    }
  }

  void _loadEvents() {
    if (_uid != null) {
      _eventsFuture = _fetchJoinedEvents();
    }
  }

  Future<void> _onLogin(String username, String password) async {
    final resp = await http.post(
      Uri.parse('$authBaseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (resp.statusCode == 200) {
      final data  = jsonDecode(resp.body);
      final uid   = data['uid'] as String;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('uid', uid);
      _uid = uid;
      await _fetchUserName();
      _loadEvents();
      Navigator.of(context).pop();
    } else {
      _showMessage('登入失敗：${resp.statusCode}');
    }
  }

  Future<void> _onRegister(String username, String password, String name, String email) async {
    final resp = await http.post(
      Uri.parse('$authBaseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'name':     name,
        'email':    email,
        'photo':    '',
        'birthday': '',
        'studentId':'',
        'gender':   '',
        'className':'',
        'teacher':  ''
      }),
    );
    if (resp.statusCode == 201) {
      final data  = jsonDecode(resp.body);
      final uid   = data['uid'] as String;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('uid', uid);
      _uid = uid;
      await _fetchUserName();
      _loadEvents();
      Navigator.of(context).pop();
      _showMessage('註冊並登入成功');
    } else {
      _showMessage('註冊失敗：${resp.statusCode}');
    }
  }

  Future<List<Event>> _fetchJoinedEvents() async {
    final resp = await http.get(
      Uri.parse('$travelBaseUrl/activities/joined?uid=$_uid'),
    );
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body)['activities'] as List;
      return list.map((e) => Event.fromJson(e)).toList();
    }
    throw Exception('無法取得我的活動: ${resp.statusCode}');
  }

  Future<List<Event>> _fetchAllOpenEvents() async {
    final resp = await http.get(Uri.parse('$travelBaseUrl/activities'));
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body)['activities'] as List;
      return list.map((e) => Event.fromJson(e)).toList();
    }
    throw Exception('無法取得活動列表: ${resp.statusCode}');
  }

  Future<List<Event>> _fetchFilteredOpenEvents() async {
    final all    = await _fetchAllOpenEvents();
    final joined = await _fetchJoinedEvents();
    final joinedIds = joined.map((e) => e.id).toSet();
    final now    = DateTime.now();
    return all.where((ev) {
      final dt = DateTime.parse('${ev.date} ${ev.time}');
      return !joinedIds.contains(ev.id) && dt.isAfter(now) && ev.participantCount > 0;
    }).toList();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('uid');
    setState(() {
      _uid = null;
      _userName = null;
      isJoinMode = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _showAuthDialog());
  }

  @override
  Widget build(BuildContext context) {
    final margin = MediaQuery.of(context).size.width * 0.05;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.person, size: 20),
            const SizedBox(width: 8),
            Text(_userName ?? '訪客'),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => setState(() => isJoinMode = true),
                  child: Text('加入活動',
                      style: TextStyle(color: isJoinMode ? Colors.blue : Colors.grey)),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      isJoinMode = false;
                      _loadEvents();
                    });
                  },
                  child: Text('我的活動',
                      style: TextStyle(color: !isJoinMode ? Colors.blue : Colors.grey)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 16),
        child: isJoinMode ? _buildJoinView() : _buildMyEventsView(),
      ),
      floatingActionButton: isJoinMode
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateActivityPage()),
                ).then((created) {
                  if (created == true) {
                    _loadEvents();
                    setState(() {});
                  }
                });
              },
              child: const Icon(Icons.add),
              tooltip: '創建活動',
            )
          : null,
    );
  }

  /// 加入活動 View
  Widget _buildJoinView() {
    return FutureBuilder<List<Event>>(
      future: _fetchFilteredOpenEvents(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('錯誤：${snap.error}'));
        }
        final events = snap.data!;
        if (events.isEmpty) {
          return const Center(child: Text('目前沒有可加入的活動'));
        }
        return ListView.builder(
          itemCount: events.length,
          itemBuilder: (ctx, idx) {
            final ev = events[idx];
            return InkWell(
              onTap: () => _showEventDetailDialog(ev),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ev.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('類型：${ev.type}'),
                      Text('時間：${ev.date} ${ev.time}'),
                      Text('集合地點：${ev.location}'),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// 我的活動 View
  Widget _buildMyEventsView() {
    return FutureBuilder<List<Event>>(
      future: _eventsFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('錯誤：${snap.error}'));
        }
        final events = snap.data!.where((e) => e.participantCount > 0).toList();
        if (events.isEmpty) {
          return const Center(child: Text('尚未參加任何活動'));
        }
        return ListView.builder(
          itemCount: events.length,
          itemBuilder: (ctx, idx) {
            final ev = events[idx];
            return InkWell(
              onTap: () => _showMyEventDetailDialog(ev),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ev.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('類型：${ev.type}'),
                      Text('時間：${ev.date} ${ev.time}'),
                      Text('集合地點：${ev.location}'),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: () => _performLeave(ev.id),
                          child: const Text('離開活動'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
  /// 詳細資訊 + 「加入活動」按鈕（加入模式）
  void _showEventDetailDialog(Event ev) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ev.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID：${ev.id}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              Text('類型：${ev.type}'),
              Text('時間：${ev.date} ${ev.time}'),
              Text('集合地點：${ev.location}'),
              const SizedBox(height: 8),
              Text('描述：${ev.description}'),
              const SizedBox(height: 8),
              Text('主辦：${ev.hostName} (${ev.hostPhone})'),
              const SizedBox(height: 8),
              Text('參加人數：${ev.participantCount}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('關閉'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showJoinFormDialog(ev.id);
            },
            child: const Text('加入活動'),
          ),
        ],
      ),
    );
  }

  /// 我的活動詳細：僅顯示參加者名單
  void _showMyEventDetailDialog(Event ev) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ev.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID：${ev.id}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              Text('類型：${ev.type}'),
              Text('時間：${ev.date} ${ev.time}'),
              Text('集合地點：${ev.location}'),
              const SizedBox(height: 8),
              Text('描述：${ev.description}'),
              const SizedBox(height: 8),
              Text('主辦：${ev.hostName} (${ev.hostPhone})'),
              const SizedBox(height: 12),
              const Text('參加名單：', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ...ev.participants.map((p) {
                final m = p as Map<String, dynamic>;
                return Text('${m['name']} (${m['phone']})');
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('關閉'),
          ),
        ],
      ),
    );
  }

  /// 加入活動表單
  void _showJoinFormDialog(String eventId) {
    nameController.clear();
    phoneController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('加入活動'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: '姓名'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: '電話'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _performJoin(eventId);
            },
            child: const Text('送出'),
          ),
        ],
      ),
    );
  }

  Future<void> _performJoin(String id) async {
    if (_uid == null) {
      _showAuthDialog();
      return;
    }
    final name  = nameController.text.trim();
    final phone = phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      _showMessage('請輸入姓名及電話');
      return;
    }
    final resp = await http.post(
      Uri.parse('$travelBaseUrl/activities/$id/join'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'uid': _uid, 'name': name, 'phone': phone}),
    );
    if (resp.statusCode == 200) {
      _showMessage(jsonDecode(resp.body)['message']);
      _loadEvents();
      setState(() {});
    } else {
      _showMessage('加入失敗：${resp.statusCode}');
    }
  }

  Future<void> _performLeave(String id) async {
    if (_uid == null) {
      _showAuthDialog();
      return;
    }
    final resp = await http.post(
      Uri.parse('$travelBaseUrl/activities/$id/leave'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'uid': _uid}),
    );
    if (resp.statusCode == 200) {
      _showMessage(jsonDecode(resp.body)['message']);
      _loadEvents();
      setState(() {});
    } else {
      _showMessage('離開失敗：${resp.statusCode}');
    }
  }

  /// 登入／註冊 Dialog
  void _showAuthDialog() {
    final accountCtrl = TextEditingController();
    final pwdCtrl     = TextEditingController();
    final nameCtrl    = TextEditingController();
    final emailCtrl   = TextEditingController();
    bool isRegister   = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(isRegister ? '註冊新帳號' : '請先登入'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: accountCtrl,
                decoration: const InputDecoration(labelText: '帳號'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pwdCtrl,
                decoration: const InputDecoration(labelText: '密碼'),
                obscureText: true,
              ),
              if (isRegister) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '姓名'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => setSt(() => isRegister = !isRegister),
              child: Text(isRegister ? '已有帳號？登入' : '沒有帳號？註冊'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (isRegister) {
                  _onRegister(
                    accountCtrl.text.trim(),
                    pwdCtrl.text.trim(),
                    nameCtrl.text.trim(),
                    emailCtrl.text.trim(),
                  );
                } else {
                  _onLogin(accountCtrl.text.trim(), pwdCtrl.text.trim());
                }
              },
              child: Text(isRegister ? '註冊' : '登入'),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

/// 活動模型
class Event {
  final String id,
      name,
      type,
      date,
      time,
      location,
      description,
      hostName,
      hostPhone;
  final List<dynamic> participants;
  final int participantCount;

  Event({
    required this.id,
    required this.name,
    required this.type,
    required this.date,
    required this.time,
    required this.location,
    required this.description,
    required this.hostName,
    required this.hostPhone,
    required this.participants,
    required this.participantCount,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['activityId'],
        name: json['activityName'],
        type: json['activityType'],
        date: json['meetupDate'],
        time: json['meetupTime'],
        location: json['meetupLocation'],
        description: json['description'] ?? '',
        hostName: json['hostName'],
        hostPhone: json['hostPhone'],
        participants: json['participants'] as List<dynamic>,
        participantCount: (json['participants'] as List).length,
      );
}
