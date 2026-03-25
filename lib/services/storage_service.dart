import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFaultImage(File imageFile) async {
    final String fileName =
        'fault_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final Reference ref = _storage.ref().child('faults/$fileName');

    await ref.putFile(imageFile);

    final String downloadUrl = await ref.getDownloadURL();
    return downloadUrl;
  }
}