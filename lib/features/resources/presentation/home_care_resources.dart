import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/PDF_viewer_page.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/send_analytics_function.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';

enum CareType { daily, wound, dementia }

class HomeCareResources extends StatefulWidget {
  const HomeCareResources({super.key, this.initialOpen});

  /// 若指定，載入完成後會自動開啟對應 PDF（或彈出語言選擇）
  final CareType? initialOpen;

  @override
  State<HomeCareResources> createState() => _HomeCareResourcesState();
}

class _HomeCareResourcesState extends State<HomeCareResources> {
  String dailyCarePdf = "";
  String woundCarePdf = "";
  String dementiaCareZhPdf = "";
  String dementiaCareIdPdf = "";

  bool _autoTried = false; // 避免重複觸發

  @override
  void initState() {
    super.initState();

    fromAsset('assets/resource/daily_care.pdf', 'daily_care.pdf').then((f) {
      if (!mounted) return;
      setState(() {
        dailyCarePdf = f.path;
      });
      _maybeAutoOpen();
    });
    fromAsset('assets/resource/wound_care.pdf', 'wound_care.pdf').then((f) {
      if (!mounted) return;
      setState(() {
        woundCarePdf = f.path;
      });
      _maybeAutoOpen();
    });
    fromAsset('assets/resource/dementia_care_zh.pdf', 'dementia_care_zh.pdf').then((f) {
      if (!mounted) return;
      setState(() {
        dementiaCareZhPdf = f.path;
      });
      _maybeAutoOpen();
    });
    fromAsset('assets/resource/dementia_care.pdf', 'dementia_care.pdf').then((f) {
      if (!mounted) return;
      setState(() {
        dementiaCareIdPdf = f.path;
      });
      _maybeAutoOpen();
    });
  }

  void _maybeAutoOpen() {
    if (_autoTried || widget.initialOpen == null) return;

    switch (widget.initialOpen!) {
      case CareType.daily:
        if (dailyCarePdf.isNotEmpty) {
          _autoTried = true;
          _openPdf(dailyCarePdf);
        }
        break;
      case CareType.wound:
        if (woundCarePdf.isNotEmpty) {
          _autoTried = true;
          _openPdf(woundCarePdf);
        }
        break;
      case CareType.dementia:
        if (dementiaCareZhPdf.isNotEmpty || dementiaCareIdPdf.isNotEmpty) {
          _autoTried = true;
          _showDementiaLangPicker();
        }
        break;
    }
  }

  void _openPdf(String path) {
    final regExp = RegExp(r'\/([a-zA-Z0-9_]+)\.pdf$');
    final tag = regExp.firstMatch(path)?.group(1) ?? 'unknown';
    sendAnalytic('居家照護', 'language', tag);

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PDFScreen(path: path)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contextHeight = MediaQuery.of(context).size.height;

    final items = <_HomeCareItem>[
      _HomeCareItem(
        title: "HOME_DAILY_CARE_TXT".tr(),
        path: dailyCarePdf,
        bgImage: 'assets/backgrounds/general_caring.png',
      ),
      _HomeCareItem(
        title: "HOME_WOUND_CARE_TXT".tr(),
        path: woundCarePdf,
        bgImage: 'assets/backgrounds/wound_care.jpg',
      ),
      _HomeCareItem(
        title: "HOME_DEMENTIA_CARE_TXT".tr(),
        isDementia: true,
        bgImage: 'assets/backgrounds/taking_care.png',
      ),
    ];

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_MAIN_CARE".tr()),
      resizeToAvoidBottomInset: false,
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(height: contextHeight * 0.01),
        itemBuilder: (context, index) {
          final it = items[index];
          return _buildListItem(
            title: it.title,
            path: it.path,
            isDementia: it.isDementia,
            bgImage: it.bgImage,
          );
        },
      ),
    );
  }

  Widget _buildListItem({
    required String title,
    String? path,
    required String bgImage,
    bool isDementia = false,
  }) {
    final contextHeight = MediaQuery.of(context).size.height;
    final contextWidth = MediaQuery.of(context).size.width;
    final textScale = MediaQuery.of(context).textScaler.scale(1);
    final bool enabled = isDementia || (path != null && path!.isNotEmpty);

    return Container(
      margin: EdgeInsets.only(
        top: contextHeight * 0.02,
        left: contextWidth * 0.05,
        right: contextWidth * 0.05,
      ),
      height: 120,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          splashFactory: InkSparkle.splashFactory,
          backgroundColor: Colors.white,
          foregroundColor: Colors.red[100],
          padding: EdgeInsets.zero,
        ),
        onPressed: !enabled
            ? null
            : () async {
                if (isDementia) {
                  await _showDementiaLangPicker();
                  return;
                }
                _openPdf(path!);
              },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(bgImage, fit: BoxFit.cover),
              Container(color: Colors.black.withOpacity(0.25)),
              Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24 / textScale,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    shadows: const [
                      Shadow(blurRadius: 4, offset: Offset(0, 2), color: Colors.black54),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDementiaLangPicker() async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('中文'),
                onTap: () {
                  if (dementiaCareZhPdf.isEmpty) return;
                  Navigator.pop(context);
                  _openPdf(dementiaCareZhPdf);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Bahasa Indonesia'),
                onTap: () {
                  if (dementiaCareIdPdf.isEmpty) return;
                  Navigator.pop(context);
                  _openPdf(dementiaCareIdPdf);
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }
}

class _HomeCareItem {
  final String title;
  final String? path;
  final bool isDementia;
  final String bgImage;

  _HomeCareItem({
    required this.title,
    this.path,
    this.isDementia = false,
    required this.bgImage,
  });
}
