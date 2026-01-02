import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 
import 'package:url_launcher/url_launcher.dart'; 

class MusteriSayfasi extends StatefulWidget {
  @override
  _MusteriSayfasiState createState() => _MusteriSayfasiState();
}

class _MusteriSayfasiState extends State<MusteriSayfasi> {
  final TextEditingController _plakaController = TextEditingController();
  String _arananPlaka = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Araç Sorgulama")),
      body: Column(
        children: [
          
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blueGrey[900],
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: TextField(
              controller: _plakaController,
              style: TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: "PLAKA (Örn: 06ARS06)",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(
                  icon: Icon(Icons.arrow_forward_ios, color: Colors.orange[800]),
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    setState(() => _arananPlaka = _plakaController.text.toUpperCase().replaceAll(" ", ""));
                  },
                ),
              ),
              onChanged: (val) {
                _plakaController.value = TextEditingValue(text: val.toUpperCase(), selection: _plakaController.selection);
              },
            ),
          ),
          
          Expanded(
            child: _arananPlaka.isEmpty
                ? Center(child: Opacity(opacity: 0.5, child: Icon(Icons.car_crash, size: 100, color: Colors.grey)))
                : StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection('araclar').doc(_arananPlaka).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return Text("Hata oluştu");
                      if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
                      
                      if (!snapshot.hasData || !snapshot.data!.exists) {
                        return Center(child: Text("Bu plakaya ait kayıt bulunamadı.", style: TextStyle(fontSize: 18)));
                      }

                      var veri = snapshot.data!.data() as Map<String, dynamic>;

                      
                      String tarihBilgisi = "Tarih Yok";
                      if (veri['sonGuncelleme'] != null) {
                        DateTime tarih = (veri['sonGuncelleme'] as Timestamp).toDate();
                        tarihBilgisi = DateFormat('dd.MM.yyyy - HH:mm').format(tarih);
                      }

                      return ListView(
                        padding: EdgeInsets.all(20),
                        children: [
                          Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  Text("PLAKA", style: TextStyle(color: Colors.grey)),
                                  Text(veri['plaka'], style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                                  Divider(),
                                  
                                  
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                    decoration: BoxDecoration(color: _durumRengiVer(veri['durum']), borderRadius: BorderRadius.circular(20)),
                                    child: Column(
                                      children: [
                                        Text(veri['durum'], style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                        SizedBox(height: 5),
                                        Text("Son Güncelleme: $tarihBilgisi", style: TextStyle(color: Colors.white70, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  
                                  Align(alignment: Alignment.centerLeft, child: Text("AÇIKLAMA:", style: TextStyle(fontWeight: FontWeight.bold))),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(10),
                                    color: Colors.grey[100],
                                    child: Text(veri['aciklama'] ?? "Açıklama girilmemiş."),
                                  ),

                                  
                                  if (veri['fotograflar'] != null) ...[
                                    SizedBox(height: 10),
                                    ...(veri['fotograflar'] as List).map((url) => Image.network(url, height: 150)).toList()
                                  ]
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 30),
                          
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _iletisimButonu(Icons.call, "Hemen Ara", Colors.green, "tel:+905349869466"),
                              _iletisimButonu(Icons.message, "WhatsApp", Colors.green[800]!, "https://wa.me/905349869466?text=Aracım%20hakkında%20bilgi%20almak%20istiyorum"),
                            ],
                          )
                        ],
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }

  Widget _iletisimButonu(IconData icon, String label, Color renk, String link) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: renk),
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: TextStyle(color: Colors.white)),
      onPressed: () async {
        final Uri url = Uri.parse(link);
        if (!await launchUrl(url)) {
          throw Exception('Link açılamadı $url');
        }
      },
    );
  }

  Color _durumRengiVer(String? durum) {
    if (durum == null) return Colors.grey;
    if (durum.contains("Teslim")) return Colors.green;
    if (durum.contains("Boya") || durum.contains("Fırın")) return Colors.orange;
    return Colors.blue;
  }
}