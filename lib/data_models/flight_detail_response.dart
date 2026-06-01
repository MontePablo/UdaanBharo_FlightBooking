import 'package:udaan_bharo/data_models/search_flight_response.dart';

class FlightDetailResponse {
  String status;
  String message;
  FlightDetailData data;

  FlightDetailResponse({
    this.status = "",
    this.message = "",
    FlightDetailData? data,
  }) : data = data ?? FlightDetailData();

  factory FlightDetailResponse.fromJson(Map<String, dynamic> json) => FlightDetailResponse(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    data: json["data"] != null ? FlightDetailData.fromJson(json["data"]) : FlightDetailData(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data.toJson(),
  };
}

class FlightDetailData {
  FlightDetail flightDetails;
  List<FlightPassenger> passengers;
  FlightBookingInfo bookingInfo;

  FlightDetailData({
    FlightDetail? flightDetails,
    this.passengers = const [],
    FlightBookingInfo? bookingInfo,
  }) : flightDetails = flightDetails ?? FlightDetail(),
        bookingInfo = bookingInfo ?? FlightBookingInfo();

  factory FlightDetailData.fromJson(Map<String, dynamic> json) => FlightDetailData(
    flightDetails: json["flight_details"] != null ? FlightDetail.fromJson(json["flight_details"]) : FlightDetail(),
    passengers: json["passengers"] == null ? [] : List<FlightPassenger>.from(json["passengers"]!.map((x) => FlightPassenger.fromJson(x))),
    bookingInfo: json["booking_info"] != null ? FlightBookingInfo.fromJson(json["booking_info"]) : FlightBookingInfo(),
  );

  Map<String, dynamic> toJson() => {
    "flight_details": flightDetails.toJson(),
    "passengers": List<dynamic>.from(passengers.map((x) => x.toJson())),
    "booking_info": bookingInfo.toJson(),
  };
}

class FlightDetail {
  int id;
  String airlineName;
  String airlineLogo;
  String flightId;
  String flightNumber;
  FlightEndpoint departure;
  FlightEndpoint arrival;
  String duration;
  String aircraftType;
  int stops;
  String terminal;
  String gate;
  String flightClass;

  FlightDetail({
    this.id = 0,
    this.airlineName = "",
    this.airlineLogo = "",
    this.flightId = "",
    this.flightNumber = "",
    FlightEndpoint? departure,
    FlightEndpoint? arrival,
    this.duration = "",
    this.aircraftType = "",
    this.stops = 0,
    this.terminal = "",
    this.gate = "",
    this.flightClass = "",
  }) : departure = departure ?? FlightEndpoint(),
        arrival = arrival ?? FlightEndpoint();

  factory FlightDetail.fromJson(Map<String, dynamic> json) => FlightDetail(
    id: json["id"] ?? 0,
    airlineName: json["airline_name"] ?? "",
    airlineLogo: json["airline_logo"] ?? "",
    flightId: json["flight_id"] ?? "",
    flightNumber: json["flight_number"] ?? "",
    departure: json["departure"] != null ? FlightEndpoint.fromJson(json["departure"]) : FlightEndpoint(),
    arrival: json["arrival"] != null ? FlightEndpoint.fromJson(json["arrival"]) : FlightEndpoint(),
    duration: json["duration"] ?? "",
    aircraftType: json["aircraft_type"] ?? "",
    stops: json["stops"] ?? 0,
    terminal: json["terminal"] ?? "",
    gate: json["gate"] ?? "",
    flightClass: json["class"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "airline_name": airlineName,
    "airline_logo": airlineLogo,
    "flight_id": flightId,
    "flight_number": flightNumber,
    "departure": departure.toJson(),
    "arrival": arrival.toJson(),
    "duration": duration,
    "aircraft_type": aircraftType,
    "stops": stops,
    "terminal": terminal,
    "gate": gate,
    "class": flightClass,
  };
}

class FlightPassenger {
  int passengerNumber;
  String title;
  String name;
  String seat;
  String profilePicture;

  FlightPassenger({
    this.passengerNumber = 0,
    this.title = "",
    this.name = "",
    this.seat = "",
    this.profilePicture = "",
  });

  factory FlightPassenger.fromJson(Map<String, dynamic> json) => FlightPassenger(
    passengerNumber: json["passenger_number"] ?? 0,
    title: json["title"] ?? "",
    name: json["name"] ?? "",
    seat: json["seat"] ?? "",
    profilePicture: json["profile_picture"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "passenger_number": passengerNumber,
    "title": title,
    "name": name,
    "seat": seat,
    "profile_picture": profilePicture,
  };
}

class FlightBookingInfo {
  int totalPassengers;
  String bookingReference;
  String bookingDate;
  String barcode;

  FlightBookingInfo({
    this.totalPassengers = 0,
    this.bookingReference = "",
    this.bookingDate = "",
    this.barcode = "",
  });

  factory FlightBookingInfo.fromJson(Map<String, dynamic> json) => FlightBookingInfo(
    totalPassengers: json["total_passengers"] ?? 0,
    bookingReference: json["booking_reference"] ?? "",
    bookingDate: json["booking_date"] ?? "",
    barcode: json["barcode"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "total_passengers": totalPassengers,
    "booking_reference": bookingReference,
    "booking_date": bookingDate,
    "barcode": barcode,
  };
}