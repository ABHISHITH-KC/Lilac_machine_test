import 'package:flutter/material.dart';
import 'package:movie_explore_app/view/moviedetiled.dart';
import '../core/Api_service.dart';
import '../models/movie_model.dart';
import '../models/search_result_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();

  List<MovieModelDart> trendingMovies = [];
  List<MovieModelDart> upcomingMovies = [];
  List<SearchResultModel> searchResults = [];

  bool isLoading = true;
  bool isSearching = false;
  bool isMoreLoading = false;

  int currentPage = 1;
  int totalResults = 0;
  String currentQuery = "";

  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadMovies();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          !isMoreLoading &&
          searchResults.length < totalResults) {
        loadMore();
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> loadMovies() async {
    setState(() {
      isLoading = true;
      isSearching = false;
    });

    List<String> trendingTitles = ["Avengers", "Batman", "Superman", "Inception"];
    List<String> upcomingTitles = ["Dune", "Joker", "Interstellar", "Tenet"];

    List<MovieModelDart> tempTrending = [];
    List<MovieModelDart> tempUpcoming = [];

    for (String title in trendingTitles) {
      final movie = await api.fetchMovie(title: title);
      if (movie != null && movie.response == "True") {
        tempTrending.add(movie);
      }
    }

    for (String title in upcomingTitles) {
      final movie = await api.fetchMovie(title: title);
      if (movie != null && movie.response == "True") {
        tempUpcoming.add(movie);
      }
    }

    setState(() {
      trendingMovies = tempTrending;
      upcomingMovies = tempUpcoming;
      isLoading = false;
    });
  }

  Future<void> searchMovie(String query) async {
    if (query.isEmpty) {
      loadMovies();
      return;
    }

    setState(() {
      isLoading = true;
      isSearching = true;
      currentQuery = query;
      currentPage = 1;
      searchResults = [];
    });

    final response = await api.searchMovies(query, page: currentPage);

    setState(() {
      if (response != null && response.success) {
        searchResults = response.results;
        totalResults = response.totalResults;
      }
      isLoading = false;
    });
  }

  Future<void> loadMore() async {
    setState(() => isMoreLoading = true);
    currentPage++;

    final response = await api.searchMovies(currentQuery, page: currentPage);

    setState(() {
      if (response != null && response.success) {
        searchResults.addAll(response.results);
      }
      isMoreLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Find"),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: "Saved"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: controller,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Movie",
                    hintStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(Icons.search, color: Colors.white),
                    suffixIcon: isSearching
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.white),
                            onPressed: () {
                              controller.clear();
                              loadMovies();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                  ),
                  onSubmitted: (value) => searchMovie(value),
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : isSearching
                      ? buildSearchResults()
                      : buildHomeContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHomeContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (trendingMovies.isNotEmpty) buildBanner(trendingMovies.first),
          SizedBox(height: 20),
          if (trendingMovies.isNotEmpty) ...[
            sectionTitle("Trending Movie Near You"),
            horizontalList(trendingMovies),
          ],
          SizedBox(height: 20),
          if (upcomingMovies.isNotEmpty) ...[
            sectionTitle("Upcoming"),
            horizontalList(upcomingMovies),
          ],
          SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget buildSearchResults() {
    if (searchResults.isEmpty) {
      return Center(
          child: Text("No results found",
              style: TextStyle(color: Colors.white70)));
    }
    return ListView.builder(
      controller: scrollController,
      padding: EdgeInsets.symmetric(horizontal: 12),
      itemCount: searchResults.length + (isMoreLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == searchResults.length) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final movie = searchResults[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MovieDetailScreen(movie.imdbId)),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 15),
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.horizontal(left: Radius.circular(15)),
                  child: Image.network(
                    movie.poster != "N/A"
                        ? movie.poster
                        : "https://via.placeholder.com/150",
                    width: 80,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          movie.title,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 5),
                        Text(
                          "${movie.year} • ${movie.type}",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
                SizedBox(width: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildBanner(MovieModelDart movie) {
    return Stack(
      children: [
        Container(
          height: 300,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                movie.poster != "N/A"
                    ? movie.poster
                    : "https://via.placeholder.com/300",
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Container(
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Colors.black],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                movie.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                "${movie.year} • ${movie.genre}",
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {},
                child: Text("▶ Watch Now"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget horizontalList(List<MovieModelDart> movies) {
    return Container(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => MovieDetailScreen(movie.imdbId)),
              );
            },
            child: Container(
              width: 120,
              margin: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(
                  image: NetworkImage(
                    movie.poster != "N/A"
                        ? movie.poster
                        : "https://via.placeholder.com/150",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
