import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider<Object> profilePhotoProvider(String reference) =>
    reference.startsWith('http') ? NetworkImage(reference) : FileImage(File(reference));

Future<void> evictProfilePhoto(String reference) =>
    FileImage(File(reference)).evict();
