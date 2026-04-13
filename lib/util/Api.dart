// util/Api.dart
import 'dart:convert';
import 'package:flutter_application_1/model/Category.dart';
import 'package:flutter_application_1/model/Product.dart';
import 'package:http/http.dart' as http;

class Api {
  static const String baseUrl =
      'http://130.94.22.119:5000/api'; // Use http, not https
  static const String categoryEndpoint = '$baseUrl/showcat/showcategory';
  static const String productEndpoint = '$baseUrl/showpro/showproduct';
  static List<Category> categories = [];
  static List<Product> products = [];

  static Future<bool> getAllCats() async {
    try {
      var url = Uri.parse(categoryEndpoint);
      print("API URL: $url");

      var response = await http.get(url);
      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);

        if (responseData["status"] == "success") {
          var catsList = responseData["data"] as List? ?? [];
          categories = catsList.map((cat) => Category.fromJson(cat)).toList();
          print("Loaded ${categories.length} categories");
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  static Future<bool> getAllProducts() async {
    try {
      var url = Uri.parse(productEndpoint);
      print("API URL: $url");

      var response = await http.get(url);
      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);

        if (responseData["status"] == "success") {
          var productsList = responseData["data"] as List? ?? [];
          
          products = productsList
              .map((prod) => Product.fromJson(prod))
              .toList();
          print("Loaded ${products.length} products");
          return true;
        }

       
      }
      return false;
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  static List<Product> getProductsByTag(String tag) {
    return products.where((product) {
      return product.tags?.toLowerCase().contains(tag.toLowerCase()) ?? false;
    }).toList();
  }

  static List<String> getAllUniqueTags() {
    Set<String> uniqueTags = {};

    for (var product in products) {
      if (product.tags != null && product.tags!.isNotEmpty) {
        // Split tags if they contain commas (e.g., "special promotion, summer sale")
        List<String> tags = product.tags!
            .split(',')
            .map((tag) => tag.trim())
            .toList();
        uniqueTags.addAll(tags);
      }
    }
    return uniqueTags.toList();
  }
}
