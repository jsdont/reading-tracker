import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'profile_photo_state.dart';

class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key, required this.prefs});

  final SharedPreferencesAsync prefs;

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}
