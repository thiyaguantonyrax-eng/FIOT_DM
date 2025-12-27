import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoadingHelperload {
  static Widget loaderWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 8,
            child: SizedBox(
              height: 60,
              width: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blueGrey),
                    ),
                  ),
                  Image.asset(
                    "assets/images/FIOTALTEREDLOGO.png",
                    height: 30,
                    width: 30,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 25),
        Text("Please Wait...",style: TextStyle(color: Colors.black,fontSize: 18,fontWeight: FontWeight.bold))
      ],
    );
  }
}
