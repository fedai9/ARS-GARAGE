import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servis_provider.dart';

class ServisSayfasi extends StatefulWidget {
  @override
  _ServisSayfasiState createState() => _ServisSayfasiState();
}

class _ServisSayfasiState extends State<ServisSayfasi> {
  final TextEditingController _plakaController = TextEditingController();
  final TextEditingController _aciklamaController = TextEditingController();
  
  
  String _secilenDurum = "Sıraya Alındı";
  final List<String> _durumlar = [
    "Sıraya Alındı",
    "Parça Bekleniyor",
    "Kaporta İşleminde",
    "Boyada",
    "Fırında",
    "Pasta Cila",
    "Teslime Hazır"
  ];

  @override
  Widget build(BuildContext context) {
    
    final servisProvider = Provider.of<ServisProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Servis Yetkili Paneli"), backgroundColor: Colors.redAccent),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            TextField(
              controller: _plakaController,
              decoration: InputDecoration(
                labelText: "Plaka (Örn: 06ARS06)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.car_rental),
              ),
              
              onChanged: (val) {
                _plakaController.value = TextEditingValue(
                    text: val.toUpperCase(),
                    selection: _plakaController.selection);
              },
            ),
            SizedBox(height: 20),

            
            DropdownButtonFormField<String>(
              value: _secilenDurum,
              decoration: InputDecoration(labelText: "Araç Durumu", border: OutlineInputBorder()),
              items: _durumlar.map((String durum) {
                return DropdownMenuItem<String>(
                  value: durum,
                  child: Text(durum),
                );
              }).toList(),
              onChanged: (val) => setState(() => _secilenDurum = val!),
            ),
            SizedBox(height: 20),

            
            TextField(
              controller: _aciklamaController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Yapılan İşlemler / Notlar",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),

            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => servisProvider.resimSec(),
                    icon: Icon(Icons.camera_alt),
                    label: Text("Fotoğraf Ekle"),
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15)),
                  ),
                ),
              ],
            ),
            
            
            if (servisProvider.secilenResim != null)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Image.file(servisProvider.secilenResim!, height: 150),
              ),

            SizedBox(height: 30),

            
            servisProvider.yukleniyor
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: () {
                      servisProvider.bilgileriGuncelle(
                        _plakaController.text,
                        _secilenDurum,
                        _aciklamaController.text,
                        context
                      );
                    },
                    child: Text("GÜNCELLE & KAYDET", style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),

            SizedBox(height: 30),
            Divider(thickness: 2),
            SizedBox(height: 10),

            
            TextButton.icon(
              icon: Icon(Icons.delete_forever, size: 28, color: Colors.red),
              label: Text("Bu Kaydı Sil", style: TextStyle(color: Colors.red, fontSize: 16)),
              onPressed: () {
                if (_plakaController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Önce silinecek plakayı yazın.")));
                  return;
                }

                
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text("Kaydı Sil?"),
                    content: Text("${_plakaController.text} plakalı aracı silmek istediğinize emin misiniz? Bu işlem geri alınamaz."),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx), 
                        child: Text("İptal"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx); 
                          
                          
                          servisProvider.aracSil(_plakaController.text, context);
                          
                          
                          setState(() {
                             _plakaController.clear();
                             _aciklamaController.clear();
                          });
                        },
                        child: Text("SİL", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}