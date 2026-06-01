import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:udaan_bharo/data_models/search_flight_request.dart';
import '../custom_widgets/common_custom_widgets.dart';
import '../data_models/common_request.dart';
import '../utils/constants.dart';
import '../viewmodels/flight_viewmodel.dart';

class SearchResultPage extends StatefulWidget {
  final List<dynamic> data;
  const SearchResultPage({super.key, required this.data});

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage> {
  late FlightViewmodel flightViewmodel;
  late SearchFlightRequest searchFlightRequest;

  final ScrollController _scrollController = ScrollController();
  bool _isPaginating = false;
  int _currentPage = 1;

  // ── Active filter state ──────────────────────────────────────────────────
  String _selectedSortBy = "";       // price_asc | price_desc | duration_asc | departure_asc
  String _selectedAirline = "";
  String _selectedAircraftType = "";

  // ── Sort label map ───────────────────────────────────────────────────────
  static const Map<String, String> _sortLabels = {
    "price_asc": "Price ↑",
    "price_desc": "Price ↓",
    "duration_asc": "Duration ↑",
    "departure_asc": "Departure ↑",
  };

  @override
  void initState() {
    super.initState();
    flightViewmodel = Provider.of<FlightViewmodel>(context, listen: false);
    searchFlightRequest = widget.data[0];
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {//previously called in didchangedependency
      flightViewmodel.fetchAircrafts(context, CommonRequest(limit: 100, page: 1));
      flightViewmodel.fetchAirlines(context, CommonRequest(limit: 100, page: 1));
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    flightViewmodel.dataSearchFlights = null;
    flightViewmodel.dataAirlines = null;
    flightViewmodel.dataFlightDetails = null;
    flightViewmodel.flights.clear();
    _currentPage = 0;
    _isPaginating = false;
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // flightViewmodel.fetchAircrafts(context, CommonRequest(limit: 100, page: 1));
    // flightViewmodel.fetchAirlines(context, CommonRequest(limit: 100, page: 1));
  }

  // ── Apply a filter and re-fetch from page 1 ──────────────────────────────
  void _applyFilters() {
    setState(() {
      _currentPage = 1;
      searchFlightRequest.page = 1;
      searchFlightRequest.sortBy = _selectedSortBy;
      searchFlightRequest.filters.airline = _selectedAirline;
      searchFlightRequest.filters.aircraftType = _selectedAircraftType;
    });
    flightViewmodel.flights.clear();
    flightViewmodel.fetchSearchFlight(context, searchFlightRequest);
  }

  // ── Build the ordered chip list (active first) ───────────────────────────
  List<_ChipData> _buildChipList() {
    final List<_ChipData> active = [];
    final List<_ChipData> inactive = [];

    // Sort By chips
    for (final entry in _sortLabels.entries) {
      final isActive = _selectedSortBy == entry.key;
      final chip = _ChipData(
        label: entry.value,
        isActive: isActive,
        onTap: () {
          setState(() {
            _selectedSortBy = isActive ? "" : entry.key;
          });
          _applyFilters();
        },
      );
      isActive ? active.add(chip) : inactive.add(chip);
    }

    // Airline chip (only if one is selected)
    if (_selectedAirline.isNotEmpty) {
      active.add(_ChipData(
        label: _selectedAirline,
        isActive: true,
        onTap: () {
          setState(() => _selectedAirline = "");
          _applyFilters();
        },
      ));
    }

    // Aircraft type chip (only if one is selected)
    if (_selectedAircraftType.isNotEmpty) {
      active.add(_ChipData(
        label: _selectedAircraftType,
        isActive: true,
        onTap: () {
          setState(() => _selectedAircraftType = "");
          _applyFilters();
        },
      ));
    }

    return [...active, ...inactive];
  }

  // ── Bottom sheet ─────────────────────────────────────────────────────────
  void _openFilterSheet() {
    // Local copies so we can cancel without affecting state
    String tempSort = _selectedSortBy;
    String tempAirline = _selectedAirline;
    String tempAircraft = _selectedAircraftType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final airlines = flightViewmodel.dataAirlines?.data.airlines ?? [];
            final aircrafts = flightViewmodel.dataAircraftTypes?.data.aircraftTypes ?? [];

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Title row
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MyConstants.sw * .05,
                      vertical: MyConstants.sh * .018,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Sort & Filter",
                          style: TextStyle(
                            fontSize: MyConstants.sw * .048,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSort = "";
                              tempAirline = "";
                              tempAircraft = "";
                            });
                          },
                          child: const Text("Reset all"),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),

                  // Scrollable content
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: MyConstants.sw * .05,
                        vertical: MyConstants.sh * .015,
                      ),
                      children: [
                        // ── Sort By ──────────────────────────────────────
                        _SectionHeader(title: "Sort By"),
                        SizedBox(height: MyConstants.sh * .012),
                        Wrap(
                          spacing: MyConstants.sw * .025,
                          runSpacing: MyConstants.sh * .01,
                          children: _sortLabels.entries.map((e) {
                            final selected = tempSort == e.key;
                            return _SheetChip(
                              label: e.value,
                              selected: selected,
                              onTap: () => setSheetState(
                                    () => tempSort = selected ? "" : e.key,
                              ),
                            );
                          }).toList(),
                        ),

                        SizedBox(height: MyConstants.sh * .025),
                        const Divider(),
                        SizedBox(height: MyConstants.sh * .015),

                        // ── Preferred Airlines ───────────────────────────
                        _SectionHeader(title: "Preferred Airlines"),
                        SizedBox(height: MyConstants.sh * .012),
                        airlines.isEmpty
                            ? const _EmptyChipHint(text: "No airlines available")
                            : Wrap(
                          spacing: MyConstants.sw * .025,
                          runSpacing: MyConstants.sh * .01,
                          children: airlines.map((a) {
                            final selected = tempAirline == a.airline;
                            return _SheetChip(
                              label: a.airline,
                              selected: selected,
                              onTap: () => setSheetState(
                                    () => tempAirline =
                                selected ? "" : a.airline,
                              ),
                            );
                          }).toList(),
                        ),

                        SizedBox(height: MyConstants.sh * .025),
                        const Divider(),
                        SizedBox(height: MyConstants.sh * .015),

                        // ── Aircraft Type ────────────────────────────────
                        _SectionHeader(title: "Aircraft Type"),
                        SizedBox(height: MyConstants.sh * .012),
                        aircrafts.isEmpty
                            ? const _EmptyChipHint(text: "No aircraft types available")
                            : Wrap(
                          spacing: MyConstants.sw * .025,
                          runSpacing: MyConstants.sh * .01,
                          children: aircrafts.map((ac) {
                            final selected = tempAircraft == ac.aircraft;
                            return _SheetChip(
                              label: ac.aircraft,
                              selected: selected,
                              onTap: () => setSheetState(
                                    () => tempAircraft =
                                selected ? "" : ac.aircraft,
                              ),
                            );
                          }).toList(),
                        ),

                        SizedBox(height: MyConstants.sh * .03),
                      ],
                    ),
                  ),

                  // Apply button
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      MyConstants.sw * .05,
                      0,
                      MyConstants.sw * .05,
                      MyConstants.sh * .035,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: MyConstants.sh * .065,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent.shade400,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(MyConstants.sw * .04),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedSortBy = tempSort;
                            _selectedAirline = tempAirline;
                            _selectedAircraftType = tempAircraft;
                          });
                          Navigator.pop(context);
                          _applyFilters();
                        },
                        child: Text(
                          "Apply Filters",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: MyConstants.sw * .042,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlightViewmodel>(
      builder: (context, viewmodel, child) {
        final bool isInitialLoading =
            viewmodel.isLoading && viewmodel.flights.isEmpty;
        final chips = _buildChipList();

        return Scaffold(
          backgroundColor: Colors.grey.shade200,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    SizedBox(height: MyConstants.sh * .015),

                    /// HEADER
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MyConstants.sw * .04,
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: MyConstants.sw * .11,
                            width: MyConstants.sw * .11,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                size: MyConstants.sw * .045,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                "Flight result",
                                style: TextStyle(
                                  fontSize: MyConstants.sw * .052,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: MyConstants.sw * .11,
                            width: MyConstants.sw * .11,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.more_vert,
                              size: MyConstants.sw * .055,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: MyConstants.sh * .025),

                    /// ACTIVE FILTER CHIPS (dynamic, active first)
                    SizedBox(
                      height: MyConstants.sh * .045,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding:
                        EdgeInsets.only(left: MyConstants.sw * .04),
                        itemCount: chips.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(width: MyConstants.sw * .025),
                        itemBuilder: (_, i) {
                          final chip = chips[i];
                          return GestureDetector(
                            onTap: chip.onTap,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: MyConstants.sw * .045,
                              ),
                              decoration: BoxDecoration(
                                color: chip.isActive
                                    ? Colors.blueAccent.shade400
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(
                                  MyConstants.sw * .08,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    chip.label,
                                    style: TextStyle(
                                      color: chip.isActive
                                          ? Colors.white
                                          : Colors.black87,
                                      fontSize: MyConstants.sw * .031,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (chip.isActive) ...[
                                    SizedBox(width: MyConstants.sw * .015),
                                    Icon(
                                      Icons.close,
                                      size: MyConstants.sw * .03,
                                      color: Colors.white,
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: MyConstants.sh * .02),

                    /// LIST / EMPTY STATE
                    Expanded(
                      child: isInitialLoading
                          ? const SizedBox.shrink()
                          : viewmodel.flights.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                        controller: _scrollController,
                        padding: EdgeInsets.only(
                          left: MyConstants.sw * .04,
                          right: MyConstants.sw * .04,
                          bottom: MyConstants.sh * .1,
                        ),
                        itemCount: viewmodel.flights.length +
                            (_isPaginating ? 1 : 0),
                        separatorBuilder: (_, __) =>
                            SizedBox(height: MyConstants.sh * .018),
                        itemBuilder: (context, index) {
                          if (index == viewmodel.flights.length) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: MyConstants.sh * .025,
                              ),
                              child: Center(
                                child: SpinKitThreeBounce(
                                  color: Colors.blueAccent,
                                  size: MyConstants.sw * .08,
                                ),
                              ),
                            );
                          }
                          return FlightCard(
                              flight: viewmodel.flights[index]);
                        },
                      ),
                    ),
                  ],
                ),

                /// FLOATING FILTER BUTTON
                Positioned(
                  right: MyConstants.sw * .05,
                  bottom: MyConstants.sh * .04,
                  child: GestureDetector(
                    onTap: _openFilterSheet,
                    child: Container(
                      height: MyConstants.sw * .16,
                      width: MyConstants.sw * .16,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.shade400,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.tune,
                        color: Colors.white,
                        size: MyConstants.sw * .06,
                      ),
                    ),
                  ),
                ),

                /// INITIAL FULL-SCREEN LOADER
                if (isInitialLoading)
                  Center(
                    child: SpinKitFadingCircle(
                      color: Colors.blueAccent,
                      size: MyConstants.sh * .08,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onScroll() {
    final pagination = flightViewmodel.dataSearchFlights?.data.pagination;
    if (pagination == null) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final threshold = maxScroll * 0.85;

    if (currentScroll >= threshold &&
        pagination.hasNextPage &&
        !_isPaginating &&
        !flightViewmodel.isLoading) {
      _fetchNextPage();
    }
  }

  Future<void> _fetchNextPage() async {
    if (_isPaginating) return;
    setState(() => _isPaginating = true);

    _currentPage++;
    searchFlightRequest.page = _currentPage;

    await flightViewmodel.fetchSearchFlight(context, searchFlightRequest);

    if (mounted) setState(() => _isPaginating = false);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flight_takeoff,
            size: MyConstants.sw * .18,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: MyConstants.sh * .02),
          Text(
            "No flights available",
            style: TextStyle(
              fontSize: MyConstants.sw * .048,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: MyConstants.sh * .008),
          Text(
            "Try adjusting your search or\nchoose a different date.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: MyConstants.sw * .033,
              color: Colors.grey.shade500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small private models & helpers ──────────────────────────────────────────

class _ChipData {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _ChipData(
      {required this.label, required this.isActive, required this.onTap});
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: MyConstants.sw * .04,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }
}

class _SheetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SheetChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: MyConstants.sw * .04,
          vertical: MyConstants.sh * .009,
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.blueAccent.shade400 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(MyConstants.sw * .07),
          border: Border.all(
            color: selected ? Colors.blueAccent.shade400 : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontSize: MyConstants.sw * .033,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _EmptyChipHint extends StatelessWidget {
  final String text;
  const _EmptyChipHint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MyConstants.sh * .008),
      child: Text(
        text,
        style: TextStyle(
          fontSize: MyConstants.sw * .033,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}