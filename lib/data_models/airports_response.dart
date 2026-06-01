import 'package:udaan_bharo/data_models/search_flight_response.dart';
//arrival & departure airports
class AirportsResponse {
  String status;
  String message;
  DepartureAirportData data;

  AirportsResponse({
    this.status = "",
    this.message = "",
    DepartureAirportData? data,
  }) : data = data ?? DepartureAirportData();

  factory AirportsResponse.fromJson(Map<String, dynamic> json) => AirportsResponse(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    data: json["data"] != null ? DepartureAirportData.fromJson(json["data"]) : DepartureAirportData(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class DepartureAirportData {
  List<Airport> airports;
  String search;
  SearchFlightPagination pagination;

  DepartureAirportData({
    this.airports = const [],
    this.search = "",
    SearchFlightPagination? pagination,
  }) : pagination = pagination ?? SearchFlightPagination();

  factory DepartureAirportData.fromJson(Map<String, dynamic> json) => DepartureAirportData(
    airports: json["airports"] == null ? [] : List<Airport>.from(json["airports"]!.map((x) => Airport.fromJson(x))),
    search: json["search"] ?? "",
    pagination: json["pagination"] != null ? SearchFlightPagination.fromJson(json["pagination"]) : SearchFlightPagination(),
  );

  Map<String, dynamic> toJson() => {
    "airports": List<dynamic>.from(airports.map((x) => x.toJson())),
    "search": search,
    "pagination": pagination.toJson(),
  };
}

class Airport {
  String airportCode;
  String city;
  int flightCount;

  Airport({
    this.airportCode = "",
    this.city = "",
    this.flightCount = 0,
  });

  factory Airport.fromJson(Map<String, dynamic> json) => Airport(
    airportCode: json["airport_code"] ?? "",
    city: json["city"] ?? "",
    flightCount: json["flight_count"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "airport_code": airportCode,
    "city": city,
    "flight_count": flightCount,
  };
}