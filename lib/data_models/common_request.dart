
//for Aircraft Airline Arrival Departure Request
class CommonRequest {
  String search;
  int limit;
  int page;

  CommonRequest({
    this.search = "",
    this.limit = 0,
    this.page = 0,
  });

  factory CommonRequest.fromJson(Map<String, dynamic> json) => CommonRequest(
    search: json["search"] ?? "",
    limit: json["limit"] ?? 0,
    page: json["page"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "search": search,
    "limit": limit,
    "page": page,
  };
}