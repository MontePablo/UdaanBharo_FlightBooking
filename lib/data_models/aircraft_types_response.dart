import 'package:udaan_bharo/data_models/search_flight_response.dart';

class AircraftTypesResponse {
  String status;
  String message;
  AircraftTypesData data;

  AircraftTypesResponse({
    this.status = "",
    this.message = "",
    AircraftTypesData? data,
  }) : data = data ?? AircraftTypesData();

  factory AircraftTypesResponse.fromJson(Map<String, dynamic> json) => AircraftTypesResponse(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    data: json["data"] != null ? AircraftTypesData.fromJson(json["data"]) : AircraftTypesData(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class AircraftTypesData {
  List<AircraftType> aircraftTypes;
  String search;
  SearchFlightPagination pagination;

  AircraftTypesData({
    this.aircraftTypes = const [],
    this.search = "",
    SearchFlightPagination? pagination,
  }) : pagination = pagination ?? SearchFlightPagination();

  factory AircraftTypesData.fromJson(Map<String, dynamic> json) => AircraftTypesData(
    aircraftTypes: json["aircraft_types"] == null ? [] : List<AircraftType>.from(json["aircraft_types"]!.map((x) => AircraftType.fromJson(x))),
    search: json["search"] ?? "",
    pagination: json["pagination"] != null ? SearchFlightPagination.fromJson(json["pagination"]) : SearchFlightPagination(),
  );

  Map<String, dynamic> toJson() => {
    "aircraft_types": List<dynamic>.from(aircraftTypes.map((x) => x.toJson())),
    "search": search,
    "pagination": pagination.toJson(),
  };
}

class AircraftType {
  String aircraft;

  AircraftType({
    this.aircraft = "",
  });

  factory AircraftType.fromJson(Map<String, dynamic> json) => AircraftType(
    aircraft: json["aircraft"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "aircraft": aircraft,
  };
}