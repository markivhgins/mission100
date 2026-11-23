import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../data/medical_articles.dart';

class HealthFeedScreen extends StatefulWidget {
  const HealthFeedScreen({super.key});

  @override
  State<HealthFeedScreen> createState() => _HealthFeedScreenState();
}

class _HealthFeedScreenState extends State<HealthFeedScreen> {
  // Feed Mode: 0 = Medical Guides & Articles, 1 = Health Videos
  int _feedMode = 0;

  // Article categories
  String _articleCategory = 'All';
  final List<String> _articleCategories = [
    'All',
    'Heart Health',
    'Longevity',
    'Diabetes',
    'Nutrition',
    'Mental Health',
    'Diagnostics',
  ];

  // Video tabs & state
  String _activeVideoTab = 'All';
  final List<String> _videoTabs = ['All', 'Yoga & Exercise', 'Diet', 'Awareness'];
  bool _isLoadingVideos = true;
  List<dynamic> _videoItems = [];

  final List<dynamic> _staticYogaVideos = [
    {
      'type': 'VIDEO',
      'category': 'Yoga & Exercise',
      'title': '15 Min Morning Yoga Routine',
      'description': 'Start your day with this invigorating 15-minute full body morning yoga flow for flexibility and energy.',
      'thumbnailUrl': 'https://img.youtube.com/vi/VaoV1PrYft4/0.jpg',
      'contentUrl': 'https://www.youtube.com/watch?v=VaoV1PrYft4',
      'authorId': {'profile': {'firstName': 'Dr. Laxmi', 'lastName': 'Singh (Yoga Expert)'}},
    },
    {
      'type': 'VIDEO',
      'category': 'Yoga & Exercise',
      'title': 'Yoga for Beginners - Deep Stretch & Mobility',
      'description': 'Gentle 20-minute yoga practice tailored for beginners to improve posture and relieve stress.',
      'thumbnailUrl': 'https://img.youtube.com/vi/v7AYKMP6rOE/0.jpg',
      'contentUrl': 'https://www.youtube.com/watch?v=v7AYKMP6rOE',
      'authorId': {'profile': {'firstName': 'Dr. Laxmi', 'lastName': 'Singh (Yoga Expert)'}},
    },
    {
      'type': 'VIDEO',
      'category': 'Yoga & Exercise',
      'title': 'Yoga Therapy for Lower Back Pain Relief',
      'description': 'Targeted spinal stretches and core stability exercises to eliminate lower back stiffness.',
      'thumbnailUrl': 'https://img.youtube.com/vi/XeXz8fIZDCE/0.jpg',
      'contentUrl': 'https://www.youtube.com/watch?v=XeXz8fIZDCE',
      'authorId': {'profile': {'firstName': 'Dr. Laxmi', 'lastName': 'Singh (Yoga Expert)'}},
    },
  ];
  String? _videoError;
  int _currentVideoPage = 1;
  bool _hasMoreVideos = true;
  bool _isLoadMoreRunning = false;
  final ScrollController _videoScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _videoScrollController.addListener(_loadMoreVideos);
    _fetchVideos();
  }

  @override
  void dispose() {
    _videoScrollController.removeListener(_loadMoreVideos);
    _videoScrollController.dispose();
    super.dispose();
  }

  List<MedicalArticle> get _filteredArticles {
    if (_articleCategory == 'All') {
      return medicalArticles;
    }
    return medicalArticles.where((a) {
      return a.category.toLowerCase() == _articleCategory.toLowerCase();
    }).toList();
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'heart health':
        return const Color(0xFFEF4444);
      case 'longevity':
        return const Color(0xFF059669);
      case 'diabetes':
        return const Color(0xFFF59E0B);
      case 'nutrition':
        return const Color(0xFF10B981);
      case 'mental health':
        return const Color(0xFF8B5CF6);
      case 'diagnostics':
      case 'health checkups':
      default:
        return const Color(0xFF0EA5E9);
    }
  }

  Future<void> _fetchVideos({bool generate = false, bool isLoadMore = false}) async {
    if (isLoadMore) {
      setState(() => _isLoadMoreRunning = true);
    } else {
      setState(() {
        _isLoadingVideos = true;
        _videoError = null;
        if (generate) {
          _currentVideoPage = 1;
          _videoItems.clear();
        }
      });
    }

    String? categoryParam;
    if (_activeVideoTab == 'Yoga & Exercise') categoryParam = 'Yoga';
    if (_activeVideoTab == 'Diet') categoryParam = 'Diet';
    if (_activeVideoTab == 'Awareness') categoryParam = 'Awareness';

    try {
      final response = await api.get(
        '/content',
        queryParameters: {
          'page': _currentVideoPage,
          'limit': 10,
          'category': ?categoryParam,
          'type': 'VIDEO',
          if (generate) 'generate': 'true',
        },
      );

      if (response.data['success'] == true) {
        final newItems = response.data['data'] as List<dynamic>;
        if (newItems.isEmpty) {
          _hasMoreVideos = false;
        }
        final pagination = response.data['pagination'] ?? {};
        final totalPages = pagination['pages'] ?? 1;

        setState(() {
          if (isLoadMore) {
            _videoItems.addAll(newItems);
          } else {
            _videoItems = (_activeVideoTab == 'All' || _activeVideoTab == 'Yoga & Exercise')
                ? [..._staticYogaVideos, ...newItems]
                : newItems;
          }
          _hasMoreVideos = _currentVideoPage < totalPages;
          _isLoadingVideos = false;
          _isLoadMoreRunning = false;
        });
      } else {
        setState(() {
          _videoError = response.data['error'] ?? 'Failed to load videos';
          _isLoadingVideos = false;
          _isLoadMoreRunning = false;
        });
      }
    } catch (e) {
      setState(() {
        if (!isLoadMore) {
          _videoItems = List.from(_staticYogaVideos);
          _videoError = null;
        }
        _isLoadingVideos = false;
        _isLoadMoreRunning = false;
      });
    }
  }

  void _loadMoreVideos() async {
    if (_videoScrollController.position.pixels >= _videoScrollController.position.maxScrollExtent - 200) {
      if (_hasMoreVideos && !_isLoadingVideos && !_isLoadMoreRunning) {
        _currentVideoPage++;
        await _fetchVideos(isLoadMore: true);
      }
    }
  }

  void _playVideoInline(BuildContext context, String videoUrl) {
    final uri = Uri.parse(videoUrl);
    String? videoId;

    if (uri.host.contains('youtube.com')) {
      videoId = uri.queryParameters['v'];
    } else if (uri.host.contains('youtu.be')) {
      videoId = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }

    if (videoId == null || videoId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid YouTube video link')));
      return;
    }

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
      ),
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              YoutubePlayer(
                controller: controller,
                aspectRatio: 16 / 9,
              ),
            ],
          ),
        );
      },
    ).then((_) {
      controller.close();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
                onPressed: () => context.pop(),
              )
            : null,
        title: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Image.asset(
                'assets/logo.png',
                width: 30,
                height: 30,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.local_hospital_rounded, color: Color(0xFF059669), size: 24),
              ),
              const SizedBox(width: 8),
              const Text(
                'Mission100 Health Feed',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded, color: Color(0xFF334155)),
            tooltip: 'Saved Articles',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Saved articles will appear here'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(132),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segmented Toggle: Medical Guides & Articles vs Health Videos
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _feedMode = 0),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _feedMode == 0 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _feedMode == 0
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.menu_book_rounded,
                                  size: 16,
                                  color: _feedMode == 0 ? const Color(0xFF059669) : const Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Medical Guides',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _feedMode == 0 ? FontWeight.w800 : FontWeight.w600,
                                    color: _feedMode == 0 ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _feedMode = 1),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _feedMode == 1 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _feedMode == 1
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  size: 16,
                                  color: _feedMode == 1 ? const Color(0xFF059669) : const Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Health Videos',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _feedMode == 1 ? FontWeight.w800 : FontWeight.w600,
                                    color: _feedMode == 1 ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Category Filter Pills
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _feedMode == 0 ? _articleCategories.length : _videoTabs.length,
                  itemBuilder: (context, index) {
                    final cat = _feedMode == 0 ? _articleCategories[index] : _videoTabs[index];
                    final isSelected = _feedMode == 0 ? _articleCategory == cat : _activeVideoTab == cat;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            if (_feedMode == 0) {
                              _articleCategory = cat;
                            } else {
                              _activeVideoTab = cat;
                              _currentVideoPage = 1;
                              _videoItems.clear();
                              _fetchVideos();
                            }
                          });
                        },
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFF059669),
                        checkmarkColor: Colors.white,
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF059669) : const Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Quick Action Bar (Medicine & Checkups)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => context.push('/medicine'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.local_pharmacy_rounded, color: Color(0xFFB45309), size: 14),
                              SizedBox(width: 4),
                              Text('Pharmacy Store', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Color(0xFF92400E))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => context.push('/checkups'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.biotech_rounded, color: Color(0xFF059669), size: 14),
                              SizedBox(width: 4),
                              Text('Health Packages', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Color(0xFF065F46))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: _feedMode == 0 ? _buildArticlesList() : _buildVideosList(),
    );
  }

  // ─── ARTICLES TAB ───
  Widget _buildArticlesList() {
    final articles = _filteredArticles;

    if (articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.article_outlined, size: 48, color: Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            Text(
              'No articles found for "$_articleCategory"',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        final catColor = _getCategoryColor(article.category);

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              context.push('/article_detail', extra: article);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Badge & Reading Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.category.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: catColor,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 13, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            article.readingTime,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Title
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Excerpt
                  Text(
                    article.excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 10),

                  // Author & Read Button
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFF059669).withValues(alpha: 0.12),
                        child: const Icon(Icons.person_rounded, size: 14, color: Color(0xFF059669)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          article.authorName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Read Guide',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: catColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.arrow_forward_ios_rounded, size: 11, color: catColor),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── VIDEOS TAB ───
  Widget _buildVideosList() {
    if (_isLoadingVideos) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_videoError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $_videoError', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => _fetchVideos(), child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_videoItems.isEmpty) {
      return const Center(child: Text('No videos found for this category.'));
    }

    return ListView.builder(
      controller: _videoScrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _videoItems.length + (_isLoadMoreRunning ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _videoItems.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        final item = _videoItems[index];
        return _buildVideoCard(item);
      },
    );
  }

  Widget _buildVideoCard(dynamic item) {
    final category = item['category'] ?? 'Wellness';
    final title = item['title'] ?? '';
    final description = item['description'] ?? '';

    String authorName = 'Mission100 Specialist';
    if (item['authorId'] != null && item['authorId']['profile'] != null) {
      final profile = item['authorId']['profile'];
      final first = profile['firstName'] ?? '';
      final last = profile['lastName'] ?? '';
      if (first.isNotEmpty || last.isNotEmpty) {
        authorName = '$first $last'.trim();
      }
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _playVideoInline(context, item['contentUrl'] ?? ''),
            child: Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
              ),
              child: Stack(
                children: [
                  Center(
                    child: item['thumbnailUrl'] != null
                        ? Image.network(
                            item['thumbnailUrl'],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.play_circle_fill, size: 56, color: Colors.white),
                          )
                        : const Icon(Icons.play_circle_fill, size: 56, color: Colors.white),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Watch', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: const Color(0xFF059669).withValues(alpha: 0.1),
                      child: const Icon(Icons.person, size: 12, color: Color(0xFF059669)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      authorName,
                      style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
