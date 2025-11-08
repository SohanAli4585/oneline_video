import 'package:flutter/material.dart' hide SearchBar;
import '../services/youtube_api.dart' hide VideoCard;
import '../models/video_model.dart';
import '../widgets/video_card.dart';
import '../widgets/featured_banner.dart';
import '../widgets/category_tabs.dart';
import '../widgets/search_bar.dart';

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const HomePage({super.key, required this.toggleTheme});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> categories = [
    'All',
    'Movies',
    'Songs',
    'Cartoons',
    'Funny',
    'Shorts',
    'Tutorial',
    'Sad Songs',
    'Natok',
    'Football',
    'English Learning',
    'Flutter',
    'Bangla Sad Song',
  ];

  int selectedIndex = 0;
  List<Video> videos = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchVideos();
  }

  // ✅ Safe API fetch function
  Future<void> fetchVideos({String? query}) async {
    setState(() => isLoading = true);
    try {
      final keyword = query ?? categories[selectedIndex];
      final fetchedVideos = await YoutubeAPI.fetchVideosByCategory(keyword);
      setState(() {
        videos = fetchedVideos;
      });
    } catch (e) {
      debugPrint('Error fetching videos: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        title: Row(
          children: [
            Icon(Icons.play_circle_fill, color: Colors.red, size: 28),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'FlutterTube',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.brightness_6,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: widget.toggleTheme,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: SearchBar(
              controller: searchController,
              onSearch: (value) {
                if (value.trim().isNotEmpty) {
                  fetchVideos(query: value.trim());
                }
              },
            ),
          ),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  FeaturedBanner(
                    imageUrl: videos.isNotEmpty
                        ? videos[0].thumbnailUrl
                        : 'https://i.ytimg.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
                  ),
                  CategoryTabs(
                    categories: categories,
                    selectedIndex: selectedIndex,
                    onTabSelected: (index) {
                      setState(() {
                        selectedIndex = index;
                      });
                      fetchVideos();
                    },
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    padding: const EdgeInsets.all(16),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: width > 1200
                          ? 4
                          : width > 900
                          ? 3
                          : width > 600
                          ? 2
                          : 1,
                      childAspectRatio: 16 / 9,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: videos.length,
                    itemBuilder: (context, index) {
                      return VideoCard(video: videos[index]);
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
