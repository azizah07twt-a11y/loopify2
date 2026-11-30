class Foundation {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String website;
  final String logoUrl;
  final String coverUrl;

  final double? latitude;
  final double? longitude;

  final int? establishedYear;

  final String bankName;
  final String bankAccountName;
  final String bankAccountNumber;

  final String ewalletName;
  final String ewalletNumber;

  final List<String> needs;
  final List<String> galleryUrls;

  final String verificationStatus;

  Foundation({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.website,
    required this.logoUrl,
    required this.coverUrl,
    this.latitude,
    this.longitude,
    this.establishedYear,
    required this.bankName,
    required this.bankAccountName,
    required this.bankAccountNumber,
    required this.ewalletName,
    required this.ewalletNumber,
    required this.needs,
    required this.galleryUrls,
    required this.verificationStatus,
  });

  factory Foundation.fromMap(Map<String, dynamic> map) {
    return Foundation(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      website: map['website'] ?? '',
      logoUrl: map['logo_url'] ?? '',
      coverUrl: map['cover_url'] ?? '',
      latitude: map['latitude'] == null
          ? null
          : double.tryParse(map['latitude'].toString()),
      longitude: map['longitude'] == null
          ? null
          : double.tryParse(map['longitude'].toString()),
      establishedYear: map['established_year'] == null
          ? null
          : int.tryParse(map['established_year'].toString()),
      bankName: map['bank_name'] ?? '',
      bankAccountName: map['bank_account_name'] ?? '',
      bankAccountNumber: map['bank_account_number'] ?? '',
      ewalletName: map['ewallet_name'] ?? '',
      ewalletNumber: map['ewallet_number'] ?? '',
      needs: List<String>.from(map['needs'] ?? []),
      galleryUrls: List<String>.from(map['gallery_urls'] ?? []),
      verificationStatus: map['verification_status'] ?? '',
    );
  }
}