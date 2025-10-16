import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';
import '../translate_page.dart';

class TranslationRecordCard extends StatelessWidget {
  final TranslationRecord record;
  final VoidCallback? onPlay;
  final VoidCallback? onDelete;

  const TranslationRecordCard({
    super.key,
    required this.record,
    this.onPlay,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 語言標籤 (有的話顯示)
          if (record.srcLang != null && record.dstLang != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                "${record.srcLang} → ${record.dstLang}",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          // 原文
          Text(
            record.sourceText,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),

          // 翻譯後
          Text(
            record.translatedText,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 8),

          // 底部工具列（右下角）
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.volume_up, size: 20, color: Colors.red),
                onPressed: onPlay,
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 20, color: Colors.red),
                onPressed: () {
                  Clipboard.setData(
                      ClipboardData(text: record.translatedText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("COPIED".tr())),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: onDelete,
              ),
            ],
          ),

          // 時間戳記 (靠右)
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              DateFormat("yyyy-MM-dd HH:mm").format(record.timestamp),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
