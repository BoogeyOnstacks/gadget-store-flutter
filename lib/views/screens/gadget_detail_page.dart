import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';

// Colors
final Color purple = const Color(0xFF7A2BBE);
final Color darkBg = const Color(0xFF1A1A1D);
final Color cardBg = const Color(0xFF29292E);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    GadgetsPage(),
    ProfilePage(),
    SettingsPage(),
  ];

  final List<String> _titles = [
    "Dashboard",
    "Gadgets",
    "Profile",
    "Settings",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        height: 60,
        backgroundColor: Colors.transparent,
        color: purple,
        buttonBackgroundColor: Colors.white,
        animationDuration: const Duration(milliseconds: 400),
        items: const [
          Icon(Icons.dashboard, size: 30, color: Colors.black),
          Icon(Icons.devices_other, size: 30, color: Colors.black),
          Icon(Icons.person, size: 30, color: Colors.black),
          Icon(Icons.settings, size: 30, color: Colors.black),
        ],
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

//
// SETTINGS PAGE
//
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text("Settings",
            style: TextStyle(
                fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        SettingTile(icon: Icons.palette, title: "Theme"),
        SettingTile(icon: Icons.lock, title: "Privacy"),
        SettingTile(icon: Icons.notifications, title: "Notifications"),
        SettingTile(icon: Icons.info, title: "About App"),
      ],
    );
  }
}

class SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  const SettingTile({required this.icon, required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54),
      ),
    );
  }
}

//
// PROFILE PAGE
//
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 60,
          backgroundImage: NetworkImage("https://i.pravatar.cc/300"),
        ),
        const SizedBox(height: 15),
        const Text("John Doe",
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text("Customer", style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
        const SizedBox(height: 30),
        const ProfileTile(icon: Icons.email, label: "johndoe@gmail.com"),
        const ProfileTile(icon: Icons.phone, label: "+254 712 345 678"),
        const ProfileTile(icon: Icons.location_on, label: "Nairobi, Kenya"),
      ],
    );
  }
}

class ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const ProfileTile({required this.icon, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardBg,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(label, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}

//
// GADGET DETAIL PAGE
//
class GadgetDetailPage extends StatelessWidget {
  final Map<String, dynamic> gadget;
  const GadgetDetailPage({required this.gadget, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(gadget["name"], style: const TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          CachedNetworkImage(
            imageUrl: gadget["image"],
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              gadget["name"],
              style: const TextStyle(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              "Ksh ${gadget["price"]}",
              style: const TextStyle(color: Colors.white70, fontSize: 20),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              gadget["description"] ??
                  "High quality gadget with premium features.",
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 16),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {},
                child: const Text("Buy Now",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          )
        ],
      ),
    );
  }
}

//
// GADGETS PAGE
//
class GadgetsPage extends StatelessWidget {
  const GadgetsPage({super.key});

  final List<Map<String, dynamic>> gadgets = const [
    {
      "name": "Bluetooth Speaker",
      "price": 3999,
      "image":
          "https://images.unsplash.com/photo-1580894894519-fc89dc94e8d1?w=600",
      "description": "Portable speaker with crystal clear sound."
    },
    {
      "name": "Gaming Headset",
      "price": 2499,
      "image":
          "https://images.unsplash.com/photo-1580894908361-6930d0f01f39?w=600",
      "description": "Comfortable headset with surround sound."
    },
    {
      "name": "Wireless Earbuds",
      "price": 2999,
      "image":
          "https://images.unsplash.com/photo-1585386959984-a41552231693?w=600",
      "description": "High-quality sound with noise cancellation."
    },
    {
      "name": "Smart Watch",
      "price": 5499,
      "image":
          "https://images.unsplash.com/photo-1606813902913-5b7ebc1e1b96?w=600",
      "description": "Track your fitness and notifications."
    },
    {
      "name": "Gaming Mouse",
      "price": 1499,
      "image":
          "https://images.unsplash.com/photo-1580894894520-fc89dc94e8d1?w=600",
      "description": "High precision gaming mouse."
    },
    {
      "name": "Mechanical Keyboard",
      "price": 3999,
      "image":
          "https://images.unsplash.com/photo-1580894894521-fc89dc94e8d1?w=600",
      "description": "Durable and responsive mechanical keys."
    },
    {
      "name": "External Hard Drive",
      "price": 6999,
      "image":
          "https://images.unsplash.com/photo-1580894894522-fc89dc94e8d1?w=600",
      "description": "Reliable storage for all your files."
    },
    {
      "name": "Portable SSD",
      "price": 8999,
      "image":
          "https://images.unsplash.com/photo-1580894894523-fc89dc94e8d1?w=600",
      "description": "Fast and compact solid-state drive."
    },
    {
      "name": "VR Headset",
      "price": 14999,
      "image":
          "https://images.unsplash.com/photo-1580894894524-fc89dc94e8d1?w=600",
      "description": "Immersive virtual reality experience."
    },
    {
      "name": "LED Ring Light",
      "price": 1599,
      "image":
          "https://images.unsplash.com/photo-1580894894525-fc89dc94e8d1?w=600",
      "description": "Perfect lighting for videos and photography."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: gadgets.map((g) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => GadgetDetailPage(gadget: g)));
          },
          child: Card(
            color: cardBg,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                CachedNetworkImage(
                  imageUrl: g["image"] as String,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                ListTile(
                  title: Text(g["name"] as String,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  subtitle: Text("Ksh ${g["price"]}",
                      style: const TextStyle(color: Colors.white70)),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {},
                    child: const Text("Buy",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

//
// HOME PAGE
//
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<Map<String, dynamic>> gadgets = const [
    {
      "name": "Wireless Earbuds",
      "price": 2999,
      "image":
          "https://images.unsplash.com/photo-1585386959984-a41552231693?w=600",
      "description": "High-quality sound with noise cancellation."
    },
    {
      "name": "Smart Watch",
      "price": 5499,
      "image":
          "https://images.unsplash.com/photo-1606813902913-5b7ebc1e1b96?w=600",
      "description": "Track your fitness and notifications."
    },
    {
      "name": "Bluetooth Speaker",
      "price": 3999,
      "image":
          "https://images.unsplash.com/photo-1580894894519-fc89dc94e8d1?w=600",
      "description": "Portable speaker with crystal clear sound."
    },
    {
      "name": "Gaming Headset",
      "price": 2499,
      "image":
          "https://images.unsplash.com/photo-1580894908361-6930d0f01f39?w=600",
      "description": "Comfortable headset with surround sound."
    },
    {
      "name": "Gaming Mouse",
      "price": 1499,
      "image":
          "https://images.unsplash.com/photo-1580894894520-fc89dc94e8d1?w=600",
      "description": "High precision gaming mouse."
    },
    {
      "name": "Mechanical Keyboard",
      "price": 3999,
      "image":
          "https://images.unsplash.com/photo-1580894894521-fc89dc94e8d1?w=600",
      "description": "Durable and responsive mechanical keys."
    },
    {
      "name": "External Hard Drive",
      "price": 6999,
      "image":
          "https://images.unsplash.com/photo-1580894894522-fc89dc94e8d1?w=600",
      "description": "Reliable storage for all your files."
    },
    {
      "name": "Portable SSD",
      "price": 8999,
      "image":
          "https://images.unsplash.com/photo-1580894894523-fc89dc94e8d1?w=600",
      "description": "Fast and compact solid-state drive."
    },
    {
      "name": "VR Headset",
      "price": 14999,
      "image":
          "https://images.unsplash.com/photo-1580894894524-fc89dc94e8d1?w=600",
      "description": "Immersive virtual reality experience."
    },
    {
      "name": "LED Ring Light",
      "price": 1599,
      "image":
          "https://images.unsplash.com/photo-1580894894525-fc89dc94e8d1?w=600",
      "description": "Perfect lighting for videos and photography."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: gadgets.map((gadget) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => GadgetDetailPage(gadget: gadget)));
          },
          child: Card(
            color: cardBg,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                CachedNetworkImage(
                  imageUrl: gadget["image"],
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(gadget["name"],
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text("Ksh ${gadget["price"]}",
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white54),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
