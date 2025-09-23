import 'package:flutter/material.dart';

PreferredSizeWidget buildAppBar(BuildContext context, {
  String subtitle = "",
  List<Widget>? actions,
}) {
  final double contextHeight = MediaQuery.of(context).size.height;
  final double appbarHeight = contextHeight * 0.08;
  var titleHeight = appbarHeight - (subtitle.isEmpty ? 0 : 4 + MediaQuery.of(context).textScaler.scale(14));

  return AppBar(
    centerTitle: true,
    backgroundColor: Colors.red,
    toolbarHeight: appbarHeight,
    elevation: 0,
    title: Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 26),
          child: Image.asset(
            "assets/backgrounds/KasihLogo.png",
            fit: BoxFit.contain,
          ),
        ),
        if (subtitle.isNotEmpty)
          const SizedBox(height: 4),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: TextStyle(fontSize: MediaQuery.of(context).textScaler.scale(14), color: Colors.white70),
          ),
      ],
    ),
    actions: actions ?? [],
  );
}
