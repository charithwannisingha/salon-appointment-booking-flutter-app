# ✂️ Salon Ru - Flutter Salon Appointment App

A modern, beautifully designed full-stack mobile application for booking salon appointments and managing beauty services. Built with Flutter and Firebase, featuring a dynamic UI, real-time database updates, and an admin dashboard for effortless service management.

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

---

## ✨ Key Features

* **📱 Dynamic Categories:** Home screen automatically updates and creates new category chips (e.g., Hair Care, Beard Care) based on the database.
* **☁️ Real-time Database:** Powered by Firebase Cloud Firestore for instant data syncing without reloading.
* **🔐 Admin & Guest Modes:** Secure rules allowing guests to browse services, while admins can securely add or modify data.
* **➕ Admin Dashboard:** Built-in form to easily add new services with images, prices, and durations directly from the app.
* **💅 Diverse Services:** Supports various beauty categories including Hair Care, Skin Care, Nail Care, Beard Care, and Eyebrow Care.
* **🚀 Smooth Animations & UI:** Clean, responsive, and modern Material design tailored for the best user experience.

---

## 📸 Screenshots

| Home Screen | Service Details | Add Service | Admin Dashboard |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/home.png" width="200"/> | <img src="screenshots/service.png" width="200"/> | <img src="screenshots/add_service.png" width="200"/> | <img src="screenshots/dashboard.png" width="200"/> |

---

## 🛠️ Tech Stack & Packages

This project utilizes the following core technologies and packages:
* `flutter` - UI Toolkit
* `firebase_core` - Firebase initialization
* `cloud_firestore` - NoSQL cloud database for storing services and categories
* `firebase_auth` - User authentication (Admin/Guest)

---

## 🚀 Getting Started

Follow these steps to run the project on your local machine.

### Prerequisites
* Flutter SDK (v3.10.0 or higher)
* Android Studio / VS Code
* Firebase Account (For database setup)

### Installation

**Clone the repository:**
   ```bash
   git clone [https://github.com/YourUsername/salon-ru-app.git](https://github.com/YourUsername/salon-ru-app.git)

1. Navigate to the project directory:

cd salon-ru-app

2. Install dependencies:

flutter pub get

3. Firebase Configuration:
   Make sure to configure your own Firebase project using FlutterFire CLI:

dart pub global run flutterfire_cli:flutterfire configure

4. Run the app:

flutter run

👨‍💻 Developed By
Charith Wannisingha

Passionate Flutter Developer
Connect with me on GitHub

Enjoy building and exploring! ✨