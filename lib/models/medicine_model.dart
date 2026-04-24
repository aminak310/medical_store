class Medicine {
  final String? id; // ✅ optional
  final String name;
  final String company;
  final String price;
  final String quantity;

  Medicine({
    this.id, // ❌ required hata diya
    required this.name,
    required this.company,
    required this.price,
    required this.quantity,
  });

  // ✅ Insert ke liye (id include nahi karna)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'company': company,
      'price': price,
      'quantity': quantity,
    };
  }

  // ✅ Supabase se data read karte waqt
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id']?.toString(), // ✅ id yahan lena zaroori hai
      name: map['name'] ?? '',
      company: map['company'] ?? '',
      price: map['price'] ?? '',
      quantity: map['quantity'] ?? '',
    );
  }
}