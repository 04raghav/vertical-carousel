import 'package:flutter/material.dart';
import 'package:vertical_carousel/vertical_carousel.dart';

void main() {
  runApp(const VerticalCarouselExampleApp());
}

class VerticalCarouselExampleApp extends StatelessWidget {
  const VerticalCarouselExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VerticalCarousel Examples',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const ExampleSelectorPage(),
    );
  }
}

class ExampleSelectorPage extends StatelessWidget {
  const ExampleSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VerticalCarousel Examples')),
      body: ListView(
        children: [
          _ExampleTile(
            title: '1) Simple list carousel',
            subtitle: 'Strings with minimal setup',
            builder: () => const _SimpleListPage(),
          ),
          _ExampleTile(
            title: '2) Bills carousel',
            subtitle: 'Original bill/payment use case',
            builder: () => const _BillsCarouselPage(),
          ),
          _ExampleTile(
            title: '3) Products carousel',
            subtitle: 'Custom data model + custom config',
            builder: () => const _ProductsCarouselPage(),
          ),
          _ExampleTile(
            title: '4) Image carousel',
            subtitle: 'Image-heavy card design',
            builder: () => const _ImageCarouselPage(),
          ),
          _ExampleTile(
            title: '5) Mixed content carousel',
            subtitle: 'Different card layouts in one list',
            builder: () => const _MixedContentPage(),
          ),
        ],
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final Widget Function() builder;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => builder()),
        );
      },
    );
  }
}

class _SimpleListPage extends StatelessWidget {
  const _SimpleListPage();

  @override
  Widget build(BuildContext context) {
    final items = <String>[
      'Flutter',
      'Dart',
      'Performance',
      'Animations',
      'Widgets'
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Simple List')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VerticalCarousel<String>(
          items: items,
          itemBuilder: (context, item, properties, index) {
            return Card(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF1D4ED8)],
                  ),
                ),
                alignment: Alignment.center,
                child: Opacity(
                  opacity: properties.contentOpacity,
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class Bill {
  const Bill({
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.color,
  });

  final String title;
  final String amount;
  final String dueDate;
  final Color color;
}

class _BillsCarouselPage extends StatelessWidget {
  const _BillsCarouselPage();

  @override
  Widget build(BuildContext context) {
    final bills = <Bill>[
      const Bill(
          title: 'Electricity',
          amount: '\$82.40',
          dueDate: 'Mar 04',
          color: Color(0xFF1F2937)),
      const Bill(
          title: 'Internet',
          amount: '\$54.99',
          dueDate: 'Mar 08',
          color: Color(0xFF0F766E)),
      const Bill(
          title: 'Phone',
          amount: '\$39.00',
          dueDate: 'Mar 11',
          color: Color(0xFF7C3AED)),
      const Bill(
          title: 'Water',
          amount: '\$21.30',
          dueDate: 'Mar 15',
          color: Color(0xFF1D4ED8)),
      const Bill(
          title: 'Rent',
          amount: '\$1,350',
          dueDate: 'Mar 01',
          color: Color(0xFFB91C1C)),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Bills Carousel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VerticalCarousel<Bill>(
          items: bills,
          config: const CarouselConfig(cardHeight: 132),
          itemBuilder: (context, bill, properties, index) {
            return Card(
              elevation: 3,
              color: bill.color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Opacity(
                  opacity: properties.contentOpacity,
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long,
                          color: Colors.white, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              bill.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18),
                            ),
                            Text('Due ${bill.dueDate}',
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      Text(
                        bill.amount,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class Product {
  const Product({required this.name, required this.price, required this.color});

  final String name;
  final String price;
  final Color color;
}

class _ProductsCarouselPage extends StatelessWidget {
  const _ProductsCarouselPage();

  @override
  Widget build(BuildContext context) {
    final products = <Product>[
      const Product(
          name: 'Laptop Pro 14', price: '\$1,699', color: Color(0xFF334155)),
      const Product(
          name: 'Noise Canceling Headphones',
          price: '\$299',
          color: Color(0xFF0369A1)),
      const Product(
          name: 'Smartwatch X', price: '\$249', color: Color(0xFF7C2D12)),
      const Product(
          name: 'Mechanical Keyboard',
          price: '\$149',
          color: Color(0xFF3F3F46)),
    ];

    const config = CarouselConfig(
      cardHeight: 146,
      stackOffset: 18,
      scaleDecrement: 0.06,
      animationCurve: Curves.easeInOutCubic,
      visibleCardCount: 4,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Products Carousel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VerticalCarousel<Product>(
          items: products,
          config: config,
          itemBuilder: (context, product, properties, index) {
            return Card(
              color: product.color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: properties.isStacked ? 2 : 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Opacity(
                  opacity: properties.contentOpacity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20)),
                      const SizedBox(height: 8),
                      Text(product.price,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 18)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ImageCarouselPage extends StatelessWidget {
  const _ImageCarouselPage();

  @override
  Widget build(BuildContext context) {
    final images = <String>[
      'https://picsum.photos/id/1011/800/500',
      'https://picsum.photos/id/1003/800/500',
      'https://picsum.photos/id/1016/800/500',
      'https://picsum.photos/id/1020/800/500',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Image Carousel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VerticalCarousel<String>(
          items: images,
          autoScrollEnabled: true,
          autoScrollDelay: const Duration(seconds: 2),
          config: const CarouselConfig(cardHeight: 160, stackOffset: 16),
          itemBuilder: (context, imageUrl, properties, index) {
            return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: properties.isStacked ? 2 : 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(imageUrl, fit: BoxFit.cover),
                      Container(color: Colors.black26),
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Opacity(
                            opacity: properties.contentOpacity,
                            child: Text(
                              'Image #${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ));
          },
        ),
      ),
    );
  }
}

sealed class MixedContentItem {
  const MixedContentItem();
}

class MixedStat extends MixedContentItem {
  const MixedStat(this.label, this.value);

  final String label;
  final String value;
}

class MixedMessage extends MixedContentItem {
  const MixedMessage(this.author, this.message);

  final String author;
  final String message;
}

class MixedAction extends MixedContentItem {
  const MixedAction(this.title, this.icon);

  final String title;
  final IconData icon;
}

class _MixedContentPage extends StatelessWidget {
  const _MixedContentPage();

  @override
  Widget build(BuildContext context) {
    final items = <MixedContentItem>[
      const MixedStat('Revenue', '\$23,400'),
      const MixedMessage('Team Bot', 'Build succeeded for release/1.4.0.'),
      const MixedAction('Create new invoice', Icons.note_add_outlined),
      const MixedStat('Open tickets', '17'),
      const MixedMessage('Finance', '5 bills are due this week.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Mixed Content Carousel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VerticalCarousel<MixedContentItem>(
          items: items,
          config: const CarouselConfig(
            cardHeight: 140,
            stackOffset: 14,
            scaleDecrement: 0.05,
          ),
          itemBuilder: (context, item, properties, index) {
            return Card(
              color: Colors.grey[50],
              elevation: properties.isStacked ? 2 : 3,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Opacity(
                  opacity: properties.contentOpacity,
                  child: Padding(
                    key: ValueKey(index),
                    padding: const EdgeInsets.all(16),
                    child: switch (item) {
                      MixedStat(:final label, :final value) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(label,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(value,
                                style:
                                    Theme.of(context).textTheme.headlineSmall),
                          ],
                        ),
                      MixedMessage(:final author, :final message) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(author,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(message,
                                maxLines: 3, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      MixedAction(:final title, :final icon) => Row(
                          children: [
                            Icon(icon, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge)),
                          ],
                        ),
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
