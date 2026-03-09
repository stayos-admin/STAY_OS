import 'package:cloud_firestore/cloud_firestore.dart';

class MenuInitializer {

  static Future<void> initializeMenu() async {

    final db = FirebaseFirestore.instance;

    await db.collection("menu").doc("weekly").set({

      "monday": {
        "breakfast": ["Poha", "Tea"],
        "lunch": ["Dal", "Rice", "Roti"],
        "snacks": ["Samosa", "Tea"],
        "dinner": ["Paneer", "Rice", "Roti"]
      },

      "tuesday": {
        "breakfast": ["Idli", "Sambhar", "Tea"],
        "lunch": ["Kala Chana", "Rice", "Roti"],
        "snacks": ["Bread Pakoda", "Tea"],
        "dinner": ["Jeera Aloo", "Rice", "Roti"]
      },

      "wednesday": {
        "breakfast": ["Upma", "Tea"],
        "lunch": ["Rajma", "Rice", "Roti"],
        "snacks": ["Cutlet", "Tea"],
        "dinner": ["Mix Veg", "Rice", "Roti"]
      },

      "thursday": {
        "breakfast": ["Paratha", "Curd", "Tea"],
        "lunch": ["Chole", "Rice", "Roti"],
        "snacks": ["Maggi", "Tea"],
        "dinner": ["Aloo Gobi", "Rice", "Roti"]
      },

      "friday": {
        "breakfast": ["Bread Butter", "Tea"],
        "lunch": ["Dal Fry", "Rice", "Roti"],
        "snacks": ["Sandwich", "Tea"],
        "dinner": ["Paneer Masala", "Rice", "Roti"]
      },

      "saturday": {
        "breakfast": ["Pav Bhaji", "Tea"],
        "lunch": ["Kadhi", "Rice", "Roti"],
        "snacks": ["Burger", "Tea"],
        "dinner": ["Veg Biryani"]
      },

      "sunday": {
        "breakfast": ["Dosa", "Sambhar"],
        "lunch": ["Special Thali"],
        "snacks": ["Pakoda", "Tea"],
        "dinner": ["Paneer Butter Masala", "Rice", "Roti"]
      }

    });

    print("MENU INITIALIZED SUCCESSFULLY");
  }
}