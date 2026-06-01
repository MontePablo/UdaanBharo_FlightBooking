

import 'package:another_flushbar/flushbar.dart';
import 'package:another_flushbar/flushbar_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'constants.dart';


class Utility {
  static toastMsg(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  static flushbarPositiveMsg(String msg, BuildContext context) {
    showFlushbar(
        context: context,
        flushbar: Flushbar(
          forwardAnimationCurve: Curves.decelerate,
          reverseAnimationCurve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: EdgeInsets.all(15),
          message: msg,
          borderRadius: BorderRadius.circular(20),
          title: "Success!",
          backgroundColor: Colors.green,
          titleColor: Colors.white,
          positionOffset: 20,
          icon: Icon(
            Icons.add_alert_rounded,
            size: 28,
            color: Colors.white,
          ),
          duration: Duration(seconds: 3),
        )..show(context));
  }

  static flushbarErrorMsg(String msg, BuildContext context) {
    showFlushbar(
        context: context,
        flushbar: Flushbar(
          forwardAnimationCurve: Curves.decelerate,
          reverseAnimationCurve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: EdgeInsets.all(15),
          borderRadius: BorderRadius.circular(20),
          message: msg,
          backgroundColor: Colors.red,
          title: "Oups!",
          titleColor: Colors.white,
          flushbarPosition: FlushbarPosition.TOP,
          icon: Icon(
            Icons.error,
            size: 28,
            color: Colors.white,
          ),
          positionOffset: 20,
          duration: Duration(seconds: 3),
        )..show(context));
  }

  static snackBarMsg(String msg, BuildContext context) {
    return ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  static focusChange(BuildContext context, FocusNode current, FocusNode next) {
    current.unfocus();
    FocusScope.of(context).requestFocus(next);
  }

  static showLoadingDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              height: MyConstants.sh*.05,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpinKitCircle(
                    color: Theme.of(context).primaryColor,
                    size: 50.0,
                  ),
                  const SizedBox(width: 16.0),
                  Text(text),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  static closeLoadingDialog(BuildContext context){
    Navigator.of(context).pop();
  }

  static void showAlertDialog(BuildContext context,Widget widget){
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor:
            Colors.transparent, // Set background color to transparent
            contentPadding: EdgeInsets.zero,
            elevation: 0,
            content: widget,
          );
        });
  }
  static void showCustomDialog(BuildContext context,Widget widget){
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return widget;
      },
    );
  }
}
