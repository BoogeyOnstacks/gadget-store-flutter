import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'gadget_detail_page.dart'; // Your detail page

class Gadgets extends StatelessWidget {
  const Gadgets({super.key});

  final List<Map<String, dynamic>> gadgets = const [
    {
      "name": "Smart Watch",
      "description": "Tracks your fitness and notifications",
      "icon": "⏱️",
      "variations": [
        {
          "name": "Red Model",
          "price": 2999,
          "image": "https://images.unsplash.com/photo-1606813902913-5b7ebc1e1b96?w=600"
        },
        {
          "name": "Blue Model",
          "price": 3199,
          "image": "https://images.unsplash.com/photo-1606813902913-5b7ebc1e1b96?w=600"
        },
      ]
    },
    {
      "name": "Wireless Earbuds",
      "description": "High-quality sound with noise cancellation",
      "icon": "🎧",
      "variations": [
        {
          "name": "Standard",
          "price": 2499,
          "image": "https://images.unsplash.com/photo-1585386959984-a41552231693?w=600"
        },
        {
          "name": "Pro",
          "price": 2999,
          "image": "https://images.unsplash.com/photo-1585386959984-a41552231693?w=600"
        },
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gadgets"),
        backgroundColor: primaryColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: gadgets.length,
        itemBuilder: (context, index) {
          final gadget = gadgets[index];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 3,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: primaryColor.withValues(alpha: 0.15),
                child: Text(gadget["icon"], style: const TextStyle(fontSize: 25)),
              ),
              title: Text(gadget["name"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(gadget["description"], style: const TextStyle(color: Colors.black54)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.black26),
              onTap: () {
                // Make the card pressable
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GadgetDetailPage(gadget: gadget),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
