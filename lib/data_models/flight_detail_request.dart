class FlightDetailRequest {
  int id;

  FlightDetailRequest({
    this.id = 0,
  });

  factory FlightDetailRequest.fromJson(Map<String, dynamic> json) => FlightDetailRequest(
    id: json["id"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
  };
}