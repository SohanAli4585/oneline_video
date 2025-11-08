import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_key.dart';
import '../models/video_model.dart';

class YoutubeAPI {
  static Future<List<Video>> fetchVideosByCategory(String category) async {
    final url = Uri.parse(
      'https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=12&q=$category&type=video&key=$API_KEY',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List items = data['items'];
      // শুধু ভিডিও item filter
      final videoItems = items
          .where((item) => item['id']['videoId'] != null)
          .toList();
      return videoItems.map((item) => Video.fromJson(item)).toList();
    } else {
      throw Exception('Failed to fetch videos');
    }
  }
}
