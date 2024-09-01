import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CardDialog extends StatefulWidget {
  final String text;
  final String language;
  final String? translation;

  CardDialog({
    required this.text,
    required this.language,
    this.translation,
  });

  @override
  _CardDialogState createState() => _CardDialogState();
}

class _CardDialogState extends State<CardDialog> {
  bool _showTranslation = false; // Default to false

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:Text("DETAILS".tr(),style: TextStyle(fontSize: 24),),
      contentPadding: EdgeInsets.symmetric(horizontal:25.0,vertical: 10),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.translation != null) ...[
            Row(
              children: [
                Spacer(), // Pushes the Switch to the end of the row
                Text('RES_SHOW_TRANSLATION'.tr(), style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14)),
                Transform.scale(
                  scale: 0.88, // Scale down the Switch
                  child: Switch(
                    value: _showTranslation,
                    onChanged: (bool value) {
                      setState(() {
                        _showTranslation = value;
                      });
                    },
                  ),
                )
              ],
            ),
            SizedBox(height: 0.0),
          ],
          Text(widget.text,style: TextStyle(fontSize: 20),),
          if (_showTranslation) ...[
            SizedBox(height: 8.0),
            Text(widget.translation!,style: TextStyle(fontSize: 14),),
          ],
        ],
      ),
      actions: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('RES_SEARCH_NOT_FOUND_CLOSE'.tr()),
          ),
        ),
      ],
    );
  }
}
