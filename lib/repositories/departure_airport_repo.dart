
import '../network/network_api_service.dart';
import '../network/urls.dart';

class DepartureAirportRepo{
  BaseApiServices apiServices=NetworkApiService();

  Future<dynamic> fetch(dynamic data) async{
    try{
      dynamic response= await apiServices.postApi(AppUrl.departureAirports,data);
      return response;
    }catch(e){
      print(e.toString());
    }
  }
}