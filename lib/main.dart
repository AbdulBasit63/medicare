import 'package:flutter/material.dart';

import 'app/injection_container.dart';
import 'app/medicare_app.dart';

void main() {
  initializeDependencies();
  runApp(const MediCareApp());
}
