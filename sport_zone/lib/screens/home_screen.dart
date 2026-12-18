// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoreProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('SPORT ZONE STORE')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111318),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: primary, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ONE-STOP SPORT HUB',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Perlengkapan & Alat Olahraga Original',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Temukan jersey, sepatu olahraga, bola & raket, serta alat fitness untuk mendukung gaya hidup aktif Anda.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Varian Produk'),
                        const SizedBox(height: 6),
                        Text(
                          '${provider.totalProducts}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Stok'),
                        const SizedBox(height: 6),
                        Text(
                          '${provider.totalStock}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Kategori Utama',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.checkroom, color: Color(0xFF0066FF)),
              title: Text('Pakaian & Jersey'),
              subtitle: Text('Kaos dry-fit, jersey latihan, dan celana training.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.directions_run, color: Color(0xFF0066FF)),
              title: Text('Sepatu Olahraga'),
              subtitle: Text('Sepatu lari, badminton, dan aktivitas lapangan.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.sports_tennis, color: Color(0xFF0066FF)),
              title: Text('Bola & Raket'),
              subtitle: Text('Raket badminton, bola basket, dan bola sepak.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.fitness_center, color: Color(0xFF0066FF)),
              title: Text('Alat Fitness & Gym'),
              subtitle: Text('Dumbbell, matras yoga, dan perlengkapan latihan.'),
            ),
          ),
        ],
      ),
    );
  }
}