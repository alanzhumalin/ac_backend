import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

final sizedBox = SizedBox(
  height: 10,
);

final sizedBoxV2 = SizedBox(
  height: 15,
);
final sizedBoxV3 = SizedBox(
  height: 6,
);

final paddingScreen = EdgeInsets.symmetric(horizontal: 15, vertical: 10);

final textStyleAppbar = TextStyle(fontWeight: FontWeight.bold, fontSize: 17);

final apiUrl = "http://localhost/";

final loading = Center(
    child:
        LoadingAnimationWidget.staggeredDotsWave(color: Colors.blue, size: 30));
