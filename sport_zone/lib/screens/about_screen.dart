// lib/screens/about_screen.dart
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Sport Zone')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sport Zone',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Menyediakan perlengkapan dan alat olahraga modern dengan identitas hitam tegas dan biru elektrik, mengutamakan produk original serta pelayanan yang membantu.',
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keunggulan Belanja',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('• 100% Produk Original & Berkualitas'),
                  Text('• One-Stop Sport Hub di bawah satu atap'),
                  Text('• Desain & semangat modern untuk gaya hidup aktif'),
                  Text('• Konsultasi ukuran & pilihan perlengkapan yang tepat'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}