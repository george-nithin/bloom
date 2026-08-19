import 'package:flutter/material.dart';
import '../../models/daily_story.dart';
import 'package:cached_network_image/cached_network_image.dart';

class StoryViewerScreen extends StatefulWidget {
  final DailyStory story;

  const StoryViewerScreen({Key? key, required this.story}) : super(key: key);

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animController = AnimationController(vsync: this);
    
    _loadStory(story: widget.story, animateToPage: false);
    
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animController.stop();
        _animController.reset();
        setState(() {
          if (_currentIndex + 1 < widget.story.images.length) {
            _currentIndex += 1;
            _loadStory(story: widget.story);
          } else {
            // Out of bounds - close
            Navigator.of(context).pop();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _loadStory({required DailyStory story, bool animateToPage = true}) {
    _animController.stop();
    _animController.reset();
    _animController.duration = const Duration(seconds: 5); // 5 seconds per image
    _animController.forward();

    if (animateToPage) {
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 1),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onTapDown(TapDownDetails details) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double dx = details.globalPosition.dx;

    if (dx < screenWidth / 3) {
      // Tap on left third - go back
      setState(() {
        if (_currentIndex - 1 >= 0) {
          _currentIndex -= 1;
          _loadStory(story: widget.story);
        } else {
          // If at first, reset current
          _loadStory(story: widget.story);
        }
      });
    } else {
      // Tap on right two thirds - go forward
      setState(() {
        if (_currentIndex + 1 < widget.story.images.length) {
          _currentIndex += 1;
          _loadStory(story: widget.story);
        } else {
          // Done with story
          Navigator.of(context).pop();
        }
      });
    }
  }
  
  void _onLongPressStart(LongPressStartDetails details) {
    _animController.stop();
  }
  
  void _onLongPressEnd(LongPressEndDetails details) {
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.story.images.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text("No images in this story", style: TextStyle(color: Colors.white))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapDown: _onTapDown,
        onLongPressStart: _onLongPressStart,
        onLongPressEnd: _onLongPressEnd,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe
              itemCount: widget.story.images.length,
              itemBuilder: (context, i) {
                return CachedNetworkImage(
                  imageUrl: widget.story.images[i],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                  errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.white)),
                );
              },
            ),
            
            // Gradient top shadow for readability
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Progress Bars
            Positioned(
              top: 50,
              left: 10,
              right: 10,
              child: Row(
                children: widget.story.images.asMap().entries.map((entry) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: _buildProgressBar(entry.key),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Header
            Positioned(
              top: 70,
              left: 10,
              right: 10,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.pink,
                    child: Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.story.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(int index) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        double value = 0.0;
        if (index < _currentIndex) {
          value = 1.0;
        } else if (index == _currentIndex) {
          value = _animController.value;
        }
        return LinearProgressIndicator(
          value: value,
          backgroundColor: Colors.white.withOpacity(0.3),
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          minHeight: 2,
        );
      },
    );
  }
}
