import 'package:flutter/services.dart';

void enterFullscreen() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
void exitFullscreen() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
