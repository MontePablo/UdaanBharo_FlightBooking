class SearchFlightRequest {
  String from;
  String to;
  int passengers;
  String sortBy;
  String date;
  int page;
  int limit;
  SearchFlightFilters filters;

  SearchFlightRequest({
    this.from = "",
    this.to = "",
    this.passengers = 0,
    this.sortBy = "",
    this.date="",
    this.page = 1,
    this.limit = 10,
    SearchFlightFilters? filters,
  }) : filters = filters ?? SearchFlightFilters();

  factory SearchFlightRequest.fromJson(Map<String, dynamic> json) => SearchFlightRequest(
    from: json["from"] ?? "",
    to: json["to"] ?? "",
    passengers: json["passengers"] ?? 0,
    sortBy: json["sort_by"] ?? "",
    page: json["page"] ?? 0,
    limit: json["limit"] ?? 0,
    date: json["date"] ?? "",
    filters: json["filters"] != null ? SearchFlightFilters.fromJson(json["filters"]) : SearchFlightFilters(),
  );

  Map<String, dynamic> toJson() => {
    "from": from,
    "to": to,
    "passengers": passengers,
    "sort_by": sortBy,
    "date": date,
    "page": page,
    "limit": limit,
    "filters": filters.toJson(),
  };
}

class SearchFlightFilters {
  String airline;
  int priceMin;
  int priceMax;
  int stops;
  String aircraftType;

  SearchFlightFilters({
    this.airline = "",
    this.priceMin = 0,
    this.priceMax = 0,
    this.stops = 0,
    this.aircraftType = "",
  });

  factory SearchFlightFilters.fromJson(Map<String, dynamic> json) => SearchFlightFilters(
    airline: json["airline"] ?? "",
    priceMin: json["price_min"] ?? 0,
    priceMax: json["price_max"] ?? 0,
    stops: json["stops"] ?? 0,
    aircraftType: json["aircraft_type"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "airline": airline,
    "price_min": priceMin,
    "price_max": priceMax,
    "stops": stops,
    "aircraft_type": aircraftType,
  };
}