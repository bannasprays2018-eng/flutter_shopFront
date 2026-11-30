import '../../models/product.dart';

class PdpAddonItem {
  final String id;
  final String slug;
  final String title;
  final double price;
  final double compareAt;
  final String image;
  final String variantLabel;

  const PdpAddonItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.price,
    required this.compareAt,
    required this.image,
    this.variantLabel = '',
  });

  Product toProduct() => Product(
        id: id,
        slug: slug,
        title: title,
        price: price,
        compareAt: compareAt,
        primaryImage: image,
        category: 'Accessories',
      );
}

class PdpFaqItem {
  final String question;
  final String answer;
  const PdpFaqItem(this.question, this.answer);
}

class PdpFinishOption {
  final String id;
  final String label;
  final String categorySlug;
  const PdpFinishOption({
    required this.id,
    required this.label,
    required this.categorySlug,
  });
}

class PdpCarBrandOption {
  final String slug;
  final String name;
  final List<String> keywords;
  const PdpCarBrandOption({
    required this.slug,
    required this.name,
    required this.keywords,
  });
}

class PdpData {
  static String stripHtml(String raw) {
    if (raw.isEmpty) return '';
    return raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static const PdpAddonItem glovesAddon = PdpAddonItem(
    id: 'f2ebdb27-af99-46db-bc4f-6547f6ef494f',
    slug: 'banna-pro-gloves-precision-spray-gloves-for-graffiti-street-art',
    title: 'Desi Flow Gloves V2 – Precision Spray Gloves for Graffiti & Street Art',
    price: 75,
    compareAt: 99,
    image:
        'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/a54d6782-e60f-406e-8064-769b122f6247.jpeg',
    variantLabel: 'Single Pair',
  );

  static const PdpAddonItem decloggerAddon = PdpAddonItem(
    id: 'f4eaedc3-7d73-497e-8c31-421e6e8ba257',
    slug: 'banna-declogger-multi-purpose-spray-cleaner',
    title: 'Banna Declogger Multi-Purpose Spray Cleaner - 440ml',
    price: 199,
    compareAt: 299,
    image:
        'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/e43930ca-bc23-4fe1-a0f1-f1f4c2494d0a.png',
    variantLabel: '440ml Can',
  );

  static const PdpAddonItem lacquerAddon = PdpAddonItem(
    id: '9846170a-77b4-4f7a-9a83-819d067be7e1',
    slug: 'lacquer-premium-clear-coat-spray-by-banna',
    title: 'Lacquer - Premium Clear Coat Spray - 440ml',
    price: 199,
    compareAt: 349,
    image:
        'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/5027e0a7-4347-4086-a128-591cb3ac2dee.png',
    variantLabel: '440ml Can',
  );

  static const List<PdpAddonItem> defaultStackAddons = [
    glovesAddon,
    decloggerAddon,
  ];

  static const List<PdpAddonItem> capsAddons = [
    decloggerAddon,
    glovesAddon,
  ];

  static const List<PdpAddonItem> glovesAddons = [decloggerAddon];
  static const List<PdpAddonItem> decloggerAddons = [glovesAddon];
  static const List<PdpAddonItem> woodAddons = [glovesAddon, decloggerAddon];
  static const List<PdpAddonItem> diyAddons = [glovesAddon];
  static const List<PdpAddonItem> lacquerAddons = [glovesAddon];
  static const List<PdpAddonItem> preCoatAddons = [lacquerAddon, glovesAddon];
  static const List<PdpAddonItem> automotiveAddons = [glovesAddon];

  static final List<Product> capsCatalog = [
    Product(
      id: '96903328-c25a-4ef7-9a10-6a1fed8a2b0c',
      slug: 'banna-skinny-cap-indias-first-skinny-graffiti-cap-0-64mm',
      title: "Banna Skinny Cap – India's First Skinny Graffiti Cap (0.64mm)",
      category: 'Actuator Caps',
      price: 28,
      compareAt: 35,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/dca43a41-d853-4fde-addf-0188a638ac19.jpg',
      rating: 4.9,
      reviewCount: 312,
    ),
    Product(
      id: '46191097-ea06-429e-b107-d669065a1668',
      slug: 'nightquill-lighting-cap-world-s-widest-cap',
      title: 'Nightquill Lightning Cap – Wide Spray Range (20cm-65cm)',
      category: 'Actuator Caps',
      price: 199,
      compareAt: 350,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/fedc6000-8758-4fec-a111-a64622f8a1d5.jpg',
      rating: 4.8,
      reviewCount: 184,
    ),
    Product(
      id: '2f3cc06a-16f4-46e2-9fd8-efeff4ff7028',
      slug: '81-cap-the-worlds-fattest-spray-cap-40-60cm-wide-lines',
      title: "81 CAP – The World's Fattest Spray Cap | 40-60cm Wide Lines",
      category: 'Actuator Caps',
      price: 179,
      compareAt: 290,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/483c01c1-9bcb-4a77-9959-f76a7f4e05b9.jpg',
      rating: 4.9,
      reviewCount: 220,
    ),
    Product(
      id: '810791f3-7e69-47f2-a7cc-96a6c7716f66',
      slug:
          'nightquill-big-shotty-cap-version-2-ultra-wide-fan-jet-cap-for-low-medium-pressure-cans',
      title: 'Nightquill Big Shotty Cap (V2) – Ultra-Wide Fan Jet Cap',
      category: 'Actuator Caps',
      price: 500,
      compareAt: 650,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/cf3d2f81-6db6-4ea4-b78c-1f45dc405aa8.jpg',
      rating: 4.7,
      reviewCount: 96,
    ),
  ];

  static final List<Product> antiRustSizesCatalog = [
    Product(
      id: '1b811b17-6265-4259-b87d-cd9897dda3df',
      slug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      title: 'TS 50 Anti Rust Spray – 110ML',
      category: 'Metal Protection',
      price: 110,
      compareAt: 150,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/e9798933-5cfd-4d35-b702-81cdb4c29252.png',
      rating: 4.8,
      reviewCount: 67,
    ),
    Product(
      id: '2b811b17-6265-4259-b87d-cd9897dda3df',
      slug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol-440ml',
      title: 'TS 50 Anti Rust Spray – 440ML',
      category: 'Metal Protection',
      price: 299,
      compareAt: 399,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ae1330ad-9177-4432-b998-1a658e093da5.png',
      rating: 4.9,
      reviewCount: 121,
    ),
  ];

  static final List<Product> preCoatCatalog = [
    Product(
      id: 'pre-coat-white',
      slug: 'pre-coat-white-surface-primer-spray-440ml',
      title: 'Pre-Coat White Primer Spray – 440ML',
      category: 'Pre-Coat',
      price: 199,
      compareAt: 349,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/636aa98d-5546-477b-9d16-1b9bbba8c3a5.png',
      rating: 4.8,
      reviewCount: 54,
    ),
    Product(
      id: 'pre-coat-grey',
      slug: 'pre-coat-grey-surface-primer-spray-440ml',
      title: 'Pre-Coat Grey Primer Spray – 440ML',
      category: 'Pre-Coat',
      price: 199,
      compareAt: 349,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/e0b3a44a-6c5e-4e43-8a74-bcde17c8d6a9.png',
      rating: 4.8,
      reviewCount: 41,
    ),
  ];

  static final Product lacquerTopCoat = Product(
    id: '9846170a-77b4-4f7a-9a83-819d067be7e1',
    slug: 'lacquer-premium-clear-coat-spray-by-banna',
    title: 'Lacquer - Premium Clear Coat Spray by Banna',
    category: 'Lacquer',
    price: 199,
    compareAt: 349,
    primaryImage:
        'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/5027e0a7-4347-4086-a128-591cb3ac2dee.png',
    rating: 4.9,
    reviewCount: 64,
  );

  static const List<PdpCarBrandOption> carBrands = [
    PdpCarBrandOption(slug: 'tata', name: 'Tata Motors', keywords: ['tata']),
    PdpCarBrandOption(
        slug: 'maruti-suzuki',
        name: 'Maruti Suzuki',
        keywords: ['maruti', 'suzuki']),
    PdpCarBrandOption(
        slug: 'hyundai', name: 'Hyundai', keywords: ['hyundai']),
    PdpCarBrandOption(
        slug: 'mahindra', name: 'Mahindra', keywords: ['mahindra']),
    PdpCarBrandOption(slug: 'kia', name: 'Kia', keywords: ['kia']),
    PdpCarBrandOption(slug: 'toyota', name: 'Toyota', keywords: ['toyota']),
    PdpCarBrandOption(slug: 'honda', name: 'Honda', keywords: ['honda']),
    PdpCarBrandOption(slug: 'mg', name: 'MG Motor', keywords: ['mg']),
    PdpCarBrandOption(slug: 'skoda', name: 'Skoda', keywords: ['skoda']),
    PdpCarBrandOption(
        slug: 'volkswagen',
        name: 'Volkswagen',
        keywords: ['volkswagen', 'vw']),
  ];

  static List<PdpFinishOption> finishOptionsFor(ProductPdpType type) {
    if (type == ProductPdpType.heatResistant) {
      return const [
        PdpFinishOption(
            id: 'metallic', label: 'Metallic', categorySlug: 'metallic-range'),
        PdpFinishOption(
            id: 'fluorescent',
            label: 'Fluoro',
            categorySlug: 'fluorescent-shades'),
        PdpFinishOption(id: 'diy', label: 'DIY', categorySlug: 'diy-sprays'),
      ];
    }
    if (type == ProductPdpType.fluorescent) {
      return const [
        PdpFinishOption(
            id: 'metallic', label: 'Metallic', categorySlug: 'metallic-range'),
        PdpFinishOption(
            id: 'diy',
            label: 'DIY Colour Range',
            categorySlug: 'diy-sprays'),
        PdpFinishOption(
            id: 'anti-rust',
            label: 'Anti-Rust',
            categorySlug: 'metal-protection'),
        PdpFinishOption(
            id: 'high-temp',
            label: 'High Temp. Resistance',
            categorySlug: 'high-temperature-resistant'),
      ];
    }
    return const [
      PdpFinishOption(
          id: 'metallic', label: 'Metallic', categorySlug: 'metallic-range'),
      PdpFinishOption(
          id: 'fluorescent',
          label: 'Fluorescent',
          categorySlug: 'fluorescent-shades'),
      PdpFinishOption(
          id: 'anti-rust',
          label: 'Anti-Rust',
          categorySlug: 'metal-protection'),
      PdpFinishOption(
          id: 'high-temp',
          label: 'High Temp. Resistance',
          categorySlug: 'high-temperature-resistant'),
    ];
  }

  static const List<PdpFaqItem> defaultFaqs = [
    PdpFaqItem(
      'How many square feet does one 440ml can cover?',
      'A single 440ml Banna spray can covers approximately 18–25 sq. ft. depending on surface porosity and coat thickness.',
    ),
    PdpFaqItem(
      'Is this paint waterproof and UV resistant?',
      'Yes, Banna acrylic and specialty formulas are quick-drying, weather-resistant, and fade-resistant for indoor and outdoor durability.',
    ),
    PdpFaqItem(
      'Which caps work with Banna 440ml cans?',
      'All Banna Pro Art Series cans use a universal female valve compatible with skinny, fat, calligraphy, and Nightquill caps.',
    ),
    PdpFaqItem(
      'How long does delivery take across India?',
      'Orders ship within 24 hours and arrive in 3–5 business days across major cities in India. COD is available.',
    ),
  ];

  static const List<PdpFaqItem> antiRustFaqs = [
    PdpFaqItem(
      'What does TS 50 Anti Rust Spray do?',
      'TS 50 penetrates rusted fasteners, displaces moisture, stops active corrosion, and leaves a thin protective barrier on metal.',
    ),
    PdpFaqItem(
      'Is TS 50 safe for chains, hinges, and tools?',
      'Yes, it is ideal for bike chains, rusted bolts, gate hinges, power tools, and automotive underbody hardware.',
    ),
    PdpFaqItem(
      'How fast does it loosen seized bolts?',
      'Allow 1–3 minutes after spraying for TS 50 to creep into threads before turning with a wrench.',
    ),
  ];

  static const List<PdpFaqItem> glovesFaqs = [
    PdpFaqItem(
      'Are Desi Flow Gloves V2 washable and reusable?',
      'Yes, the breathable knit shell and PU-coated palm can be rinsed after sessions and reused multiple times.',
    ),
    PdpFaqItem(
      'Do they affect trigger or cap control?',
      'No, the snug ergonomic fit gives full tactile sensitivity for skinny and fat caps without slipping.',
    ),
  ];

  static const List<PdpFaqItem> decloggerFaqs = [
    PdpFaqItem(
      'How do I unclog a spray cap with Banna Declogger?',
      'Attach the clogged cap to the Declogger can or spray directly into the nozzle stem for 1–2 seconds to dissolve dried acrylic or lacquer paint.',
    ),
    PdpFaqItem(
      'Can it remove overspray and sticker residue?',
      'Yes, it effectively cleans fresh overspray, adhesive residue, and grime from metal and glass surfaces.',
    ),
  ];
}
