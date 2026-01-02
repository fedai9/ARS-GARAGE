import 'package:flutter/material.dart';
import 'musteri_sayfasi.dart';
import 'servis_sayfasi.dart';

class GirisSecimi extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blueGrey[900]!, 
              Colors.blueGrey[700]!, 
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.orangeAccent, width: 2),
              ),
              child: Padding(
  padding: const EdgeInsets.all(10.0), 
  child: Image.asset(
    'assets/images/logo.png', 
    height: 100, 
    fit: BoxFit.contain,
  ),
),
            ),
            SizedBox(height: 20),
            
            Text(
              "ARS GARAGE",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 3,
                fontFamily: "Roboto", 
              ),
            ),
            Text(
              "Kaporta & Boya Takip Sistemi",
              style: TextStyle(color: Colors.grey[300], fontSize: 16),
            ),
            SizedBox(height: 60),

            
            _ozelButon(
              context: context,
              icon: Icons.search,
              text: "Müşteri Girişi",
              renk: Colors.white,
              yaziRengi: Colors.blueGrey[900]!,
              sayfa: MusteriSayfasi(),
            ),
            
            SizedBox(height: 20),

            
            _ozelButon(
              context: context,
              icon: Icons.admin_panel_settings,
              text: "Personel Girişi",
              renk: Colors.orange[800]!,
              yaziRengi: Colors.white,
              isPersonel: true,
              sayfa: ServisSayfasi(),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _ozelButon({
    required BuildContext context,
    required IconData icon,
    required String text,
    required Color renk,
    required Color yaziRengi,
    required Widget sayfa,
    bool isPersonel = false,
  }) {
    return SizedBox(
      width: 280,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: renk,
          foregroundColor: yaziRengi,
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: () {
          if (isPersonel) {
            _sifreSor(context, sayfa);
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (context) => sayfa));
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            SizedBox(width: 10),
            Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _sifreSor(BuildContext context, Widget sayfa) {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController _sifreController = TextEditingController();
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Yetkili Girişi"),
          content: TextField(
            controller: _sifreController,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Şifre",
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_sifreController.text == "1234") {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => sayfa));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hatalı Şifre!")));
                }
              },
              child: Text("Giriş"),
            ),
          ],
        );
      },
    );
  }
}