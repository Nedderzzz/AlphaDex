import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/pokemon_service.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final _svc = PokemonService();
  List<int> _ids = List.generate(40, (i) => i + 1);
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AlphaDex - Pokedex')),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 0.9),
        itemCount: _ids.length,
        itemBuilder: (context, index) {
          final id = _ids[index];
          final thumb = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/team'),
            child: Card(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CachedNetworkImage(imageUrl: thumb, width: 64, height: 64, errorWidget: (c, s, e) => const Icon(Icons.error)),
                  const SizedBox(height: 6),
                  Text('#$id', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadMore,
        child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.add),
      ),
      bottomSheet: SizedBox(height: 56, child: Center(child: Text('BannerAd placeholder'))),
    );
  }

  void _loadMore() async {
    setState(() => _loading = true);
    final nextStart = _ids.length + 1;
    _ids.addAll(List.generate(40, (i) => nextStart + i));
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _loading = false);
  }
}
