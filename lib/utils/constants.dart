
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

enum MyEnumConstants{
    IS_LOGGED_IN
}
class MyConstants{
  static double sh=0;
  static double sw=0;
  static int homeBannerCount=0;
   BuildContext context;

 MyConstants(this.context) {
   sh=MediaQuery.of(context).size.height;
   sw=MediaQuery.of(context).size.width;
   if (kDebugMode) {
     print("sh="+sh.toString()+"sw="+sw.toString());
   }
 }
}
