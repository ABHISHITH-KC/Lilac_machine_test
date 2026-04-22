import 'dart:convert';

class SearchResultModel {
  final String title;
  final String year;
  final String imdbId;
  final String type;
  final String poster;

  SearchResultModel({
    required this.title,
    required this.year,
    required this.imdbId,
    required this.type,
    required this.poster,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) =>
      SearchResultModel(
        title: json["Title"] ?? "",
        year: json["Year"] ?? "",
        imdbId: json["imdbID"] ?? "",
        type: json["Type"] ?? "",
        poster: json["Poster"] ?? "N/A",
      );
}

class SearchResponse {
  final List<SearchResultModel> results;
  final int totalResults;
  final bool success;

  SearchResponse({
    required this.results,
    required this.totalResults,
    required this.success,
  });

  factory SearchResponse.fromJson(String body) {
    final json = jsonDecode(body);
    if (json["Response"] == "True") {
      return SearchResponse(
        results: List<SearchResultModel>.from(
          json["Search"].map((x) => SearchResultModel.fromJson(x)),
        ),
        totalResults: int.tryParse(json["totalResults"] ?? "0") ?? 0,
        success: true,
      );
    }
    return SearchResponse(results: [], totalResults: 0, success: false);
  }
}
