

import '../network/network_api_service.dart';
import '../network/urls.dart';

class AircraftTypesRepo{
  BaseApiServices apiServices=NetworkApiService();

  Future<dynamic> fetch(dynamic data) async{
    try{
      dynamic response= await apiServices.postApi(AppUrl.aircraftTypes,data);
      return response;
    }catch(e){
      print(e.toString());
    }
  }
}