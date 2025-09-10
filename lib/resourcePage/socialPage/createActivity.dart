// lib/resourcePage/socialPage/createActivity.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

class CreateActivityPage extends StatefulWidget {
  const CreateActivityPage({Key? key}) : super(key: key);

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {
  final TextEditingController _nameController        = TextEditingController();
  final TextEditingController _typeController        = TextEditingController();
  final TextEditingController _locationController    = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _hostNameController    = TextEditingController();
  final TextEditingController _hostPhoneController   = TextEditingController();

  DateTime?   _selectedDate;
  TimeOfDay?  _selectedTime;

  static const String travelBaseUrl = 'http://140.116.245.157:5019/api/travel';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('RES_SOCIAL_PAGE_CREATE_EVENT'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_EVENT_NAME'.tr()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _typeController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_EVENT_TYPE'.tr()),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text(_selectedDate == null
                  ? 'RES_SOCIAL_PAGE_SELECT_DATE'.tr()
                  : DateFormat('yyyy-MM-dd').format(_selectedDate!)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 6),
            ListTile(
              title: Text(_selectedTime == null
                  ? 'RES_SOCIAL_PAGE_SELECT_TIME'.tr()
                  : _selectedTime!.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_LOCATION'.tr()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_DESCRIPTION_OPTIONAL'.tr()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hostNameController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_ORGANIZER_NAME'.tr()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hostPhoneController,
              decoration: InputDecoration(labelText: 'RES_SOCIAL_PAGE_ORGANIZER_PHONE'.tr()),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text('RES_SOCIAL_PAGE_CREATE_EVENT'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 1),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
    );
    if (t != null) setState(() => _selectedTime = t);
  }

  Future<void> _submit() async {
    final title       = _nameController.text.trim();
    final type        = _typeController.text.trim();
    final location    = _locationController.text.trim();
    final description = _descriptionController.text.trim();
    final hostName    = _hostNameController.text.trim();
    final hostPhone   = _hostPhoneController.text.trim();
    if ([
      title, type, location, hostName, hostPhone
    ].any((s) => s.isEmpty) ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('RES_SOCIAL_PAGE_FILL_REQUIRED'.tr())));
      return;
    }

    // 轉換 TimeOfDay -> "HH:mm" 24 小時格式
    final hour   = _selectedTime!.hour;
    final minute = _selectedTime!.minute;
    final formattedTime = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    final prefs = await SharedPreferences.getInstance();
    final uid   = prefs.getString('uid');
    if (uid == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('RES_SOCIAL_PAGE_LOGIN_FIRST'.tr())));
      return;
    }

    final body = {
      'uid': uid,
      'activityName':   title,
      'activityType':   type,
      'meetupDate':     DateFormat('yyyy-MM-dd').format(_selectedDate!),
      'meetupTime':     formattedTime,   // <-- 使用 24 小時格式
      'meetupLocation': location,
      'description':    description,
      'hostName':       hostName,
      'hostPhone':      hostPhone,
    };

    final resp = await http.post(
      Uri.parse('$travelBaseUrl/activities'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    // 接受所有 2xx 都視為成功
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${'RES_SOCIAL_PAGE_CREATION_FAILED'.tr()} ${resp.statusCode}')));
    }
  }
}
