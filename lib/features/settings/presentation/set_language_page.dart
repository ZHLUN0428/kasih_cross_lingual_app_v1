import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/scheduler.dart'; // 為了等待 frame
import 'package:kasih_cross_lingual_app/app/appBar.dart';

class SetLanguagePage extends StatefulWidget {
  const SetLanguagePage({super.key});

  @override
  State<SetLanguagePage> createState() => _SetLanguagePageState();
}

class _SetLanguagePageState extends State<SetLanguagePage> {
  late String _currentLanguageCode;
  bool _applying = false; // ✅ 正在切換中（禁用互動＋顯示遮罩）

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 用 EasyLocalization 的 context 取得目前語言碼
    _currentLanguageCode = context.locale.languageCode;
  }

  Future<void> _applyLocale(Locale locale, String code) async {
    setState(() => _applying = true);

    // 1) 切換語系
    await context.setLocale(locale);

    // 2) 等待 2 個 frame，確保整棵 widget tree 已完成重建（文案已全換）
    await SchedulerBinding.instance.endOfFrame;
    await SchedulerBinding.instance.endOfFrame;

    if (!mounted) return;

    // 3) 更新本地狀態（可選）
    setState(() {
      _currentLanguageCode = code;
      _applying = false;
    });

    // 👉 如果你想在選完就立刻回上一頁並要求重載，也可以直接：
    // if (Navigator.of(context).canPop()) {
    //   Navigator.of(context).pop(true);
    // }
  }

  void _reloadPreviousPage() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop<bool>(true); // 帶 true 回上一頁，提示要重建
    } else {
      // 沒有上一頁就提示一下
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('NO_PREVIOUS_PAGE'.tr(),)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final languages = [
      {
        "code": "zh",
        "locale": const Locale("zh", "TW"),
        "flag": "tw",
        "label": "TRANS_LANGUAGE_ZH".tr(),
      },
      {
        "code": "id",
        "locale": const Locale("id"),
        "flag": "id",
        "label": "TRANS_LANGUAGE_IDN".tr(),
      },
      {
        "code": "en",
        "locale": const Locale("en"),
        "flag": "us",
        "label": "TRANS_LANGUAGE_EN".tr(),
      },
    ];

    return Scaffold(
      appBar: buildAppBar(
        context,
        subtitle: "ACC_HOME_LANG_BTN".tr(), // 副標題：語言
        actions: [
          IconButton(
            tooltip: 'RELOAD_PREV_PAGE'.tr(), // 例如：重新載入上一頁
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _reloadPreviousPage,
          ),
        ],
      ),
      body: Stack(
        children: [
          // ✅ 原本樣式
          ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            itemCount: languages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 18),
            itemBuilder: (context, index) {
              final lang = languages[index];
              return AbsorbPointer( // 切換中禁止點擊
                absorbing: _applying,
                child: RadioListTile<String>(
                  value: lang["code"] as String,
                  groupValue: _currentLanguageCode,
                  onChanged: (val) async {
                    if (val == null || _applying) return;
                    await _applyLocale(lang["locale"] as Locale, val);
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                  activeColor: Colors.deepPurple,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  visualDensity: const VisualDensity(
                    vertical: VisualDensity.minimumDensity,
                  ),
                  title: Row(
                    children: [
                      CircleFlag(lang["flag"] as String, size: 34),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Text(
                          lang["label"] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
          ),

          // ✅ 切換中遮罩
          if (_applying)
            Container(
              color: Colors.black.withOpacity(0.15),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),

      
    );
  }
}
