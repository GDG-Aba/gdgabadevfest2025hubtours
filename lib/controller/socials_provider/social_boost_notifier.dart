import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/socials_provider/social_boost_components.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
// import 'package:maxplug/providers/api_provider.dart'; // Uncomment and use your actual API provider

part 'social_boost_notifier.g.dart';

@Riverpod(keepAlive: true)
class SocialBoostNotifier extends _$SocialBoostNotifier {
  @override
  Future build() async {
    // Notifier dedicated to social boost service management
    return;
  }

  final String baseUrl = 'https://maxplug.xyz/app/service/boost/';
  final String orderUrl = 'https://maxplug.xyz/app/service/process';

  // --- START: LOCAL FALLBACK DATA ---
  static const List<Map<String, String>> _localCategoryFallbackData = [
    {"category": "Facebook Followers [ Profile & Page ] ᴺᴱᵂ"},
    {"category": "Instagram Followers [ULTRAFAST]"},
    {
      "category":
          "Instagram Fast Followers | ⭐ All Flag Types Working ⭐ [ Working ] ᴺᴱᵂ",
    },
    {"category": "Instagram Followers [ VIP Services ] ᴺᴱᵂ"},
    {"category": "Instagram Followers | 365 Day Refill ♻️"},
    {"category": "Cheapest Service In The Market"},
    {"category": "Instagram Reels Views | RECOMMENDED"},
    {"category": "Instagram Reels Views"},
    {"category": "Instagram Likes | Old Account | Guaranteed"},
    {"category": "Instagram Likes | Mix"},
    {"category": "Instagram Likes | Non Drop"},
    {"category": "Old Accounts Instagram Likes | ᴺᴱᵂ"},
    {"category": "Instagram Brazil 🇧🇷 Likes"},
    {"category": "Instagram Followers [ Brazil 🇧🇷 ] 🔱 ᴾᴿᴼⱽᴵᴰᴱᴿ"},
    {"category": "Instagram likes Target Country"},
    {"category": "Instagram Power + Ranking Likes"},
    {"category": "Instagram Followers Target Country"},
    {"category": "Instagram Story Views"},
    {"category": "Instagram Comments [ Custom ]"},
    {"category": "Instagram Comments [ Random ]"},
    {"category": "Instagram Comments [ Emoji ]"},
    {"category": "Instagram All Type Comments"},
    {"category": "Instagram | Story Impressions"},
    {"category": "New Instagram Shares Services"},
    {"category": "Instagram Story Poll Votes & Quiz"},
    {"category": "Instagram INDIAN 🇮🇳 Views"},
    {"category": "Instagram INDIAN 🇮🇳 Likes"},
    {"category": "Instagram Indian 🇮🇳 Followers"},
    {"category": "Instagram INDIAN Comments 🇮🇳"},
    {"category": "Instagram Bluetick Account ✅ Services"},
    {"category": "Instagram Channel Member [Country Targeted] 🌍"},
    {"category": "Instagram [ Post + Reel ] Share"},
    {"category": "Instagram | Reach + Impressions"},
    {"category": "Instagram [Save]"},
    {"category": "Whatsapp Channel Services ᴺᴱᵂ"},
    {"category": "Threads Services"},
    {"category": "Instagram Organic Growth ➜ Rady-Made Viral Reels Bundle"},
    {"category": "Youtube Indian 🇮🇳 Services"},
    {"category": "YouTube View No Refill"},
    {"category": "YouTube Views Non Drop | Refill"},
    {"category": "Youtube Adwords Views"},
    {"category": "Youtube Likes Cheapest Refill ♻️"},
    {"category": "YouTube Likes | Refill"},
    {"category": "Youtube Likes | No Refill"},
    {"category": "Youtube Subscribers [ Best 🌟 ] ᴺᴱᵂ"},
    {"category": "Youtube Subscribers | Non Drop [ Refill ]"},
    {"category": "Youtube Views | SOCIAL NATIVE ADS"},
    {"category": "Youtube Comments"},
    {"category": "YouTube Watchtime | Lifetime Guarantee"},
    {"category": "YouTube Subscribers [Country Targeted]"},
    {"category": "YouTube | Shorts Service"},
    {"category": "YouTube Live Stream Chat Comments"},
    {"category": "Youtube Views | Livetream | 100% Concurrent Viewers"},
    {"category": "Facebook Indian 🇮🇳 Services"},
    {"category": "Facebook Profile Followers"},
    {"category": "Facebook Followers [ Cheapest ✨ ] ᴺᴱᵂ"},
    {"category": "Facebook Page Followers"},
    {"category": "Facebook Page Likes + Followers"},
    {"category": "Facebook Group Member | Updated"},
    {"category": "Facebook Friends Request"},
    {"category": "Facebook Post Likes | Updated"},
    {"category": "Facebook Post Reactions 👍❤️😂😥😮🥰😡"},
    {"category": "Facebook Reels Video Views"},
    {"category": "Facebook Share [ Post ]"},
    {"category": "Facebook | Indian 🇮🇳 Post Reaction"},
    {"category": "Facebook Reel Views [Cheap]"},
    {"category": "Facebook Story Views"},
    {"category": "Facebook Comment Services"},
    {"category": "Facebook Live Stream Views"},
    {"category": "Facebook 60K Minutes Live | Monetization"},
    {"category": "Facebook Page Reviews"},
    {"category": "Twitter Followers | Refill ♻️"},
    {"category": "Twitter Likes"},
    {"category": "Twitter Retweets"},
    {"category": "Twitter Video View"},
    {"category": "Twitter Tweet Views"},
    {"category": "Twitter Others Services"},
    {"category": "Tiktok Views [ Working ] ᴺᴱᵂ"},
    {"category": "TikTok Video Views | New Update"},
    {"category": "Tiktok Followers [ Best Update 🌟 ] ᴺᴱᵂ"},
    {"category": "Tiktok Followers Updated [ Best 🌟 ] ᴺᴱᵂ"},
    {"category": "TikTok Followers ᴺᴱᵂ Update ⭐ | Fast Working"},
    {"category": "TikTok Followers | High Quality"},
    {"category": "TikTok Likes + Views"},
    {"category": "TikTok Likes | New Update Working"},
    {"category": "TikTok Likes | Cheapest"},
    {"category": "ᴺᴱᵂ TikTok Live Stream Viewers"},
    {"category": "TikTok Shares Services"},
    {"category": "Tiktok Story Service"},
    {"category": "TikTok Save Services"},
    {"category": "Tiktok Comments Services"},
    {"category": "TikTok Comments [NIGERIA]"},
    {"category": "Telegram Members Non Drop"},
    {"category": "Telegram Indian 🇮🇳 Member"},
    {"category": "Telegram Cheap Member"},
    {"category": "Telegram Member High Quality"},
    {"category": "Telegram Zero Drop Members | HQ Quality | Cheapest"},
    {"category": "Telegram Member Refill"},
    {"category": "Telegram | Reactions 👍 ❤️ 🔥 👎💩🤮😈]"},
    {"category": "Telegram Premium Members [ Cheapest ]"},
    {"category": "Telegram Premium Members [ Recommended ]"},
    {"category": "Telegram Premium Members [ Instant Server ]"},
    {"category": "Telegram Views"},
    {"category": "Telegram Post Views | Target"},
    {"category": "Telegram Post Views | Always Updating"},
    {"category": "Telegram Post Views | Auto"},
    {"category": "Telegram Post View ᴺᴱᵂ"},
    {"category": "Telegram Last Post View Best Working"},
    {"category": "Telegram Comments"},
    {"category": "Spotify Saves"},
    {"category": "Spotify Follower"},
    {"category": "Spotify Plays"},
    {"category": "Discord Services"},
    {"category": "Soundcloud Followers"},
    {"category": "Pinterest Services"},
    {"category": "Clubhouse Services"},
    {"category": "Dripfeed Services"},
    {"category": "Twitch All Services"},
    {"category": "LinkedIn Services Updated"},
    {"category": "LinkedIn New Followers Update"},
    {"category": "Review & Ratings ⭐⭐⭐⭐⭐"},
    {"category": "Report Spam Account 🚫"},
    {"category": "Private"},
    {"category": "Instagram Followers [ Cheapest Stable] ᴺᴱᵂ"},
    {"category": "App Review (PLAYSTORE & APPSTORE)"},
    {"category": "Telegram Reactions [ Cheapest ] ᴺᴱᵂ"},
  ];
  // --- END: LOCAL FALLBACK DATA ---

  /// Fetches the list of available social media categories from the API.
  Future<List<SocialCategory>> fetchCategories() async {
    print('fetchCategories CALLED');
    const url = 'https://maxplug.xyz/app/service/boost/categories';
    final dio = ref.read(apiServiceProvider);

    try {
      final response = await dio.get(url);

      if (response.statusCode == 200 && response.data is List) {
        // Map API JSON list to the SocialCategory model
        return (response.data as List)
            .map((json) => SocialCategory.fromJson(json))
            .toList();
      }

      // If status code is acceptable but data is malformed, throw, which will be caught below
      throw Exception('Invalid category response format or empty data.');
    } on DioException catch (e) {
      // API or Network error occurred, use fallback
      final errorMessage = e.response?.data?['message'] ?? e.message;
      print(
        'API Error (DioException): Failed to fetch categories: $errorMessage. Using local fallback.',
      );
    } catch (e) {
      // General error (like the one thrown above if data is malformed), use fallback
      print(
        'General Error: An unexpected error occurred: $e. Using local fallback.',
      );
    }

    // FALLBACK LOGIC: If the try block failed, map and return the local data.
    return _localCategoryFallbackData
        .map((json) => SocialCategory.fromJson(json))
        .toList();
  }

  /// Fetches the list of services (plans) available for a given category name.
  Future<List<SocialService>> fetchServices(String categoryName) async {
    // IMPORTANT: URL-encode the category name as it contains spaces and special characters
    print('categoryName');
    print(categoryName);
    final encodedCategory = Uri.encodeComponent(categoryName);
    final dio = ref.read(apiServiceProvider);
    final url = 'https://maxplug.xyz/app/service/boost/plans/$encodedCategory';
    // final url = 'https://maxplug.xyz/app/service/boost/plans/$encodedCategory';

    try {
      final response = await dio.get(url);

      if (response.statusCode == 200 && response.data is List) {
        // Map API JSON list to the SocialService model
        return (response.data as List)
            .map((json) => SocialService.fromJson(json))
            .toList();
      }
      throw Exception('Invalid service response format or empty data.');
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['message'] ?? e.message;
      throw Exception(
        'Failed to fetch services for $categoryName: $errorMessage',
      );
    } catch (e) {
      throw Exception(
        'An unexpected error occurred while fetching services: $e',
      );
    }
  }

  /// Submits the final order to the API.
  Future<Map<String, dynamic>> submitOrder({
    required String category,
    required String serviceId, // Maps to 'plan' in the API body
    required int quantity,
    required String link,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        orderUrl,
        data: {
          "category": category,
          "plan": serviceId,
          "quantity": quantity,
          "link": link,
          "service": "boost", // Required service type
        },
      );

      if (response.statusCode == 200 && response.data is Map) {
        // Assuming success returns a map (e.g., {'message': 'Order successful'})
        return response.data as Map<String, dynamic>;
      }

      // Attempt to throw message if status is not 200 but message is present
      if (response.data != null && response.data['message'] != null) {
        throw Exception(response.data['message']);
      }

      throw Exception(
        'Order submission failed with status ${response.statusCode}',
      );
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['message'] ?? e.message;
      throw Exception('Order submission failed: $errorMessage');
    } catch (e) {
      throw Exception('An unexpected error occurred during submission: $e');
    }
  }
}
