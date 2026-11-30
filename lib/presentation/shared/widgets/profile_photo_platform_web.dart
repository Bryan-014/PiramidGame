import 'package:flutter/widgets.dart';

ImageProvider<Object> profilePhotoProvider(String reference) => NetworkImage(reference);

Future<void> evictProfilePhoto(String reference) =>
    NetworkImage(reference).evict();
