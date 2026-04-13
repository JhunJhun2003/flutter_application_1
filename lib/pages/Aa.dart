// Aa.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/util/Api.dart';

class Aa extends StatefulWidget {
  const Aa({super.key});

  @override
  State<Aa> createState() => _AaState();
}

class _AaState extends State<Aa> {
  String? text;
  bool isLoading = true;
  String? errorDetails;

  Future<void> ProductApi() async {
    setState(() {
      isLoading = true;
      errorDetails = null;
    });
    try {
      bool success = await Api.getAllProducts();
      setState(() {
        text = success ? "Products loaded successfully!{products.length}" : "Failed to load products.";
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        text = "Error loading products.";
        errorDetails = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    ProductApi(); // Example tag, change as needed
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: isLoading
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text("Checking API..."),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text ?? "Unknown status",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  if (errorDetails != null) ...[
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        errorDetails!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => ProductApi(),
                    child: const Text("Retry"),
                  ),
                ],
              ),
      ),
    );
  }
}