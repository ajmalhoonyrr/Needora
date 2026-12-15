// Flutter 3.47+ marks flutter/material as deprecated in favour of the
// material_ui package, but GetX (GetMaterialApp) is still built on
// flutter/material. Every file imports Material through this one line so
// the switch is a single change once GetX moves over.
// ignore: deprecated_member_use
export 'package:flutter/material.dart';
