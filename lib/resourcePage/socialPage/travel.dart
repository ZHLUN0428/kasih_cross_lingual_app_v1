// lib/resourcePage/socialPage/travel.dart
// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'createActivity.dart';
import 'package:easy_localization/easy_localization.dart';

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
      _showMessage('${'RES_SOCIAL_PAGE_LOGIN_FAILED'.tr()} ${resp.statusCode}');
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
      _showMessage('RES_SOCIAL_PAGE_REGISTER_SUCCESS'.tr());
    } else {
      _showMessage('${'RES_SOCIAL_PAGE_REGISTER_FAILED'.tr()} ${resp.statusCode}');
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
    throw Exception('${'RES_SOCIAL_PAGE_FETCH_MY_EVENTS_FAILED'.tr()} ${resp.statusCode}');
  }

  Future<List<Event>> _fetchAllOpenEvents() async {
    final resp = await http.get(Uri.parse('$travelBaseUrl/activities'));
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body)['activities'] as List;
      return list.map((e) => Event.fromJson(e)).toList();
    }
    throw Exception('${'RES_SOCIAL_PAGE_FETCH_EVENTS_FAILED'.tr()} ${resp.statusCode}');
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
            Text(_userName ?? 'RES_SOCIAL_PAGE_GUEST'.tr()),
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
                  child: Text('RES_SOCIAL_PAGE_JOIN_EVENT'.tr(),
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
                  child: Text('RES_SOCIAL_PAGE_MY_EVENTS'.tr(),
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
              tooltip: 'RES_SOCIAL_PAGE_CREATE_EVENT'.tr(),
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
          return Center(child: Text('${'RES_SOCIAL_PAGE_ERROR'.tr()} ${snap.error}'));
        }
        final events = snap.data!;
        if (events.isEmpty) {
          return Center(child: Text('RES_SOCIAL_PAGE_NO_EVENTS_AVAILABLE'.tr()));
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
                      Text('${'RES_SOCIAL_PAGE_TYPE'.tr()} ${ev.type}'),
                      Text('${'RES_SOCIAL_PAGE_TIME'.tr()} ${ev.date} ${ev.time}'),
                      Text('${'RES_SOCIAL_PAGE_LOCATION_MEETING'.tr()} ${ev.location}'),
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
          return Center(child: Text('${'RES_SOCIAL_PAGE_ERROR'.tr()} ${snap.error}'));
        }
        final events = snap.data!.where((e) => e.participantCount > 0).toList();
        if (events.isEmpty) {
          return Center(child: Text('RES_SOCIAL_PAGE_NO_EVENTS_JOINED'.tr()));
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
                      Text('${'RES_SOCIAL_PAGE_TYPE'.tr()} ${ev.type}'),
                      Text('${'RES_SOCIAL_PAGE_TIME'.tr()} ${ev.date} ${ev.time}'),
                      Text('${'RES_SOCIAL_PAGE_LOCATION_MEETING'.tr()} ${ev.location}'),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: () => _performLeave(ev.id),
                          child: Text('RES_SOCIAL_PAGE_LEAVE_EVENT'.tr()),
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
              Text('${'RES_SOCIAL_PAGE_TYPE'.tr()} ${ev.type}'),
              Text('${'RES_SOCIAL_PAGE_TIME'.tr()} ${ev.date} ${ev.time}'),
              Text('${'RES_SOCIAL_PAGE_LOCATION_MEETING'.tr()} ${ev.location}'),
              const SizedBox(height: 8),
              Text('${'RES_SOCIAL_PAGE_DESCRIPTION'.tr()} ${ev.description}'),
              const SizedBox(height: 8),
              Text('${'RES_SOCIAL_PAGE_ORGANIZER'.tr()} ${ev.hostName} (${ev.hostPhone})'),
              const SizedBox(height: 8),
              Text('${'RES_SOCIAL_PAGE_PARTICIPANTS'.tr()} ${ev.participantCount}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('RES_SOCIAL_PAGE_CLOSE'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showJoinFormDialog(ev.id);
            },
            child: Text('RES_SOCIAL_PAGE_JOIN_EVENT'.tr()),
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
              Text('${'RES_SOCIAL_PAGE_TYPE'.tr()} ${ev.type}'),
              Text('${'RES_SOCIAL_PAGE_TIME'.tr()} ${ev.date} ${ev.time}'),
              Text('${'RES_SOCIAL_PAGE_LOCATION_MEETING'.tr()} ${ev.location}'),
              const SizedBox(height: 8),
              Text('${'RES_SOCIAL_PAGE_DESCRIPTION'.tr()} ${ev.description}'),
              const SizedBox(height: 8),
              Text('${'RES_SOCIAL_PAGE_ORGANIZER'.tr()} ${ev.hostName} (${ev.hostPhone})'),
              const SizedBox(height: 12),
              Text('RES_SOCIAL_PAGE_PARTICIPANT_LIST'.tr(), style: TextStyle(fontWeight: FontWeight.bold)),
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
            child: Text('RES_SOCIAL_PAGE_CLOSE'.tr()),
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
        title: Text('RES_SOCIAL_PAGE_JOIN_EVENT'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_NAME'.tr()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_PHONE'.tr()),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('RES_SOCIAL_PAGE_CANCEL'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _performJoin(eventId);
            },
            child: Text('RES_SOCIAL_PAGE_SUBMIT'.tr()),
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
      _showMessage('RES_SOCIAL_PAGE_ENTER_NAME_PHONE'.tr());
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
      _showMessage('${'RES_SOCIAL_PAGE_JOIN_FAILED'.tr()} ${resp.statusCode}');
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
      _showMessage('${'RES_SOCIAL_PAGE_LEAVE_FAILED'.tr()} ${resp.statusCode}');
    }
  }

  /// 登入／註冊 Dialog
  void _showAuthDialog() {
    final accountCtrl = TextEditingController();
    final pwdCtrl     = TextEditingController();
    final nameCtrl    = TextEditingController();
    final emailCtrl   = TextEditingController();
    emailCtrl.text    = 'user@gmail.com';
    bool isRegister   = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(isRegister ? 'RES_SOCIAL_PAGE_REGISTER_NEW_ACCOUNT'.tr() : 'RES_SOCIAL_PAGE_PLEASE_LOGIN'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: accountCtrl, 
                decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_USERNAME'.tr()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pwdCtrl,
                decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_PASSWORD'.tr()),
                obscureText: true,
              ),
              if (isRegister) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_NAME'.tr()),
                ),
                // const SizedBox(height: 8),
                // TextField(
                //   controller: emailCtrl,
                //   decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_EMAIL'.tr()),
                // ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => setSt(() => isRegister = !isRegister),
              child: Text(isRegister ? 'RES_SOCIAL_PAGE_ALREADY_HAVE_ACCOUNT'.tr() : 'RES_SOCIAL_PAGE_NO_ACCOUNT_REGISTER'.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('RES_SOCIAL_PAGE_CANCEL'.tr()),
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
              child: Text(isRegister ? 'RES_SOCIAL_PAGE_REGISTER'.tr() : 'RES_SOCIAL_PAGE_LOGIN'.tr()),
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
