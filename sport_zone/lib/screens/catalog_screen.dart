import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/store_provider.dart';
import '../utils/format_helper.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoreProvider>();
    final products = provider.filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Toko'),
        actions: [
          IconButton(
            tooltip: 'Filter Favorit',
            icon: Icon(
              provider.onlyWishlist ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: provider.toggleOnlyWishlist,
          ),
          PopupMenuButton<SortOption>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            onSelected: provider.setSortOption,
            itemBuilder: (_) => const [
              PopupMenuItem(value: SortOption.newest, child: Text('Terbaru')),
              PopupMenuItem(value: SortOption.priceAsc, child: Text('Harga Termurah')),
              PopupMenuItem(value: SortOption.priceDesc, child: Text('Harga Termahal')),
              PopupMenuItem(value: SortOption.stockDesc, child: Text('Stok Terbanyak')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadProducts(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari produk atau kategori...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: StoreProvider.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = StoreProvider.categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: provider.selectedCategory == category,
                  onSelected: (_) => provider.selectCategory(category),
                );
              },
            ),
          ),
          Expanded(child: _buildList(context, provider, products)),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    StoreProvider provider,
    List<ProductModel> products,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => provider.loadProducts(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (products.isEmpty) {
      return const Center(child: Text('Produk tidak ditemukan.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 84),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final p = products[index];
        final isLowStock = p.stock <= 5;
        final wished = provider.isWishlisted(p.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: IconButton(
              icon: Icon(
                wished ? Icons.favorite : Icons.favorite_border,
                color: wished ? Colors.red : null,
              ),
              onPressed: p.id == null ? null : () => provider.toggleWishlist(p.id!),
            ),
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              '${p.category} • ${p.sizeInfo} • Stok: ${p.stock}${isLowStock ? ' (Menipis)' : ''}',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  FormatHelper.rupiah(p.price),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () {
                    final err = provider.addToCart(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err ?? '${p.name} ditambahkan ke keranjang'),
                      ),
                    );
                  },
                  child: const Text(
                    '+ Keranjang',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(productId: p.id!),
                ),
              );
            },
          ),
        );
      },
    );
  }
}