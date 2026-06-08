# 🛍️ Gadget Store — Flutter E-Commerce App

A full-stack mobile e-commerce application built with Flutter and a PHP/MySQL backend,
developed as part of an industrial attachment at Bizz Tech Solutions Ltd.

---

## 📱 Screenshots
> Coming soon

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter, Dart |
| State Management | GetX |
| Backend | PHP REST API |
| Database | MySQL (MariaDB via XAMPP) |
| HTTP | http package |
| Images | cached_network_image |

---

## ✨ Features

- 🔐 User authentication (login & signup)
- 🛒 Product catalogue with live database data
- 🔍 Search and category filtering
- 🛍️ Shopping cart with quantity management
- 📦 Order placement & order history
- 👤 User profile with account info
- ⚙️ Settings with dark/light mode toggle
- 🌐 RESTful PHP API backend

---

## 🗄️ Database Schema

- **users** — registered user accounts
- **gadgets** — product catalogue with images, prices, categories
- **orders** — customer orders with status tracking
- **order_items** — individual items per order

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK
- XAMPP (Apache + MySQL)
- PHP 7+

### Setup

1. Clone the repo
```bash
   git clone https://github.com/BoogeyOnstacks/gadget-store-flutter.git
```
2. Start XAMPP — Apache and MySQL
3. Import the database schema into phpMyAdmin
4. Copy PHP files to `C:/xampp/htdocs/api/`
5. Create `lib/configs/api_config.dart` with your local IP:
```dart
   class ApiConfig {
     static const String baseUrl = "http://YOUR_LOCAL_IP/api";
     static const String login      = "$baseUrl/login.php";
     static const String signup     = "$baseUrl/add_user.php";
     static const String placeOrder = "$baseUrl/place_order.php";
     static const String gadgets    = "$baseUrl/get_gadgets.php";
     static const String orders     = "$baseUrl/get_orders.php";
   }
```
6. Run the app
```bash
   flutter pub get
   flutter run
```

---

## 👨‍💻 Author

**Paul Fortune Nzioki**
Applied Computer Science — Year 3
GitHub: [@BoogeyOnStacks](https://github.com/BoogeyOnstacks)

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).