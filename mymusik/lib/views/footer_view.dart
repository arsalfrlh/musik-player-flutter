import 'package:flutter/material.dart';
import 'package:mymusik/viewmodels/song_viewmodel.dart';
import 'package:mymusik/viewmodels/user_viewmodel.dart';
import 'package:mymusik/views/home_view.dart';
import 'package:mymusik/views/playlist_view.dart';
import 'package:provider/provider.dart';

class FooterView extends StatefulWidget {
  const FooterView({super.key});

  @override
  State<FooterView> createState() => _FooterViewState();
}

class _FooterViewState extends State<FooterView> {
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SongViewmodel>().localHomeSong();
      context.read<UserViewmodel>().getUser();
    });
  }

  final pages = [
    const HomeView(),
    const Text("Search Page"),
    const PlaylistView(),
    const Text("Setting Page"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      // FOOTER NAVBAR BARU
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.shade200.withOpacity(0.5),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,

            currentIndex: currentIndex,
            onTap: (index) => setState(() => currentIndex = index),

            selectedItemColor: Colors.orange.shade800,
            unselectedItemColor: Colors.grey.shade500,

            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 11,
            ),

            items: [
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.home_outlined,
                  size: currentIndex == 0 ? 28 : 24,
                ),
                activeIcon: Icon(
                  Icons.home_rounded,
                  size: 28,
                  color: Colors.orange.shade800,
                ),
                label: "Home",
              ),

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.search,
                  size: currentIndex == 1 ? 28 : 24,
                ),
                activeIcon: Icon(
                  Icons.search_rounded,
                  size: 28,
                  color: Colors.orange.shade800,
                ),
                label: "Search",
              ),

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.playlist_play_outlined,
                  size: currentIndex == 2 ? 28 : 24,
                ),
                activeIcon: Icon(
                  Icons.playlist_play_rounded,
                  size: 28,
                  color: Colors.orange.shade800,
                ),
                label: "Playlist",
              ),

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.person_outline,
                  size: currentIndex == 3 ? 28 : 24,
                ),
                activeIcon: Icon(
                  Icons.settings,
                  size: 28,
                  color: Colors.orange.shade800,
                ),
                label: "Setting",
              ),
            ],
          ),
        ),
      ),
    );
  }
}