import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ServisProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  bool _yukleniyor = false;
  File? _secilenResim;

  bool get yukleniyor => _yukleniyor;
  File? get secilenResim => _secilenResim;

  
  Future<void> resimSec() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _secilenResim = File(image.path);
      notifyListeners(); 
    }
  }

  
  Future<void> bilgileriGuncelle(String plaka, String durum, String aciklama, BuildContext context) async {
    if (plaka.isEmpty) return;

    _yukleniyor = true;
    notifyListeners(); 

    try {
      String? fotoUrl;

      
      if (_secilenResim != null) {
       
        String dosyaAdi = "${plaka}_${DateTime.now().millisecondsSinceEpoch}.jpg";
        Reference ref = _storage.ref().child('arac_fotolari').child(dosyaAdi);
        UploadTask task = ref.putFile(_secilenResim!);
        TaskSnapshot snapshot = await task;
        fotoUrl = await snapshot.ref.getDownloadURL();
      }

      
      await _firestore.collection('araclar').doc(plaka).set({
        'plaka': plaka,
        'durum': durum,
        'aciklama': aciklama,
        'sonGuncelleme': FieldValue.serverTimestamp(),
        
        if (fotoUrl != null) 'fotograflar': FieldValue.arrayUnion([fotoUrl]),
      }, SetOptions(merge: true)); 

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Kayıt Başarılı!")));
      _secilenResim = null; // Resmi temizle

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    } finally {
      _yukleniyor = false;
      notifyListeners();
    }
  }

 
  Future<void> aracSil(String plaka, BuildContext context) async {
    try {
      
      await _firestore.collection('araclar').doc(plaka).delete();
      
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Araç kaydı başarıyla silindi!"),
          backgroundColor: Colors.red, // Silme işlemi olduğu için kırmızı uyarı
        )
      );
      
      notifyListeners(); 
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Silme sırasında hata oluştu: $e"))
      );
    }
  }
}