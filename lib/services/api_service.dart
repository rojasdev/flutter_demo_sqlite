import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String url = "http://pzf.22b.mytemp.website/appapi/api.php";

  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded['status'] == 'success') {
        final List data = decoded['products'];
        return data.map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception("API returned error");
      }
    } else {
      throw Exception("Failed to load products");
    }
  }
}