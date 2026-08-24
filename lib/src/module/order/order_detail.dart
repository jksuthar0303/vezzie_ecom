// ignore_for_file: deprecated_member_use

import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'package:vezzie_ecom/src/Resource/components/round_button.dart';
import 'package:vezzie_ecom/src/Resource/components/real_order_tracking_map_widget.dart';
import 'package:vezzie_ecom/src/module/home/models/my_order_model.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import 'dart:ui';

// ignore: must_be_immutable
class OrderDetail extends StatefulWidget {
  OrderDetail({super.key, required this.order});
  Order order;
  @override
  State<OrderDetail> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<OrderDetail> {
  String formatDateTime(String originalDateTimeStr) {
    DateTime dateTime = DateTime.parse(originalDateTimeStr);

    String formattedDateTime =
        "${dateTime.year}-${_twoDigits(dateTime.month)}-${_twoDigits(dateTime.day)} ${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}:${_twoDigits(dateTime.second)}";

    return formattedDateTime;
  }

  String _twoDigits(int n) {
    if (n >= 10) {
      return "$n";
    } else {
      return "0$n";
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    log("this is log ${widget.order.status}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithSearch(
        title: "Order Detail",
        showBackButton: true,
        height: 60,
        topPadding: 5,
      ),
      body: ListView(
        children: [
          RealOrderTrackingMapWidget(
            deliveryLat: widget.order.address.lat,
            deliveryLng: widget.order.address.lng,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                (widget.order.status.toLowerCase().contains("created"))
                    ? Text(
                        (widget.order.status.toLowerCase().contains("created"))
                            ? "Expected Delivery Time"
                            : "",
                        style: const TextStyle(fontSize: 18),
                      )
                    : SizedBox(),
                Text(
                  widget.order.status.toLowerCase().contains("created")
                      ? "Arriving in Few Minutes"
                      : widget.order.status.toLowerCase().contains("paid")
                          ? "Order Completed"
                          : "Your order has been Cancelled",
                  style: const TextStyle(
                    color: AppColors.pink,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            thickness: 1,
            color: Colors.grey.withOpacity(.5),
          ),
          Padding(
              padding: const EdgeInsets.all(11.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Order Detail",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 23,
                      ),
                    ),
                  ),
                  _detailWidget(
                      title: "Name", titleValue: widget.order.address.name),
                  _detailWidget(
                      title: "Order Number",
                      titleValue: widget.order.invoiceNumber),
                  _detailWidget(
                      title: "Order Date",
                      titleValue: formatDateTime(widget.order.createdAt)),
                  _detailWidget(
                      title: "Order Amount",
                      titleValue: "₹ ${widget.order.total}"),
                  _detailWidget(
                      title: "Payment Mode",
                      titleValue: widget.order.paymentMode),
                  Align(
                    heightFactor: 2,
                    alignment: Alignment.center,
                    child: RoundButton(
                      title: "Download Invoice",
                      onPress: () {
                        openPdfInExternalViewer(
                            "https://vezzie.in/invoice/${widget.order.id}/download");
                      },
                      radius: 10,
                      transparentButton: true,
                    ),
                  )
                ],
              )),
          Divider(
            thickness: 1,
            color: Colors.grey.withOpacity(.5),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Text(
              "(Items ${widget.order.products.length})",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            //color: AppColors.buttonColor.withOpacity(.1),
            //    height: MediaQuery.of(context).size.height * 68,
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.order.products.length,
                itemBuilder: (context, index) {
                  return orderCard(index: index);
                }),
          ),
        ],
      ),
    );
  }

  void openPdfInExternalViewer(String pdfUrl) async {
    // Attempt to launch the PDF URL in a browser or default app.
    if (await canLaunch(pdfUrl)) {
      await launch(pdfUrl);
    } else {
      // If the direct URL scheme doesn't work, try a generic PDF viewer URL scheme.
      final genericPdfViewerUrl = 'pdfviewer:$pdfUrl';
      if (await canLaunch(genericPdfViewerUrl)) {
        await launch(genericPdfViewerUrl);
      } else {
        // If neither works, handle the error.
        throw 'Could not launch $pdfUrl';
      }
    }
  }

  Widget orderCard({required int index}) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      width: double.infinity,
      //  height: MediaQuery.of(context).size.height * .14,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withOpacity(.5))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: CachedNetworkImage(
                imageUrl: widget.order.products[index].product.images.first,
                width: 40,
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order.products[index].product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Text(
                    "₹ ${widget.order.products[index].product.price}",
                    style: const TextStyle(
                        color: AppColors.blackColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(
                    "Qty: ${widget.order.products[index].qty}",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailWidget({required String title, required titleValue}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: AppColors.dividerColour),
              ),
              Text(
                titleValue,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Divider(
          thickness: 1,
          color: Colors.grey.withOpacity(.5),
        ),
      ],
    );
  }
}

class OrderTrackingMapWidget extends StatelessWidget {
  const OrderTrackingMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 280,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.green.shade50,
                        Colors.grey.shade100,
                        Colors.green.shade100.withOpacity(.55),
                      ],
                    ),
                  ),
                  child: const _MapBackdrop(),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.92),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    "Map View",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    final pickupX = w * 0.18;
                    final pickupY = h * 0.72;
                    final deliveryX = w * 0.82;
                    final deliveryY = h * 0.28;
                    final riderX = w * 0.52;
                    final riderY = h * 0.50;

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _MapRoutePainter(
                              pickupX: pickupX,
                              pickupY: pickupY,
                              deliveryX: deliveryX,
                              deliveryY: deliveryY,
                            ),
                          ),
                        ),
                        Positioned(
                          left: pickupX - 18,
                          top: pickupY - 34,
                          child: _MapMarker(
                            label: "Pickup",
                            icon: Icons.store,
                            color: Colors.green,
                          ),
                        ),
                        Positioned(
                          left: deliveryX - 18,
                          top: deliveryY - 34,
                          child: _MapMarker(
                            label: "Delivery",
                            icon: Icons.location_on,
                            color: AppColors.pink,
                          ),
                        ),
                        Positioned(
                          left: riderX - 16,
                          top: riderY - 16,
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.16),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.delivery_dining,
                              color: AppColors.buttonColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapBackdrop extends StatelessWidget {
  const _MapBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _MapMarker extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _MapMarker({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.28),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.9),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(.85)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final minorRoadPaint = Paint()
      ..color = Colors.white.withOpacity(.6)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(.04)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(size.width * .08, size.height * .22),
        Offset(size.width * .92, size.height * .22), roadPaint);
    canvas.drawLine(Offset(size.width * .08, size.height * .52),
        Offset(size.width * .92, size.height * .52), roadPaint);
    canvas.drawLine(Offset(size.width * .18, size.height * .08),
        Offset(size.width * .18, size.height * .92), roadPaint);
    canvas.drawLine(Offset(size.width * .56, size.height * .08),
        Offset(size.width * .56, size.height * .92), roadPaint);

    canvas.drawLine(Offset(size.width * .28, size.height * .12),
        Offset(size.width * .72, size.height * .84), minorRoadPaint);
    canvas.drawLine(Offset(size.width * .10, size.height * .76),
        Offset(size.width * .86, size.height * .36), minorRoadPaint);

    canvas.drawLine(Offset(size.width * .08, size.height * .22),
        Offset(size.width * .92, size.height * .22), shadowPaint);
    canvas.drawLine(Offset(size.width * .08, size.height * .52),
        Offset(size.width * .92, size.height * .52), shadowPaint);
    canvas.drawLine(Offset(size.width * .18, size.height * .08),
        Offset(size.width * .18, size.height * .92), shadowPaint);
    canvas.drawLine(Offset(size.width * .56, size.height * .08),
        Offset(size.width * .56, size.height * .92), shadowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapRoutePainter extends CustomPainter {
  final double pickupX;
  final double pickupY;
  final double deliveryX;
  final double deliveryY;

  _MapRoutePainter({
    required this.pickupX,
    required this.pickupY,
    required this.deliveryX,
    required this.deliveryY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Street paths paint
    final streetPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    // Draw generic background street grid
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), streetPaint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), streetPaint);
    canvas.drawLine(Offset(size.width * 0.6, 0), Offset(size.width * 0.6, size.height), streetPaint);
    canvas.drawLine(Offset(0, size.height * 0.25), Offset(size.width, size.height * 0.25), streetPaint);

    // Polyline Route Path (Pickup -> Delivery)
    final routePaint = Paint()
      ..color = AppColors.buttonColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Path details: Starts at pickup, goes straight, goes up, goes to delivery
    final path = Path()
      ..moveTo(pickupX, pickupY)
      ..lineTo(size.width * 0.5, pickupY)
      ..lineTo(size.width * 0.5, deliveryY)
      ..lineTo(deliveryX, deliveryY);

    // Draw dashed route line
    final dashPath = _getDashedPath(path, 8.0, 6.0);
    canvas.drawPath(dashPath, routePaint);
  }

  Path _getDashedPath(Path source, double dashWidth, double dashSpace) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashWidth : dashSpace;
        dest.addPath(
          metric.extractPath(distance, math.min(distance + len, metric.length)),
          Offset.zero,
        );
        distance += len;
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
