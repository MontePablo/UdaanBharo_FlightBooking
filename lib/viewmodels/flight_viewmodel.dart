

import 'dart:ffi';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:udaan_bharo/data_models/aircraft_types_response.dart';
import 'package:udaan_bharo/data_models/airlines_response.dart';
import 'package:udaan_bharo/data_models/airports_response.dart';
import 'package:udaan_bharo/data_models/common_request.dart';
import 'package:udaan_bharo/data_models/flight_detail_request.dart';
import 'package:udaan_bharo/data_models/flight_detail_response.dart';
import 'package:udaan_bharo/data_models/search_flight_request.dart';
import 'package:udaan_bharo/data_models/search_flight_response.dart';
import 'package:udaan_bharo/repositories/aircraft_types_repo.dart';
import 'package:udaan_bharo/repositories/airlines_repo.dart';
import 'package:udaan_bharo/repositories/arrival_airport_repo.dart';
import 'package:udaan_bharo/repositories/departure_airport_repo.dart';
import 'package:udaan_bharo/repositories/search_flight_repo.dart';
import '../repositories/flight_detail_repo.dart';
import '../utils/Utilities.dart';

class FlightViewmodel with ChangeNotifier{
  bool isLoading=false;
  AirlinesResponse? dataAirlines;
  AircraftTypesResponse? dataAircraftTypes;
  AirportsResponse? dataArrivalAirports;
  AirportsResponse? dataDepartureAirports;
  SearchFlightResponse? dataSearchFlights;
  List<Flight> flights=[];   //as pagination is needed.
  FlightDetailResponse? dataFlightDetails;


  final arrivalAirlinesRepo=ArrivalAirportRepo();
  final departureAirlinesRepo=DepartureAirportRepo();
  final searchFlightRepo=SearchFlightRepo();
  final aircraftRepo=AircraftTypesRepo();
  final airlinesRepo=AirlinesRepo();
  final flightDetailRepo=FlightDetailRepo();

  void setLoading(bool value){
    isLoading=value;
    notifyListeners();
  }



  void fetchAirlines(BuildContext context,CommonRequest data) async{
    setLoading(true);
    airlinesRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if(value!=null) {
        dataAirlines = AirlinesResponse.fromJson(value);
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode?print("$error\n$stackTrace"):"";
      Utility.flushbarErrorMsg("$error", context);
    });
  }
  void fetchAircrafts(BuildContext context,CommonRequest data) async{
    setLoading(true);
    aircraftRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if(value!=null) {
        dataAircraftTypes = AircraftTypesResponse.fromJson(value);
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode?print("$error\n$stackTrace"):"";
      Utility.flushbarErrorMsg("$error", context);
    });
  }
  void fetchArrivalAirports(BuildContext context,CommonRequest data) async{
    setLoading(true);
    arrivalAirlinesRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if(value!=null) {
        dataArrivalAirports = AirportsResponse.fromJson(value);
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode?print("$error\n$stackTrace"):"";
      Utility.flushbarErrorMsg("$error", context);
    });
  }
  void fetchDepartureAirports(BuildContext context,CommonRequest data) async{
    setLoading(true);
    departureAirlinesRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if(value!=null) {
        dataDepartureAirports = AirportsResponse.fromJson(value);
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode?print("$error\n$stackTrace"):"";
      Utility.flushbarErrorMsg("$error", context);
    });
  }
  Future<void> fetchSearchFlight(BuildContext context, SearchFlightRequest data) async {
    setLoading(true);
    searchFlightRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if (value != null) {
        dataSearchFlights = SearchFlightResponse.fromJson(value);
        if (data.page == 1) {
          flights = dataSearchFlights!.data.flights; // fresh search, reset
        } else {
          flights.addAll(dataSearchFlights!.data.flights); // pagination, append
        }
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode ? print("$error\n$stackTrace") : "";
      Utility.flushbarErrorMsg("$error", context);
    });
  }
  void fetchFlightDetail(BuildContext context,FlightDetailRequest data) async{
    setLoading(true);
    flightDetailRepo.fetch(data.toJson())
        .then((value) {
      setLoading(false);
      if(value!=null) {
        dataFlightDetails = FlightDetailResponse.fromJson(value);
        notifyListeners();
      }
    }).onError((error, stackTrace) {
      setLoading(false);
      kDebugMode?print("$error\n$stackTrace"):"";
      Utility.flushbarErrorMsg("$error", context);
    });
  }

}