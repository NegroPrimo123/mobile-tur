import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_service.dart';
import '../models/tour.dart';
import '../widgets/tour_card.dart';
import '../widgets/loading_indicator.dart';
import 'tour_detail_screen.dart';

class ToursScreen extends StatefulWidget {
  const ToursScreen({super.key});

  @override
  State<ToursScreen> createState() => _ToursScreenState();
}

class _ToursScreenState extends State<ToursScreen> {
  final ApiService _api = ApiService();
  List<Tour> _tours = [];
  bool _loading = true;
  String _searchQuery = '';
  String? _destinationFilter;
  double? _minPrice;
  double? _maxPrice;

  @override
  void initState() {
    super.initState();
    _loadTours();
  }

  Future<void> _loadTours() async {
    setState(() => _loading = true);
    final response = await _api.getTours();
    if (response.success && response.data != null && mounted) {
      setState(() {
        _tours = response.data!;
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка загрузки туров')),
      );
    }
  }

  List<Tour> get _filteredTours {
    return _tours.where((t) {
      if (_searchQuery.isNotEmpty &&
          !t.name.toLowerCase().contains(_searchQuery.toLowerCase()) &&
          !t.destination.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      if (_destinationFilter != null && t.destination != _destinationFilter)
        return false;
      if (_minPrice != null && t.price < _minPrice!) return false;
      if (_maxPrice != null && t.price > _maxPrice!) return false;
      return true;
    }).toList();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Фильтры'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                  labelText: 'Направление', border: OutlineInputBorder()),
              onChanged: (v) => _destinationFilter = v.isEmpty ? null : v,
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                  labelText: 'Мин. цена', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  _minPrice = v.isEmpty ? null : double.tryParse(v),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                  labelText: 'Макс. цена', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  _maxPrice = v.isEmpty ? null : double.tryParse(v),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Закрыть')),
          TextButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Туры'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(
              context: context,
              delegate: TourSearchDelegate(_tours),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: _loading
          ? _buildShimmerEffect()
          : _filteredTours.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('Ничего не найдено',
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTours,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _filteredTours.length,
                    itemBuilder: (ctx, i) => TourCard(
                      tour: _filteredTours[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                TourDetailScreen(tourId: _filteredTours[i].id)),
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildShimmerEffect() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}

class TourSearchDelegate extends SearchDelegate<Tour?> {
  final List<Tour> tours;
  TourSearchDelegate(this.tours);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildResults(context);

  Widget _buildResults(BuildContext context) {
    final filtered = tours
        .where((t) =>
            t.name.toLowerCase().contains(query.toLowerCase()) ||
            t.destination.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (ctx, i) => TourCard(
        tour: filtered[i],
        onTap: () {
          close(context, null);
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => TourDetailScreen(tourId: filtered[i].id)),
          );
        },
      ),
    );
  }
}
