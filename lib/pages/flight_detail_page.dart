import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:udaan_bharo/data_models/flight_detail_request.dart';
import 'package:udaan_bharo/data_models/flight_detail_response.dart';
import '../custom_widgets/common_custom_widgets.dart';
import '../utils/constants.dart';
import '../viewmodels/flight_viewmodel.dart';

class FlightDetailPage extends StatefulWidget {
  final List<dynamic> data;

  const FlightDetailPage({
    super.key,
    required this.data,
  });

  @override
  State<FlightDetailPage> createState() => _FlightDetailPageState();
}

class _FlightDetailPageState extends State<FlightDetailPage> {
  late FlightViewmodel flightViewmodel;
  late int id;

  @override
  void initState() {
    super.initState();
    flightViewmodel = Provider.of<FlightViewmodel>(context, listen: false);
    id = widget.data[0];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    flightViewmodel.fetchFlightDetail(context, FlightDetailRequest(id: id));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    flightViewmodel.dataFlightDetails=null;
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<FlightViewmodel>(
      builder: (BuildContext context, FlightViewmodel viewmodel, Widget? child) {
        final bool isLoading = viewmodel.dataFlightDetails == null;
        final FlightDetailData? detailData = viewmodel.dataFlightDetails?.data;

        return Scaffold(
          backgroundColor: Colors.grey.shade200,
          body: SafeArea(
            child: Column(
              children: [
                SizedBox(height: MyConstants.sh * .015),

                /// HEADER
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MyConstants.sw * .04,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: MyConstants.sw * .11,
                          width: MyConstants.sw * .11,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            size: MyConstants.sw * .045,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            "Your flight details",
                            style: TextStyle(
                              fontSize: MyConstants.sw * .052,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: MyConstants.sw * .11),
                    ],
                  ),
                ),

                SizedBox(height: MyConstants.sh * .025),

                /// SCROLLABLE CONTENT
                Expanded(
                  child: isLoading
                      ? _ShimmerLoading()
                      : detailData == null
                      ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flight_outlined,
                            size: 56, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'No data present',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                      : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: MyConstants.sw * .04,
                    ),
                    child: Column(
                      children: [
                        /// FLIGHT TICKET CARD
                        _FlightTicketCard(
                            flightDetail: detailData.flightDetails,
                            bookingInfo: detailData.bookingInfo),

                        SizedBox(height: MyConstants.sh * .02),

                        /// BOOKING REFERENCE CARD
                        _BookingInfoCard(
                            bookingInfo: detailData.bookingInfo),

                        SizedBox(height: MyConstants.sh * .02),

                        /// PASSENGERS INFO CARD
                        _PassengersInfoCard(
                            passengers: detailData.passengers),

                        SizedBox(height: MyConstants.sh * .025),
                      ],
                    ),
                  ),
                ),

                /// BOTTOM BUTTON
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MyConstants.sw * .04,
                    vertical: MyConstants.sh * .02,
                  ),
                  child: CommonBlackButton(
                    text: 'Download & Save pass',
                    onTap: (){_saveAndOpenPdf(detailData!);}
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveAndOpenPdf(FlightDetailData detailData) async {
    try {
      final flight = detailData.flightDetails;
      final booking = detailData.bookingInfo;
      final passengers = detailData.passengers;

      // Rasterize barcode SVG to PNG bytes
      Uint8List? barcodeBytes;
      if (booking.barcode.isNotEmpty) {
        barcodeBytes = await _svgToPngBytes(booking.barcode);
      }

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ── HEADER ──────────────────────────────────────────
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.black,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'BOARDING PASS',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${flight.airlineName} · ${flight.flightNumber}',
                        style: pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 24),

                // ── ROUTE ───────────────────────────────────────────
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            flight.departure.airportCode,
                            style: pw.TextStyle(
                              fontSize: 36,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            flight.departure.city,
                            style: const pw.TextStyle(
                              fontSize: 13,
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            flight.departure.time,
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue700,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        children: [
                          pw.Text(
                            '✈',
                            style: const pw.TextStyle(fontSize: 20),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            flight.duration,
                            style: const pw.TextStyle(
                              fontSize: 11,
                              color: PdfColors.grey600,
                            ),
                          ),
                          pw.Text(
                            flight.stops == 0
                                ? 'Nonstop'
                                : '${flight.stops} stop(s)',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey500,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            flight.arrival.airportCode,
                            style: pw.TextStyle(
                              fontSize: 36,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            flight.arrival.city,
                            style: const pw.TextStyle(
                              fontSize: 13,
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            flight.arrival.time,
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 16),

                // ── FLIGHT INFO ROW ──────────────────────────────────
                pw.Container(
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _pdfInfoItem('FLIGHT ID', flight.flightId),
                      _pdfInfoItem('TERMINAL', flight.terminal),
                      _pdfInfoItem('GATE', flight.gate),
                      _pdfInfoItem('CLASS', flight.flightClass),
                      _pdfInfoItem('AIRCRAFT', flight.aircraftType),
                    ],
                  ),
                ),

                pw.SizedBox(height: 16),

                // ── BOOKING INFO ─────────────────────────────────────
                pw.Container(
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _pdfInfoItem('BOOKING REF', booking.bookingReference),
                      _pdfInfoItem('BOOKING DATE', booking.bookingDate),
                      _pdfInfoItem('TOTAL PAX', '${booking.totalPassengers}'),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),

                // ── PASSENGERS ───────────────────────────────────────
                pw.Text(
                  'PASSENGERS',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 1,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 10),
                ...passengers.map(
                      (p) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'PASSENGER ${p.passengerNumber}',
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey600,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              '${p.title} ${p.name}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(
                              'SEAT',
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey600,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              p.seat,
                              style: pw.TextStyle(
                                fontSize: 22,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(height: 16),

                // ── BARCODE ──────────────────────────────────────────
                if (barcodeBytes != null) ...[
                  pw.Divider(color: PdfColors.grey300),
                  pw.SizedBox(height: 10),
                  pw.Center(
                    child: pw.Image(
                      pw.MemoryImage(barcodeBytes),
                      width: 300,
                      height: 75,
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                ],

                pw.Spacer(),

                // ── FOOTER ───────────────────────────────────────────
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Generated by Udaan Bharo · ${booking.bookingReference}',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey500,
                  ),
                ),
              ],
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/boarding_pass_${booking.bookingReference}.pdf',
      );
      await file.writeAsBytes(await pdf.save());
      await OpenFilex.open(file.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Boarding pass saved to ${file.path}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
  Future<Uint8List> _svgToPngBytes(String svgString) async {
    final pictureInfo = await vg.loadPicture(SvgStringLoader(svgString), null);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    final scaleX = 600 / pictureInfo.size.width;
    final scaleY = 150 / pictureInfo.size.height;
    canvas.scale(scaleX, scaleY);

    canvas.drawPicture(pictureInfo.picture);
    pictureInfo.picture.dispose();

    final image = await recorder.endRecording().toImage(600, 150);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }
  pw.Widget _pdfInfoItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label,
            style:
            const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        pw.SizedBox(height: 3),
        pw.Text(value,
            style:
            pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }


}

// ─────────────────────────────────────────────
//  SHIMMER LOADING
// ─────────────────────────────────────────────

class _ShimmerLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: MyConstants.sw * .04),
        child: Column(
          children: [
            // Ticket card shimmer
            Container(
              width: double.infinity,
              height: MyConstants.sh * .35,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(MyConstants.sw * .06),
              ),
            ),
            SizedBox(height: MyConstants.sh * .02),
            // Booking info shimmer
            Container(
              width: double.infinity,
              height: MyConstants.sh * .1,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(MyConstants.sw * .04),
              ),
            ),
            SizedBox(height: MyConstants.sh * .02),
            // Passengers card shimmer
            Container(
              width: double.infinity,
              height: MyConstants.sh * .22,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(MyConstants.sw * .04),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FLIGHT TICKET CARD
// ─────────────────────────────────────────────

class _FlightTicketCard extends StatelessWidget {
  final FlightDetail flightDetail;
  final FlightBookingInfo bookingInfo;

  const _FlightTicketCard({
    required this.flightDetail,
    required this.bookingInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        /// TOP SECTION
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: MyConstants.sw * .05,
            vertical: MyConstants.sh * .022,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(MyConstants.sw * .06),
              topRight: Radius.circular(MyConstants.sw * .06),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// AIRLINE ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      /// AIRLINE LOGO
                      Container(
                        height: MyConstants.sw * .11,
                        width: MyConstants.sw * .11,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius:
                          BorderRadius.circular(MyConstants.sw * .03),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: flightDetail.airlineLogo.isNotEmpty
                            ? Image.network(
                          flightDetail.airlineLogo,
                          fit: BoxFit.fitWidth,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              flightDetail.airlineName.isNotEmpty
                                  ? flightDetail.airlineName
                                  .substring(0, 1)
                                  : 'A',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w900,
                                fontSize: MyConstants.sw * .042,
                              ),
                            ),
                          ),
                        )
                            : Center(
                          child: Text(
                            flightDetail.airlineName.isNotEmpty
                                ? flightDetail.airlineName.substring(0, 1)
                                : 'A',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w900,
                              fontSize: MyConstants.sw * .042,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: MyConstants.sw * .03),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${flightDetail.airlineName} Airline',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: MyConstants.sw * .038,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            flightDetail.flightNumber,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: MyConstants.sw * .026,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  /// FLIGHT ID
                  Text(
                    flightDetail.flightId,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: MyConstants.sw * .028,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              SizedBox(height: MyConstants.sh * .025),

              /// FLIGHT ROUTE ROW
              Row(
                children: [
                  /// FROM
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          flightDetail.departure.time,
                          style: TextStyle(
                            color: Colors.blueAccent.shade400,
                            fontSize: MyConstants.sw * .030,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: MyConstants.sh * .004),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: flightDetail.departure.airportCode,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: MyConstants.sw * .058,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              WidgetSpan(
                                child: SizedBox(width: MyConstants.sw * .008),
                              ),
                              TextSpan(
                                text: '(${flightDetail.departure.city})',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: MyConstants.sw * .022,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// CENTER - DURATION + STOPS
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flight,
                        color: Colors.blueAccent.shade400,
                        size: MyConstants.sw * .045,
                      ),
                      SizedBox(height: MyConstants.sh * .003),
                      Text(
                        flightDetail.duration,
                        style: TextStyle(
                          fontSize: MyConstants.sw * .022,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        flightDetail.stops == 0
                            ? 'Nonstop'
                            : '${flightDetail.stops} stop(s)',
                        style: TextStyle(
                          fontSize: MyConstants.sw * .019,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  /// TO
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          flightDetail.arrival.time,
                          style: TextStyle(
                            color: Colors.blueAccent.shade400,
                            fontSize: MyConstants.sw * .030,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: MyConstants.sh * .004),
                        RichText(
                          textAlign: TextAlign.end,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '(${flightDetail.arrival.city})',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: MyConstants.sw * .022,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              WidgetSpan(
                                child: SizedBox(width: MyConstants.sw * .008),
                              ),
                              TextSpan(
                                text: flightDetail.arrival.airportCode,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: MyConstants.sw * .058,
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

              SizedBox(height: MyConstants.sh * .025),

              Divider(color: Colors.grey.shade200, thickness: 1.5),

              SizedBox(height: MyConstants.sh * .018),

              /// TERMINAL / GATE / CLASS / AIRCRAFT ROW
              Row(
                children: [
                  _FlightInfoItem(
                      label: 'TERMINAL', value: flightDetail.terminal),
                  _VerticalDivider(),
                  _FlightInfoItem(label: 'GATE', value: flightDetail.gate),
                  _VerticalDivider(),
                  _FlightInfoItem(
                      label: 'CLASS', value: flightDetail.flightClass),
                  _VerticalDivider(),
                  _FlightInfoItem(
                      label: 'AIRCRAFT', value: flightDetail.aircraftType),
                ],
              ),
            ],
          ),
        ),

        /// DASHED DIVIDER WITH CUTOUTS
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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                ),
              ),
            ),
            Positioned(
              right: -(MyConstants.sw * .03),
              top: -(MyConstants.sw * .03),
              child: Container(
                width: MyConstants.sw * .06,
                height: MyConstants.sw * .06,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                ),
              ),
            ),
            Positioned.fill(
              child: Row(
                children: List.generate(
                  30,
                      (index) => Expanded(
                    child: Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: MyConstants.sw * .001),
                      height: 1,
                      color: index.isEven
                          ? Colors.grey.shade300
                          : Colors.transparent,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        /// BOTTOM SECTION - BARCODE
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: MyConstants.sw * .05,
            vertical: MyConstants.sh * .025,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(MyConstants.sw * .06),
              bottomRight: Radius.circular(MyConstants.sw * .06),
            ),
          ),
          child: _BarcodeWidget(barcode: bookingInfo.barcode),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  BOOKING INFO CARD  (new — booking reference, date, pax count)
// ─────────────────────────────────────────────

class _BookingInfoCard extends StatelessWidget {
  final FlightBookingInfo bookingInfo;

  const _BookingInfoCard({required this.bookingInfo});

  @override
  Widget build(BuildContext context) {
    return CommonRoundedCard(
      color: Colors.white,
      paddingGap: MyConstants.sw * .05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Info',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: MyConstants.sw * .045,
              color: Colors.black,
            ),
          ),
          SizedBox(height: MyConstants.sh * .016),
          Row(
            children: [
              _BookingInfoItem(
                icon: Icons.confirmation_number_outlined,
                label: 'Reference',
                value: bookingInfo.bookingReference,
              ),
              SizedBox(width: MyConstants.sw * .04),
              _BookingInfoItem(
                icon: Icons.calendar_today_outlined,
                label: 'Booking Date',
                value: bookingInfo.bookingDate,
              ),
              SizedBox(width: MyConstants.sw * .04),
              _BookingInfoItem(
                icon: Icons.people_outline,
                label: 'Passengers',
                value: '${bookingInfo.totalPassengers}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingInfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _BookingInfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: MyConstants.sw * .032, color: Colors.grey),
              SizedBox(width: MyConstants.sw * .01),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: MyConstants.sw * .024,
                ),
              ),
            ],
          ),
          SizedBox(height: MyConstants.sh * .005),
          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontSize: MyConstants.sw * .032,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED INFO ITEM / DIVIDER
// ─────────────────────────────────────────────

class _FlightInfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _FlightInfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: MyConstants.sw * .020,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: MyConstants.sh * .005),
          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontSize: MyConstants.sw * .032,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MyConstants.sh * .045,
      width: 1.5,
      color: Colors.grey.shade200,
      margin: EdgeInsets.symmetric(horizontal: MyConstants.sw * .02),
    );
  }
}

// ─────────────────────────────────────────────
//  BARCODE WIDGET  (unchanged visual pattern)
// ─────────────────────────────────────────────

class _BarcodeWidget extends StatelessWidget {
  final String barcode;

  const _BarcodeWidget({required this.barcode});

  @override
  Widget build(BuildContext context) {
    if (barcode.isEmpty) {
      return SizedBox(
        height: MyConstants.sh * .075,
        child: Center(
          child: Text(
            'No barcode available',
            style: TextStyle(
              color: Colors.grey,
              fontSize: MyConstants.sw * .03,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: MyConstants.sh * .075,
      width: double.infinity,
      child: SvgPicture.string(
        barcode,
        fit: BoxFit.contain,
      ),
    );
  }
}
// ─────────────────────────────────────────────
//  PASSENGERS INFO CARD  (real data from API)
// ─────────────────────────────────────────────

class _PassengersInfoCard extends StatelessWidget {
  final List<FlightPassenger> passengers;

  const _PassengersInfoCard({required this.passengers});

  @override
  Widget build(BuildContext context) {
    if (passengers.isEmpty) {
      return CommonRoundedCard(
        color: Colors.white,
        paddingGap: MyConstants.sw * .05,
        child: Text(
          'No passenger info available.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: MyConstants.sw * .035,
          ),
        ),
      );
    }

    return CommonRoundedCard(
      color: Colors.white,
      paddingGap: MyConstants.sw * .05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Passengers Info',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: MyConstants.sw * .045,
              color: Colors.black,
            ),
          ),
          SizedBox(height: MyConstants.sh * .018),
          ...passengers.asMap().entries.map((entry) {
            final int idx = entry.key;
            final FlightPassenger p = entry.value;
            final List<Color> avatarColors = [
              Colors.orange.shade100,
              Colors.blue.shade100,
              Colors.purple.shade100,
              Colors.teal.shade100,
            ];
            final Color avatarColor =
            avatarColors[idx % avatarColors.length];

            return Column(
              children: [
                if (idx != 0) ...[
                  SizedBox(height: MyConstants.sh * .005),
                  Divider(color: Colors.grey.shade100, thickness: 1),
                  SizedBox(height: MyConstants.sh * .005),
                ],
                _PassengerRow(
                  avatarColor: avatarColor,
                  label: 'PASSENGER ${p.passengerNumber}',
                  name: '${p.title} ${p.name}',
                  seat: p.seat,
                  profilePicture: p.profilePicture,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _PassengerRow extends StatelessWidget {
  final Color avatarColor;
  final String label;
  final String name;
  final String seat;
  final String profilePicture;

  const _PassengerRow({
    super.key,
    required this.avatarColor,
    required this.label,
    required this.name,
    required this.seat,
    this.profilePicture = '',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: MyConstants.sh * .008),
      child: Row(
        children: [
          /// AVATAR
          Container(
            height: MyConstants.sw * .12,
            width: MyConstants.sw * .12,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: profilePicture.isNotEmpty
                ? Image.network(
              profilePicture,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.person,
                size: MyConstants.sw * .06,
                color: Colors.white,
              ),
            )
                : Icon(
              Icons.person,
              size: MyConstants.sw * .06,
              color: Colors.white,
            ),
          ),

          SizedBox(width: MyConstants.sw * .035),

          /// NAME + LABEL
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: MyConstants.sw * .024,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(height: MyConstants.sh * .004),
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: MyConstants.sw * .036,
                  ),
                ),
              ],
            ),
          ),

          /// SEAT
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'SEAT',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: MyConstants.sw * .024,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: MyConstants.sh * .004),
              Text(
                seat,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                  fontSize: MyConstants.sw * .038,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}