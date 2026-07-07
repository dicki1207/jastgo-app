class Product {
  final String id;
  final String name;
  final int price;
  final String country;
  final String imageUrl;
  final String estimation;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.country,
    required this.imageUrl,
    required this.estimation,
  });
}

// Dummy Data untuk Demo
final List<Product> dummyProducts = [
  Product(
    id: 'p1',
    name: 'Shorekeeper Chubby Plush',
    price: 210000,
    country: 'Jepang',
    imageUrl: 'assets/images/placeholder.png', // Akan diganti Icon sementara
    estimation: '3-4 Minggu',
  ),
  Product(
    id: 'p2',
    name: 'Phoebe Chubby Plush',
    price: 105000,
    country: 'Jepang',
    imageUrl: 'assets/images/placeholder.png',
    estimation: '3-4 Minggu',
  ),
  Product(
    id: 'p3',
    name: 'Skincare Korea Set Glow',
    price: 450000,
    country: 'Korea',
    imageUrl: 'assets/images/placeholder.png',
    estimation: '2-3 Minggu',
  ),
  Product(
    id: 'p4',
    name: 'Tumbler Eksklusif US',
    price: 320000,
    country: 'Amerika',
    imageUrl: 'assets/images/placeholder.png',
    estimation: '4-5 Minggu',
  ),
];
