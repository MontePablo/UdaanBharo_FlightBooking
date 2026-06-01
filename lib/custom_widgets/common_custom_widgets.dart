import 'dart:async';
import 'package:flutter/material.dart';
import 'package:udaan_bharo/utils/colors.dart';

import '../data_models/search_flight_response.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';


class CommonRoundedCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final double paddingGap;

  const CommonRoundedCard({
    super.key,
    required this.child,
    required this.color,
    this.paddingGap = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(paddingGap),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(MyConstants.sw * .07),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: child,
    );
  }
}


class CommonBlackButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const CommonBlackButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: MyConstants.sh * .062,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(MyConstants.sw * .05),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: MyConstants.sw * .041,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class FlightCard extends StatelessWidget {
  final Flight flight;

  const FlightCard({
    super.key,
    required this.flight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MyConstants.sw * .68,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          /// TOP PART
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: MyConstants.sw * .04,
              vertical: MyConstants.sh * .014,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(MyConstants.sw * .05),
                topRight: Radius.circular(MyConstants.sw * .05),
              ),
            ),
            child: Column(
              children: [

                Text(
                  flight.airlineName,                          // trip.airline → flight.airlineName
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w900,
                    fontSize: MyConstants.sw * .048,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                SizedBox(height: MyConstants.sh * .012),

                /// FLIGHT INFO
                Row(
                  children: [

                    /// LEFT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            flight.departure.time,             // trip.fromTime → flight.departure.time
                            style: TextStyle(
                              color: const Color(0xff5D84FF),
                              fontSize: MyConstants.sw * .022,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          SizedBox(height: MyConstants.sh * .003),

                          RichText(
                            overflow: TextOverflow.visible,
                            text: TextSpan(
                              children: [

                                TextSpan(
                                  text: flight.departure.airportCode,   // trip.fromCode → flight.departure.airportCode
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: MyConstants.sw * .055,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),

                                WidgetSpan(
                                  child: SizedBox(width: MyConstants.sw * .005),
                                ),

                                TextSpan(
                                  text: flight.departure.city,          // trip.fromCity → flight.departure.city
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: MyConstants.sw * .020,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: MyConstants.sw * .015),

                    /// CENTER
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Icon(
                          Icons.flight,
                          color: Colors.blueAccent.shade400,
                          size: MyConstants.sw * .045,
                        ),

                        SizedBox(height: MyConstants.sh * .002),

                        Text(
                          flight.duration,                     // trip.duration → flight.duration
                          style: TextStyle(
                            fontSize: MyConstants.sw * .022,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(width: MyConstants.sw * .015),

                    /// RIGHT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [

                          Text(
                            flight.arrival.time,               // trip.toTime → flight.arrival.time
                            style: TextStyle(
                              color: const Color(0xff5D84FF),
                              fontSize: MyConstants.sw * .022,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          SizedBox(height: MyConstants.sh * .003),

                          RichText(
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.visible,
                            text: TextSpan(
                              children: [

                                TextSpan(
                                  text: flight.arrival.city,           // trip.toCity → flight.arrival.city
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: MyConstants.sw * .020,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),

                                WidgetSpan(
                                  child: SizedBox(width: MyConstants.sw * .005),
                                ),

                                TextSpan(
                                  text: flight.arrival.airportCode,    // trip.toCode → flight.arrival.airportCode
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: MyConstants.sw * .055,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: MyConstants.sh * .012),

                /// DATE ROW
                // NOTE: Flight model has no date field — use searchParams.date
                // where you build FlightCard, or add date as a parameter if needed.
                // Keeping both sides consistent:
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Text(
                      flight.departure.time,                   // closest available — swap with date if passed separately
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: MyConstants.sw * .026,
                      ),
                    ),

                    Text(
                      flight.arrival.time,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: MyConstants.sw * .026,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// DASHED DIVIDER + CUTOUTS
          Stack(
            clipBehavior: Clip.none,
            children: [

              Container(height: 1, color: Colors.white),

              Positioned(
                left: -(MyConstants.sw * .03),
                top: -(MyConstants.sw * .03),
                child: Container(
                  width: MyConstants.sw * .06,
                  height: MyConstants.sw * .06,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xffF4F6FB),
                  ),
                ),
              ),

              Positioned(
                right: -(MyConstants.sw * .03),
                top: -(MyConstants.sw * .03),
                child: Container(
                  width: MyConstants.sw * .06,
                  height: MyConstants.sw * .06,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xffF4F6FB),
                  ),
                ),
              ),

              Positioned.fill(
                child: Row(
                  children: List.generate(
                    30,
                        (index) => Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: MyConstants.sw * .001),
                        height: 1,
                        color: index.isEven ? Colors.grey.shade300 : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          /// BOTTOM PART
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: MyConstants.sw * .04,
              vertical: MyConstants.sh * .010,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(MyConstants.sw * .05),
                bottomRight: Radius.circular(MyConstants.sw * .05),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                /// PRICE
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "${flight.price.currency} ${flight.price.amount}",  // trip.price → flight.price.amount + currency
                      style: TextStyle(
                        color: const Color(0xff3D7DFF),
                        fontWeight: FontWeight.w700,
                        fontSize: MyConstants.sw * .055,
                      ),
                    ),

                    Text(
                      "/person",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: MyConstants.sw * .022,
                      ),
                    ),
                  ],
                ),

                /// BUTTON
                SizedBox(
                  height: MyConstants.sh * .042,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, MyRoutes.flightDetailRoute,arguments: [flight.id]);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: MyConstants.sw * .055),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(MyConstants.sw * .08),
                      ),
                    ),
                    child: Text(
                      "Select Flight",
                      style: TextStyle(
                        fontSize: MyConstants.sw * .024,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}




class BottomNavItem extends StatelessWidget {
  const BottomNavItem({
    super.key,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(
        MyConstants.sw * .04,
      ),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: MyConstants.sw * .11,
        width: MyConstants.sw * .11,
        decoration: BoxDecoration(
          color: selected
              ? Colors.blueAccent.shade400
              : Colors.transparent,
          borderRadius: BorderRadius.circular(
            MyConstants.sw * .04,
          ),
        ),
        child: Icon(
          icon,
          color: selected
              ? Colors.white
              : Colors.grey,
          size: MyConstants.sw * .055,
        ),
      ),
    );
  }
}
