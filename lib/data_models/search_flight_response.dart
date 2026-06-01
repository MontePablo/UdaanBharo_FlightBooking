import 'package:udaan_bharo/data_models/search_flight_request.dart';

class SearchFlightResponse {
  String status;
  String message;
  SearchFlightData data;

  SearchFlightResponse({
    this.status = "",
    this.message = "",
    SearchFlightData? data,
  }) : data = data ?? SearchFlightData();

  factory SearchFlightResponse.fromJson(Map<String, dynamic> json) => SearchFlightResponse(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    data: json["data"] != null ? SearchFlightData.fromJson(json["data"]) : SearchFlightData(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class SearchFlightData {
  SearchFlightSearchParams searchParams;
  List<Flight> flights;
  SearchFlightPagination pagination;

  SearchFlightData({
    SearchFlightSearchParams? searchParams,
    this.flights = const [],
    SearchFlightPagination? pagination,
  }) : searchParams = searchParams ?? SearchFlightSearchParams(),
        pagination = pagination ?? SearchFlightPagination();

  factory SearchFlightData.fromJson(Map<String, dynamic> json) => SearchFlightData(
    searchParams: json["search_params"] != null ? SearchFlightSearchParams.fromJson(json["search_params"]) : SearchFlightSearchParams(),
    flights: json["flights"] == null ? [] : List<Flight>.from(json["flights"]!.map((x) => Flight.fromJson(x))),
    pagination: json["pagination"] != null ? SearchFlightPagination.fromJson(json["pagination"]) : SearchFlightPagination(),
  );

  Map<String, dynamic> toJson() => {
    "search_params": searchParams.toJson(),
    "flights": List<dynamic>.from(flights.map((x) => x.toJson())),
    "pagination": pagination.toJson(),
  };
}

class SearchFlightSearchParams {
  String from;
  String to;
  String date;
  int passengers;
  String sortBy;
  SearchFlightFilters filters;

  SearchFlightSearchParams({
    this.from = "",
    this.to = "",
    this.date = "",
    this.passengers = 0,
    this.sortBy = "",
    SearchFlightFilters? filters,
  }) : filters = filters ?? SearchFlightFilters();

  factory SearchFlightSearchParams.fromJson(Map<String, dynamic> json) => SearchFlightSearchParams(
    from: json["from"] ?? "",
    to: json["to"] ?? "",
    date: json["date"] ?? "",
    passengers: json["passengers"] ?? 0,
    sortBy: json["sort_by"] ?? "",
    filters: json["filters"] != null ? SearchFlightFilters.fromJson(json["filters"]) : SearchFlightFilters(),
  );

  Map<String, dynamic> toJson() => {
    "from": from,
    "to": to,
    "date": date,
    "passengers": passengers,
    "sort_by": sortBy,
    "filters": filters.toJson(),
  };
}

class Flight {
  int id;
  String airlineName;
  String airlineLogo;
  String flightNumber;
  FlightEndpoint departure;
  FlightEndpoint arrival;
  String duration;
  FlightPrice price;
  String aircraftType;
  int stops;
  String createdAt;
  String updatedAt;

  Flight({
    this.id = 0,
    this.airlineName = "",
    this.airlineLogo = "",
    this.flightNumber = "",
    FlightEndpoint? departure,
    FlightEndpoint? arrival,
    this.duration = "",
    FlightPrice? price,
    this.aircraftType = "",
    this.stops = 0,
    this.createdAt = "",
    this.updatedAt = "",
  }) : departure = departure ?? FlightEndpoint(),
        arrival = arrival ?? FlightEndpoint(),
        price = price ?? FlightPrice();

  factory Flight.fromJson(Map<String, dynamic> json) => Flight(
    id: json["id"] ?? 0,
    airlineName: json["airline_name"] ?? "",
    airlineLogo: json["airline_logo"] ?? "",
    flightNumber: json["flight_number"] ?? "",
    departure: json["departure"] != null ? FlightEndpoint.fromJson(json["departure"]) : FlightEndpoint(),
    arrival: json["arrival"] != null ? FlightEndpoint.fromJson(json["arrival"]) : FlightEndpoint(),
    duration: json["duration"] ?? "",
    price: json["price"] != null ? FlightPrice.fromJson(json["price"]) : FlightPrice(),
    aircraftType: json["aircraft_type"] ?? "",
    stops: json["stops"] ?? 0,
    createdAt: json["created_at"] ?? "",
    updatedAt: json["updated_at"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "airline_name": airlineName,
    "airline_logo": airlineLogo,
    "flight_number": flightNumber,
    "departure": departure.toJson(),
    "arrival": arrival.toJson(),
    "duration": duration,
    "price": price.toJson(),
    "aircraft_type": aircraftType,
    "stops": stops,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}

class FlightEndpoint {
  String time;
  String airportCode;
  String city;

  FlightEndpoint({
    this.time = "",
    this.airportCode = "",
    this.city = "",
  });

  factory FlightEndpoint.fromJson(Map<String, dynamic> json) => FlightEndpoint(
    time: json["time"] ?? "",
    airportCode: json["airport_code"] ?? "",
    city: json["city"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "time": time,
    "airport_code": airportCode,
    "city": city,
  };
}

class FlightPrice {
  int amount;
  String currency;

  FlightPrice({
    this.amount = 0,
    this.currency = "",
  });

  factory FlightPrice.fromJson(Map<String, dynamic> json) => FlightPrice(
    amount: json["amount"] ?? 0,
    currency: json["currency"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "amount": amount,
    "currency": currency,
  };
}

class SearchFlightPagination {
  int total;
  int totalPages;
  int currentPage;
  int limit;
  bool hasNextPage;
  bool hasPrevPage;

  SearchFlightPagination({
    this.total = 0,
    this.totalPages = 0,
    this.currentPage = 0,
    this.limit = 0,
    this.hasNextPage = false,
    this.hasPrevPage = false,
  });

  factory SearchFlightPagination.fromJson(Map<String, dynamic> json) => SearchFlightPagination(
    total: json["total"] ?? 0,
    totalPages: json["totalPages"] ?? 0,
    currentPage: json["currentPage"] ?? 0,
    limit: json["limit"] ?? 0,
    hasNextPage: json["hasNextPage"] ?? false,
    hasPrevPage: json["hasPrevPage"] ?? false,
  );

  Map<String, dynamic> toJson() => {
    "total": total,
    "totalPages": totalPages,
    "currentPage": currentPage,
    "limit": limit,
    "hasNextPage": hasNextPage,
    "hasPrevPage": hasPrevPage,
  };
}