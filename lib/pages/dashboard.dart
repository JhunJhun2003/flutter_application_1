import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/AccountPage.dart';
import 'package:flutter_application_1/pages/CartPage.dart';
import 'package:flutter_application_1/pages/ShopPage.dart';
import 'package:flutter_application_1/pages/cp.dart';
// At the top of dashboard.dart
import 'package:flutter_application_1/util/Api.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        await http.post(
          Uri.parse('http://127.0.0.1:8000/api/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }

      await prefs.clear();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
          (route) => false,
        );
      }
    } catch (e) {
      print('Logout error: $e');
      if (mounted) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
          (route) => false,
        );
      }
    }
  }

  String? text;
  bool isLoading = true;
  String? errorDetails;

  Future<void> CategoryApi() async {
    setState(() {
      isLoading = true;
      errorDetails = null;
    });

    try {
      bool cats = await Api.getAllCats();

      setState(() {
        if (cats) {
          text = "API Check Passed!\nFound ${Api.categories.length} categories";
        } else {
          text = "Update Your Application!";
          errorDetails = "API returned false. Check console for details.";
        }
      });
    } catch (e) {
      setState(() {
        text = "Update Your Application!";
        errorDetails = "Error: $e";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> ProductApi() async {
    setState(() {
      isLoading = true;
      errorDetails = null;
    });

    try {
      bool success = await Api.getAllProducts();
      setState(() {
        text = success
            ? "Products loaded successfully!{products.length}"
            : "Failed to load products.";
      });
    } catch (e) {
      setState(() {
        text = "Error loading products.";
        errorDetails = e.toString();
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    CategoryApi();
    ProductApi();
  }

  int currentPageIndex = 0;
  final pages = [
    Dashboard(),
    ShopPage(),
    Cp(),
    CartPage(),
    AccountPage()
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(255, 13, 27, 42),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: currentPageIndex,
        onTap: (index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Shop"),
          BottomNavigationBarItem(icon: Icon(Icons.class_), label: "Classes"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Cart",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
      // bottomNavigationBar: _bottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              SizedBox(height: 5),
              _searchBar(),
              _banner(),
              _section("Categories"),
              _categories(),
              Divider(),
              _section("Happy Hour Sales"),
              _HappyHourSalesCards(),
              Divider(),
              _section("Special Promotion"),
              _SpecialPromotionCards(),
              _section("New Arrival"),
              _gridCards(),
              _section("Hot Item"),
              _gridCards(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      color: const Color.fromARGB(255, 13, 27, 42),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 30,
            child: Image.asset('assets/images/logo1.png', fit: BoxFit.contain),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.language, color: Colors.white),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.notifications_none, color: Colors.white),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.shopping_cart_outlined, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: TextField(
        style: const TextStyle(color: Colors.white),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          hintText: "What are you looking for ?",
          hintStyle: TextStyle(fontFamily: 'Custom', color: Colors.white),
          filled: true,
          fillColor: Color.fromARGB(255, 13, 27, 42),
          suffixIcon: const Icon(Icons.search),
          suffixIconColor: Colors.white,
          // suffixIcon: const Icon(Icons.tune),
          // suffixIconColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      height: 180,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.amber,
        image: DecorationImage(
          image: AssetImage("assets/images/Group1208.png"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        title,
        style: const TextStyle(
          color: Color.fromARGB(255, 13, 27, 42),
          fontWeight: FontWeight.w900,
          fontFamily: 'Custom',
        ),
      ),
    );
  }

  // Widget _categories() {
  //   final categories = [
  //     {"image": "assets/images/badminton1.png", "name": "Badminton"},
  //     {"image": "assets/images/basketball.png", "name": "Basketball"},
  //     {"image": "assets/images/boxing.png", "name": "Boxing"},
  //     {"image": "assets/images/golf.jpg", "name": "Golf"},
  //     {"image": "assets/images/football.png", "name": "Football"},
  //     {"image": "assets/images/tennis_catagory.png", "name": "Tennis"},
  //   ];

  Widget _categories() {
    // Use API categories instead of static data
    final categories = Api.categories;

    if (categories.isEmpty) {
      return const Center(child: Text('No categories available'));
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final item = categories[index]; // Category object

          return Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              children: [
                // Circle Image
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromARGB(255, 13, 27, 42),
                  ),
                  child: item.imageUrl != null
                      ? Image.network(
                          item.imageUrl!, // Use .imageUrl for API
                          width: 30,
                          height: 30,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.error,
                              size: 30,
                              color: Colors.red,
                            );
                          },
                        )
                      : const Icon(Icons.sports, size: 30, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  item.name ?? 'Unknown', // Use .name for API
                  style: const TextStyle(
                    color: Color.fromARGB(255, 13, 27, 42),
                    fontFamily: 'Custom',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _HappyHourSalesCards() {
    final products = Api.products;

    if (products.isEmpty) {
      return const Center(child: Text('No products available'));
    }

    // Filter products that have 'happy hour sales' in their tags
    final happyHourProducts = products.where((product) {
      return product.tags?.toLowerCase().contains("happy hour sales") ?? false;
    }).toList();

    if (happyHourProducts.isEmpty) {
      return const Center(
        child: Text('No products with "happy hour sales" tag available'),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      height: 190,
      color: const Color.fromARGB(255, 13, 27, 42),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: happyHourProducts.length, // Use actual count
        itemBuilder: (context, index) {
          final product = happyHourProducts[index]; // Get actual product

          return Container(
            width: 140,
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Expanded(
                  child: product.images != null
                      ? ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            product.images!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image, size: 80);
                            },
                          ),
                        )
                      : const Icon(Icons.image, size: 80),
                ),

                // Product Name
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    product.productName ?? 'Unknown Product',
                    style: const TextStyle(fontSize: 12, fontFamily: 'Custom'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Product Price
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${product.price ?? '0'} Ks',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Custom',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _SpecialPromotionCards() {
    final products = Api.products;

    if (products.isEmpty) {
      return const Center(child: Text('No products available'));
    }

    // Filter products that have 'special promotion' in their tags
    final specialPromotionProducts = products.where((product) {
      return product.tags?.toLowerCase().contains("special promotion") ?? false;
    }).toList();

    if (specialPromotionProducts.isEmpty) {
      return const Center(
        child: Text('No products with "special promotion" tag available'),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      height: 190,
      color: const Color.fromARGB(255, 13, 27, 42),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: specialPromotionProducts.length, // Use actual count
        itemBuilder: (context, index) {
          final product = specialPromotionProducts[index]; // Get actual product

          return Container(
            width: 140,
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Expanded(
                  child: product.images != null
                      ? ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            product.images!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image, size: 80);
                            },
                          ),
                        )
                      : const Icon(Icons.image, size: 80),
                ),

                // Product Name
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    product.productName ?? 'Unknown Product',
                    style: const TextStyle(fontSize: 12, fontFamily: 'Custom'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Product Price
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${product.price ?? '0'} Ks',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Custom',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _gridCards() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: BoxBorder.all(color: Colors.black, width: 2),
          ),
          child: Column(
            children: const [
              Expanded(child: Icon(Icons.image, size: 80)),
              Padding(
                padding: EdgeInsets.all(6),
                child: Text(
                  "Badminton Shuttlecock",
                  style: TextStyle(fontSize: 12, fontFamily: 'Custom'),
                ),
              ),
              Text(
                "35,000 Ks",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Custom',
                ),
              ),
              SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }
}
