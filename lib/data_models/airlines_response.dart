import 'package:udaan_bharo/data_models/search_flight_response.dart';

class AirlinesResponse {
  String status;
  String message;
  AirlinesData data;

  AirlinesResponse({
    this.status = "",
    this.message = "",
    AirlinesData? data,
  }) : data = data ?? AirlinesData();

  factory AirlinesResponse.fromJson(Map<String, dynamic> json) => AirlinesResponse(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    data: json["data"] != null ? AirlinesData.fromJson(json["data"]) : AirlinesData(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class AirlinesData {
  List<Airline> airlines;
  String search;
  SearchFlightPagination pagination;

  AirlinesData({
    this.airlines = const [],
    this.search = "",
    SearchFlightPagination? pagination,
  }) : pagination = pagination ?? SearchFlightPagination();

  factory AirlinesData.fromJson(Map<String, dynamic> json) => AirlinesData(
    airlines: json["airlines"] == null ? [] : List<Airline>.from(json["airlines"]!.map((x) => Airline.fromJson(x))),
    search: json["search"] ?? "",
    pagination: json["pagination"] != null ? SearchFlightPagination.fromJson(json["pagination"]) : SearchFlightPagination(),
  );

  Map<String, dynamic> toJson() => {
    "airlines": List<dynamic>.from(airlines.map((x) => x.toJson())),
    "search": search,
    "pagination": pagination.toJson(),
  };
}

class Airline {
  String airline;

  Airline({
    this.airline = "",
  });

  factory Airline.fromJson(Map<String, dynamic> json) => Airline(
    airline: json["airline"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "airline": airline,
  };
}