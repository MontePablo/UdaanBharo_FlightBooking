import 'package:flutter/material.dart';
import 'package:udaan_bharo/storage/shared_preferences.dart';
import '../custom_widgets/common_custom_widgets.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool obscurePassword = true;
  bool rememberMe = true;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo,
              Colors.blue,
              Colors.lightBlue,
            ],
          ),
        ),

        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MyConstants.sw * .045,
            ),

            child: Column(
              children: [

                /// HEADER
                SizedBox(
                  height: MyConstants.sh * .24,

                  child: Stack(
                    children: [

                      /// decorative clouds
                      Positioned(
                        top: MyConstants.sh * .015,
                        left: MyConstants.sw * .05,
                        child: Container(
                          width: MyConstants.sw * .12,
                          height: MyConstants.sh * .012,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius:
                            BorderRadius.circular(50),
                          ),
                        ),
                      ),

                      Positioned(
                        top: MyConstants.sh * .045,
                        right: MyConstants.sw * .12,
                        child: Container(
                          width: MyConstants.sw * .18,
                          height: MyConstants.sh * .014,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius:
                            BorderRadius.circular(50),
                          ),
                        ),
                      ),

                      Positioned(
                        left: 0,
                        top: MyConstants.sh * .03,

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              "Welcome Back!",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                FontWeight.bold,
                                fontSize:
                                MyConstants.sw * .085,
                              ),
                            ),

                            SizedBox(
                              height:
                              MyConstants.sh * .006,
                            ),

                            Text(
                              "Log in to continue planning\nyour next adventure",
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.3,
                                fontSize:
                                MyConstants.sw * .038,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Positioned(
                        right: -10,
                        bottom: 0,

                        child: Image.asset(
                          "assets/images/plane.png",
                          width: MyConstants.sw * .42,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),

                /// LOGIN CARD
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MyConstants.sh * .02,
                    ),

                    child: CommonRoundedCard(
                      color: Colors.white,
                      paddingGap: MyConstants.sw * .045,

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          /// EMAIL
                          Text(
                            "Email",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize:
                              MyConstants.sw * .034,
                            ),
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .008,
                          ),

                          TextField(
                            controller:
                            emailController,

                            decoration:
                            _inputDecoration(
                              "Enter your email",
                              Icons.email_outlined,
                            ),
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .012,
                          ),

                          /// PASSWORD LABEL
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                            children: [

                              Text(
                                "Password",
                                style: TextStyle(
                                  color:
                                  Colors.black54,
                                  fontSize:
                                  MyConstants
                                      .sw *
                                      .034,
                                ),
                              ),

                              TextButton(
                                onPressed: () {},

                                style:
                                TextButton.styleFrom(
                                  padding:
                                  EdgeInsets.zero,
                                  minimumSize:
                                  Size.zero,
                                  tapTargetSize:
                                  MaterialTapTargetSize
                                      .shrinkWrap,
                                ),

                                child: Text(
                                  "Forgot Password?",
                                  style: TextStyle(
                                    fontSize:
                                    MyConstants
                                        .sw *
                                        .032,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .005,
                          ),

                          TextField(
                            controller:
                            passwordController,
                            obscureText:
                            obscurePassword,

                            decoration:
                            _inputDecoration(
                              "Enter your password",
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon:
                              IconButton(
                                icon: Icon(
                                  obscurePassword
                                      ? Icons
                                      .visibility
                                      : Icons
                                      .visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    obscurePassword =
                                    !obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .004,
                          ),

                          /// REMEMBER ME
                          Row(
                            children: [

                              Transform.scale(
                                scale: .85,
                                child: Checkbox(
                                  value:
                                  rememberMe,
                                  activeColor:
                                  Colors.blue,
                                  onChanged:
                                      (value) {
                                    setState(() {
                                      rememberMe =
                                          value ??
                                              false;
                                    });
                                  },
                                ),
                              ),

                              Text(
                                "Remember me",
                                style: TextStyle(
                                  fontSize:
                                  MyConstants
                                      .sw *
                                      .034,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .008,
                          ),

                          /// LOGIN BUTTON
                          SizedBox(
                            width: double.infinity,
                            height:
                            MyConstants.sh *
                                .052,

                            child: ElevatedButton(
                              onPressed: () {
                                MySharedPreferences().saveAsLoggedIn();
                                Navigator.pushReplacementNamed(context, MyRoutes.homeRoute);

                              },

                              style:
                              ElevatedButton
                                  .styleFrom(
                                backgroundColor:
                                Colors.black,

                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    MyConstants
                                        .sw *
                                        .04,
                                  ),
                                ),
                              ),

                              child: Text(
                                "Log In",
                                style:
                                TextStyle(
                                  color:
                                  Colors.white,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                  fontSize:
                                  MyConstants
                                      .sw *
                                      .04,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .012,
                          ),

                          /// DIVIDER
                          Row(
                            children: [

                              Expanded(
                                child: Divider(
                                  color: Colors
                                      .grey
                                      .shade300,
                                ),
                              ),

                              Padding(
                                padding:
                                EdgeInsets.symmetric(
                                  horizontal:
                                  MyConstants
                                      .sw *
                                      .02,
                                ),
                                child: Text(
                                  "or continue with",
                                  style:
                                  TextStyle(
                                    color: Colors
                                        .black54,
                                    fontSize:
                                    MyConstants
                                        .sw *
                                        .03,
                                  ),
                                ),
                              ),

                              Expanded(
                                child: Divider(
                                  color: Colors
                                      .grey
                                      .shade300,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(
                            height:
                            MyConstants.sh * .012,
                          ),

                          /// SOCIAL
                          Row(
                            children: [

                              Expanded(
                                child:
                                _socialButton(
                                  Icons
                                      .g_mobiledata,
                                  "Google",
                                ),
                              ),

                              SizedBox(
                                width:
                                MyConstants
                                    .sw *
                                    .025,
                              ),

                              Expanded(
                                child:
                                _socialButton(
                                  Icons.apple,
                                  "Apple",
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          Center(
                            child: RichText(
                              text: TextSpan(
                                style:
                                TextStyle(
                                  color:
                                  Colors.black54,
                                  fontSize:
                                  MyConstants
                                      .sw *
                                      .034,
                                ),

                                children: const [

                                  TextSpan(
                                    text:
                                    "Don't have an account? ",
                                  ),

                                  TextSpan(
                                    text:
                                    "Sign Up",
                                    style:
                                    TextStyle(
                                      color:
                                      Colors
                                          .blue,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,

      hintStyle: TextStyle(
        fontSize: MyConstants.sw * .034,
      ),

      filled: true,
      fillColor: Colors.grey.shade100,

      contentPadding: EdgeInsets.symmetric(
        vertical: MyConstants.sh * .014,
      ),

      prefixIcon: Icon(
        icon,
        size: MyConstants.sw * .055,
      ),

      border: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          MyConstants.sw * .04,
        ),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _socialButton(
      IconData icon,
      String title,
      ) {
    return Container(
      height: MyConstants.sh * .05,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(
          MyConstants.sw * .04,
        ),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),

      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.center,
        children: [

          Icon(
            icon,
            size: MyConstants.sw * .06,
          ),

          SizedBox(
            width: MyConstants.sw * .01,
          ),

          Text(
            title,
            style: TextStyle(
              fontSize:
              MyConstants.sw * .032,
            ),
          ),
        ],
      ),
    );
  }
}