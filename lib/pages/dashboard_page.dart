import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:udaan_bharo/data_models/airports_response.dart';
import 'package:udaan_bharo/data_models/common_request.dart';
import 'package:udaan_bharo/data_models/search_flight_request.dart';
import 'package:udaan_bharo/data_models/search_flight_response.dart';
import 'package:udaan_bharo/viewmodels/flight_viewmodel.dart';
import '../custom_widgets/dummy_datas.dart';
import '../custom_widgets/common_custom_widgets.dart';
import '../storage/shared_preferences.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';

// ── SharedPreferences key constants ─────────────────────────────────────────
class _PrefKeys {
  static const fromCode = 'dashboard_from_code';
  static const fromLabel = 'dashboard_from_label';
  static const toCode = 'dashboard_to_code';
  static const toLabel = 'dashboard_to_label';
  static const date = 'dashboard_date';
  static const passengers = 'dashboard_passengers';
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late FlightViewmodel flightViewmodel;
  SearchFlightRequest searchFlightRequest = SearchFlightRequest();

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final FocusNode _fromFocus = FocusNode();
  final FocusNode _toFocus = FocusNode();
  final GlobalKey _fromFieldKey = GlobalKey();
  final GlobalKey _toFieldKey = GlobalKey();

  String? _activeDropdown;
  List<Airport> _filteredDeparture = [];
  List<Airport> _filteredArrival = [];

  double _fromDropdownTop = 0;
  double _toDropdownTop = 0;
  double _dropdownLeft = 0;
  double _dropdownWidth = 0;

  int selectedNavIndex = 0; //fake nav items

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    flightViewmodel = Provider.of<FlightViewmodel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      flightViewmodel.fetchArrivalAirports( //previusly called in didchangedependency but as only need to call once, so called here
          context, CommonRequest(limit: 100, page: 1));
      flightViewmodel.fetchDepartureAirports(
          context, CommonRequest(limit: 100, page: 1));
    });
    _loadSavedSearchState();

    _fromFocus.addListener(() {
      if (_fromFocus.hasFocus) {
        _computeDropdownPositions();
        setState(() {
          _activeDropdown = 'from';
          _filteredDeparture =
              flightViewmodel.dataDepartureAirports?.data.airports ?? [];
        });
      }
    });

    _toFocus.addListener(() {
      if (_toFocus.hasFocus) {
        _computeDropdownPositions();
        setState(() {
          _activeDropdown = 'to';
          _filteredArrival =
              flightViewmodel.dataArrivalAirports?.data.airports ?? [];
        });
      }
    });
  }

  /// Reads the last saved search state from SharedPreferences and pre-fills
  /// all the relevant fields/controllers so the user sees them on first load.
  Future<void> _loadSavedSearchState() async {
    final prefs = MySharedPreferences();

    final fromCode = await prefs.getString(_PrefKeys.fromCode);
    final fromLabel = await prefs.getString(_PrefKeys.fromLabel);
    final toCode = await prefs.getString(_PrefKeys.toCode);
    final toLabel = await prefs.getString(_PrefKeys.toLabel);
    final date = await prefs.getString(_PrefKeys.date);
    final passengersStr = await prefs.getString(_PrefKeys.passengers);

    setState(() {
      if (fromCode != null && fromLabel != null) {
        searchFlightRequest.from = fromCode;
        _fromController.text = fromLabel;
      }
      if (toCode != null && toLabel != null) {
        searchFlightRequest.to = toCode;
        _toController.text = toLabel;
      }
      if (date != null && date.isNotEmpty) {
        searchFlightRequest.date = date;
      }
      if (passengersStr != null) {
        searchFlightRequest.passengers = int.tryParse(passengersStr) ?? 0;
      }
    });
  }

  /// Persists the current From selection to SharedPreferences.
  Future<void> _saveFrom(Airport airport) async {
    final prefs = MySharedPreferences();
    await prefs.saveString(_PrefKeys.fromCode, airport.airportCode);
    await prefs.saveString(
        _PrefKeys.fromLabel, '${airport.city} (${airport.airportCode})');
  }

  /// Persists the current To selection to SharedPreferences.
  Future<void> _saveTo(Airport airport) async {
    final prefs = MySharedPreferences();
    await prefs.saveString(_PrefKeys.toCode, airport.airportCode);
    await prefs.saveString(
        _PrefKeys.toLabel, '${airport.city} (${airport.airportCode})');
  }

  /// Persists the selected date to SharedPreferences.
  Future<void> _saveDate(String date) async {
    final prefs = MySharedPreferences();
    await prefs.saveString(_PrefKeys.date, date);
  }

  /// Persists the passenger count to SharedPreferences.
  Future<void> _savePassengers(int count) async {
    final prefs = MySharedPreferences();
    await prefs.saveString(_PrefKeys.passengers, count.toString());
  }

  void _computeDropdownPositions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fromBox =
      _fromFieldKey.currentContext?.findRenderObject() as RenderBox?;
      if (fromBox != null) {
        final fromOffset = fromBox.localToGlobal(Offset.zero);
        setState(() {
          _fromDropdownTop = fromOffset.dy + fromBox.size.height + 4;
          _dropdownLeft = fromOffset.dx;
          _dropdownWidth = fromBox.size.width;
        });
      }

      final toBox =
      _toFieldKey.currentContext?.findRenderObject() as RenderBox?;
      if (toBox != null) {
        final toOffset = toBox.localToGlobal(Offset.zero);
        setState(() {
          _toDropdownTop = toOffset.dy + toBox.size.height + 4;
        });
      }
    });
  }

  @override
  void dispose() {
    flightViewmodel.dataSearchFlights = null;
    flightViewmodel.dataDepartureAirports = null;
    flightViewmodel.dataArrivalAirports = null;
    flightViewmodel.dataAirlines = null;
    flightViewmodel.dataFlightDetails = null;

    _fromController.dispose();
    _toController.dispose();
    _fromFocus.dispose();
    _toFocus.dispose();
    super.dispose();
  }


  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<FlightViewmodel>(
      builder:
          (BuildContext context, FlightViewmodel viewmodel, Widget? child) {
        if (_filteredDeparture.isEmpty && _activeDropdown == 'from') {
          _filteredDeparture =
              viewmodel.dataDepartureAirports?.data.airports ?? [];
        }
        if (_filteredArrival.isEmpty && _activeDropdown == 'to') {
          _filteredArrival =
              viewmodel.dataArrivalAirports?.data.airports ?? [];
        }

        return GestureDetector(
          onTap: _dismissDropdown,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Stack(
              children: [
                // ── MAIN CONTENT ──────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.blueAccent.shade400,
                        Colors.grey.shade200,
                      ],
                      stops: const [0.0, 0.35],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        SizedBox(height: MyConstants.sh * .018),

                        // ── HEADER ────────────────────────────────────────
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MyConstants.sw * .055,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Plan your trip',
                                style: TextStyle(
                                  fontSize: MyConstants.sw * .075,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              CircleAvatar(
                                radius: MyConstants.sw * .055,
                                backgroundColor: Colors.white,
                                child: CircleAvatar(
                                  radius: MyConstants.sw * .045,
                                  backgroundImage: const NetworkImage(
                                    'https://i.pravatar.cc/150?img=32',
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),

                        SizedBox(height: MyConstants.sh * .03),

                        // ── SEARCH CARD ───────────────────────────────────
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MyConstants.sw * .05,
                          ),
                          child: CommonRoundedCard(
                            color: Colors.white.withOpacity(.55),
                            paddingGap: MyConstants.sw * .05,
                            child: Column(
                              children: [
                                /// FROM + TO + SWAP
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Column(
                                      children: [
                                        // ── FROM field ───────────────────
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'From',
                                              style: TextStyle(
                                                color:
                                                const Color(0xff9A9A9A),
                                                fontSize:
                                                MyConstants.sw * .031,
                                              ),
                                            ),
                                            SizedBox(
                                                height:
                                                MyConstants.sh * .004),
                                            KeyedSubtree(
                                              key: _fromFieldKey,
                                              child: TextField(
                                                controller: _fromController,
                                                focusNode: _fromFocus,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize:
                                                  MyConstants.sw * .042,
                                                ),
                                                decoration:
                                                const InputDecoration(
                                                  hintText:
                                                  'City or airport code',
                                                  border: InputBorder.none,
                                                  isDense: true,
                                                  contentPadding:
                                                  EdgeInsets.zero,
                                                ),
                                                onChanged: _filterDeparture,
                                                onTap: () {
                                                  _computeDropdownPositions();
                                                  setState(() {
                                                    _activeDropdown = 'from';
                                                    _filteredDeparture =
                                                        viewmodel
                                                            .dataDepartureAirports
                                                            ?.data
                                                            .airports ??
                                                            [];
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),

                                        SizedBox(
                                            height: MyConstants.sh * .015),

                                        Divider(
                                          color: Colors.grey.shade300,
                                          thickness: 2,
                                        ),

                                        SizedBox(
                                            height: MyConstants.sh * .015),

                                        // ── TO field ─────────────────────
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'To',
                                              style: TextStyle(
                                                color:
                                                const Color(0xff9A9A9A),
                                                fontSize:
                                                MyConstants.sw * .031,
                                              ),
                                            ),
                                            SizedBox(
                                                height:
                                                MyConstants.sh * .004),
                                            KeyedSubtree(
                                              key: _toFieldKey,
                                              child: TextField(
                                                controller: _toController,
                                                focusNode: _toFocus,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize:
                                                  MyConstants.sw * .042,
                                                ),
                                                decoration:
                                                const InputDecoration(
                                                  hintText:
                                                  'City or airport code',
                                                  border: InputBorder.none,
                                                  isDense: true,
                                                  contentPadding:
                                                  EdgeInsets.zero,
                                                ),
                                                onChanged: _filterArrival,
                                                onTap: () {
                                                  _computeDropdownPositions();
                                                  setState(() {
                                                    _activeDropdown = 'to';
                                                    _filteredArrival =
                                                        viewmodel
                                                            .dataArrivalAirports
                                                            ?.data
                                                            .airports ??
                                                            [];
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    /// SWAP BUTTON
                                    Positioned(
                                      right: 0,
                                      top: MyConstants.sh * .055,
                                      child: GestureDetector(
                                        onTap: _swapFromTo,
                                        child: Container(
                                          height: MyConstants.sw * .105,
                                          width: MyConstants.sw * .105,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(
                                                MyConstants.sw * .04),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(.05),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.swap_vert,
                                            size: MyConstants.sw * .06,
                                            color: const Color(0xff7A7A7A),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: MyConstants.sh * .025),

                                Divider(
                                  color: Colors.grey.shade300,
                                  thickness: 2,
                                ),

                                SizedBox(height: MyConstants.sh * .02),

                                // ── DATE + PASSENGERS ────────────────────
                                Row(
                                  children: [
                                    // Date picker
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: _pickDate,
                                        behavior: HitTestBehavior.opaque,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Departure',
                                              style: TextStyle(
                                                color:
                                                const Color(0xff9A9A9A),
                                                fontSize:
                                                MyConstants.sw * .031,
                                              ),
                                            ),
                                            SizedBox(
                                                height:
                                                MyConstants.sh * .005),
                                            Row(
                                              children: [
                                                Text(
                                                  searchFlightRequest
                                                      .date.isEmpty
                                                      ? 'Select date'
                                                      : _formatDisplayDate(
                                                      searchFlightRequest
                                                          .date),
                                                  style: TextStyle(
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    fontSize:
                                                    MyConstants.sw * .038,
                                                    color: searchFlightRequest
                                                        .date.isEmpty
                                                        ? Colors.grey
                                                        : Colors.black,
                                                  ),
                                                ),
                                                SizedBox(
                                                    width:
                                                    MyConstants.sw * .015),
                                                Icon(
                                                  Icons
                                                      .calendar_today_outlined,
                                                  size: MyConstants.sw * .04,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Passenger picker
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: _pickPassengers,
                                        behavior: HitTestBehavior.opaque,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Passengers',
                                              style: TextStyle(
                                                color:
                                                const Color(0xff9A9A9A),
                                                fontSize:
                                                MyConstants.sw * .031,
                                              ),
                                            ),
                                            SizedBox(
                                                height:
                                                MyConstants.sh * .005),
                                            Row(
                                              children: [
                                                Text(
                                                  searchFlightRequest
                                                      .passengers ==
                                                      0
                                                      ? 'Select'
                                                      : '${searchFlightRequest.passengers} '
                                                      '${searchFlightRequest.passengers == 1 ? 'person' : 'people'}',
                                                  style: TextStyle(
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    fontSize:
                                                    MyConstants.sw * .038,
                                                    color: searchFlightRequest
                                                        .passengers ==
                                                        0
                                                        ? Colors.grey
                                                        : Colors.black,
                                                  ),
                                                ),
                                                SizedBox(
                                                    width:
                                                    MyConstants.sw * .01),
                                                Icon(
                                                  Icons
                                                      .keyboard_arrow_down_rounded,
                                                  size: MyConstants.sw * .055,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: MyConstants.sh * .025),

                                // ── SEARCH BUTTON ─────────────────────────
                                CommonBlackButton(
                                  text: 'Search flights',
                                  onTap: () {
                                    if (kDebugMode) {
                                      print(searchFlightRequest
                                          .toJson()
                                          .toString());
                                    }
                                    viewmodel.fetchSearchFlight(
                                        context, searchFlightRequest);
                                    Navigator.pushNamed(
                                      context,
                                      MyRoutes.searchRoute,
                                      arguments: [searchFlightRequest],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: MyConstants.sh * .028),

                        // ── SAVED TRIPS TITLE ──────────────────────────────
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MyConstants.sw * .055,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Saved trips',
                                style: TextStyle(
                                  fontSize: MyConstants.sw * .052,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'See more',
                                style: TextStyle(
                                  fontSize: MyConstants.sw * .034,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: MyConstants.sh * .02),

                        // ── HORIZONTAL TRIPS LIST ──────────────────────────
                        SizedBox(
                          height: MyConstants.sh * .25,
                          child: ListView.builder(
                            padding: EdgeInsets.only(
                              left: MyConstants.sw * .05,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: fakeFlights.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: MyConstants.sw * .035,
                                ),
                                child: FlightCard(
                                  flight: fakeFlights[index],
                                ),
                              );
                            },
                          ),
                        ),

                        const Spacer(),

                        // ── BOTTOM NAV ─────────────────────────────────────
                        Container(
                          height: MyConstants.sh * .09,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft:
                              Radius.circular(MyConstants.sw * .06),
                              topRight:
                              Radius.circular(MyConstants.sw * .06),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              BottomNavItem(
                                icon: Icons.home_filled,
                                selected: selectedNavIndex == 0,
                                onTap: () =>
                                    setState(() => selectedNavIndex = 0),
                              ),
                              BottomNavItem(
                                icon: Icons.airplanemode_active_rounded,
                                selected: selectedNavIndex == 1,
                                onTap: () =>
                                    setState(() => selectedNavIndex = 1),
                              ),
                              BottomNavItem(
                                icon: Icons.map_outlined,
                                selected: selectedNavIndex == 2,
                                onTap: () =>
                                    setState(() => selectedNavIndex = 2),
                              ),
                              BottomNavItem(
                                icon: Icons.person_outline_rounded,
                                selected: selectedNavIndex == 3,
                                onTap: () =>
                                    setState(() => selectedNavIndex = 3),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── FLOATING DROPDOWN — FROM ──────────────────────────────
                if (_activeDropdown == 'from' &&
                    _filteredDeparture.isNotEmpty &&
                    _dropdownWidth > 0)
                  Positioned(
                    top: _fromDropdownTop,
                    left: _dropdownLeft,
                    width: _dropdownWidth,
                    child: Material(
                      color: Colors.transparent,
                      child: _AirportDropdown(
                        airports: _filteredDeparture,
                        onSelect: _selectDeparture,
                      ),
                    ),
                  ),

                // ── FLOATING DROPDOWN — TO ────────────────────────────────
                if (_activeDropdown == 'to' &&
                    _filteredArrival.isNotEmpty &&
                    _dropdownWidth > 0)
                  Positioned(
                    top: _toDropdownTop,
                    left: _dropdownLeft,
                    width: _dropdownWidth,
                    child: Material(
                      color: Colors.transparent,
                      child: _AirportDropdown(
                        airports: _filteredArrival,
                        onSelect: _selectArrival,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  void _filterDeparture(String query) {
    final all = flightViewmodel.dataDepartureAirports?.data.airports ?? [];
    setState(() {
      _filteredDeparture = query.isEmpty
          ? all
          : all
          .where((a) =>
      a.city.toLowerCase().contains(query.toLowerCase()) ||
          a.airportCode.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _filterArrival(String query) {
    final all = flightViewmodel.dataArrivalAirports?.data.airports ?? [];
    setState(() {
      _filteredArrival = query.isEmpty
          ? all
          : all
          .where((a) =>
      a.city.toLowerCase().contains(query.toLowerCase()) ||
          a.airportCode.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _selectDeparture(Airport airport) {
    setState(() {
      _fromController.text = '${airport.city} (${airport.airportCode})';
      searchFlightRequest.from = airport.airportCode;
      _activeDropdown = null;
    });
    _fromFocus.unfocus();
    _saveFrom(airport); // ← persist
  }

  void _selectArrival(Airport airport) {
    setState(() {
      _toController.text = '${airport.city} (${airport.airportCode})';
      searchFlightRequest.to = airport.airportCode;
      _activeDropdown = null;
    });
    _toFocus.unfocus();
    _saveTo(airport); // ← persist
  }

  void _swapFromTo() {
    setState(() {
      final tempText = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = tempText;

      final tempCode = searchFlightRequest.from;
      searchFlightRequest.from = searchFlightRequest.to;
      searchFlightRequest.to = tempCode;
    });

    // Persist swapped values
    final prefs = MySharedPreferences();
    prefs.saveString(_PrefKeys.fromCode, searchFlightRequest.from ?? '');
    prefs.saveString(_PrefKeys.fromLabel, _fromController.text);
    prefs.saveString(_PrefKeys.toCode, searchFlightRequest.to ?? '');
    prefs.saveString(_PrefKeys.toLabel, _toController.text);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blueAccent.shade400,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formatted =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        searchFlightRequest.date = formatted;
      });
      _saveDate(formatted); // ← persist
    }
  }

  Future<void> _pickPassengers() async {
    int tempCount = searchFlightRequest.passengers == 0
        ? 1
        : searchFlightRequest.passengers;

    await showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MyConstants.sw * .06),
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MyConstants.sw * .07,
                vertical: MyConstants.sh * .03,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Number of Passengers',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: MyConstants.sw * .048,
                    ),
                  ),
                  SizedBox(height: MyConstants.sh * .03),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _PassengerButton(
                        icon: Icons.remove,
                        onTap: () {
                          if (tempCount > 1) setModal(() => tempCount--);
                        },
                      ),
                      SizedBox(width: MyConstants.sw * .08),
                      Text(
                        '$tempCount',
                        style: TextStyle(
                          fontSize: MyConstants.sw * .065,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: MyConstants.sw * .08),
                      _PassengerButton(
                        icon: Icons.add,
                        onTap: () {
                          if (tempCount < 9) setModal(() => tempCount++);
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: MyConstants.sh * .035),
                  CommonBlackButton(
                    text: 'Confirm',
                    onTap: () {
                      setState(() {
                        searchFlightRequest.passengers = tempCount;
                      });
                      _savePassengers(tempCount); // ← persist
                      Navigator.pop(ctx);
                    },
                  ),
                  SizedBox(height: MyConstants.sh * .01),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _dismissDropdown() {
    if (_activeDropdown != null) {
      setState(() => _activeDropdown = null);
    }
    _fromFocus.unfocus();
    _toFocus.unfocus();
  }

  String _formatDisplayDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
    } catch (_) {
      return iso;
    }
  }
}

// ─── Private Widgets ──────────────────────────────────────────────────────────

class _AirportDropdown extends StatelessWidget {
  final List<Airport> airports;
  final ValueChanged<Airport> onSelect;

  const _AirportDropdown({
    required this.airports,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final itemHeight = MyConstants.sh * .065;
    const maxVisible = 5;
    final height = itemHeight *
        (airports.length < maxVisible ? airports.length : maxVisible);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(MyConstants.sw * .03),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MyConstants.sw * .03),
        child: ListView.separated(
          padding: EdgeInsets.zero,
          physics: const ClampingScrollPhysics(),
          itemCount: airports.length,
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Colors.grey.shade200),
          itemBuilder: (context, index) {
            final airport = airports[index];
            return InkWell(
              onTap: () => onSelect(airport),
              child: Container(
                height: itemHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: MyConstants.sw * .04,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.flight_takeoff_rounded,
                      size: MyConstants.sw * .045,
                      color: Colors.blueAccent.shade400,
                    ),
                    SizedBox(width: MyConstants.sw * .03),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            airport.city,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: MyConstants.sw * .037,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            airport.airportCode,
                            style: TextStyle(
                              fontSize: MyConstants.sw * .028,
                              color: const Color(0xff9A9A9A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PassengerButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _PassengerButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MyConstants.sw * .12,
        height: MyConstants.sw * .12,
        decoration: BoxDecoration(
          color: Colors.blueAccent.shade400,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: MyConstants.sw * .055),
      ),
    );
  }
}