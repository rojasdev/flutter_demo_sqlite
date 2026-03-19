import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/db_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadLocalProducts();
  }

  Future<void> loadLocalProducts() async {
    final data = await DBHelper.getProducts();
    setState(() {
      products = data;
    });
  }

  Future<void> fetchAndSave() async {
    setState(() => isLoading = true);

    try {
      final apiProducts = await ApiService.fetchProducts();
      await DBHelper.insertProducts(apiProducts);
      await loadLocalProducts();

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Synced from API")),
      );
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  Future<void> clearData() async {
    await DBHelper.clearProducts();
    await loadLocalProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products (SQLite Demo)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: clearData,
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchAndSave,
        child: const Icon(Icons.download),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(child: Text("No data. Tap download button."))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text("₱${product.price}"),
                    );
                  },
                ),
    );
  }
}