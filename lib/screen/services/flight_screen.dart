import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/services/widget/flight_selection_sheets.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class FlightBookingScreen extends StatefulWidget {
  const FlightBookingScreen({super.key});

  @override
  State<FlightBookingScreen> createState() => _FlightBookingScreenState();
}

class _FlightBookingScreenState extends State<FlightBookingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  CityModel? fromCity;
  CityModel? toCity;
  FlightClassModel? flightClass;
  PassengerModel? passengers;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _showFromCitySelection() async {
    final result = await CitySelection.show(
      context: context,
      title: "Select Departure City",
      selectedCity: fromCity,
    );

    if (result != null) {
      setState(() {
        fromCity = result;
      });
    }
  }

  void _showToCitySelection() async {
    final result = await CitySelection.show(
      context: context,
      title: "Select Destination City",
      selectedCity: toCity,
    );

    if (result != null) {
      setState(() {
        toCity = result;
      });
    }
  }

  void _showFlightClassSelection() async {
    final result = await FlightClassSelection.show(
      context: context,
      selectedClass: flightClass,
    );

    if (result != null) {
      setState(() {
        flightClass = result;
      });
    }
  }

  void _showPassengerSelection() async {
    final result = await PassengerSelection.show(
      context: context,
      selectedPassenger: passengers,
    );

    if (result != null) {
      setState(() {
        passengers = result;
      });
    }
  }

  void _swapCities() {
    setState(() {
      final temp = fromCity;
      fromCity = toCity;
      toCity = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: "Flight"),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.black,
            unselectedLabelColor: black,
            indicatorColor: primaryLight,
            dividerColor: black.withOpacity(.3),
            dividerHeight: 1,
            indicatorPadding: EdgeInsets.symmetric(horizontal: 16),
            labelStyle: GoogleFonts.inter(fontSize: 14.sp),
            tabs: const [Tab(text: "One way"), Tab(text: "Round Trip")],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildForm(), _buildForm()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    void showComingSoonPopup() {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              "Coming Soon",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Text(
              "This feature is not active currently. Please check back soon!",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SelectionButton(
            label: "From",
            selectedValue: fromCity?.name,
            placeholder: "Select departure city",
            onTap: _showFromCitySelection,
          ),

          SizedBox(height: 24),
          InkWell(
            onTap: _swapCities,
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: secondary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.swap_vert, color: Colors.white),
            ),
          ),

          SelectionButton(
            label: "To",
            selectedValue: toCity?.name,
            placeholder: "Select destination city",
            onTap: _showToCitySelection,
          ),

          const SizedBox(height: 24),

          // Date Selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body("Date", fontSize: 14, fontWeight: FontWeight.w500),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black54),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        selectedDate == null
                            ? "Select Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        color:
                            selectedDate != null
                                ? Colors.black87
                                : Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      Icon(
                        Icons.calendar_today,
                        color: Colors.grey.shade600,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: SelectionButton(
                  label: "Class",
                  selectedValue: flightClass?.name,
                  placeholder: "Select Class",
                  onTap: _showFlightClassSelection,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SelectionButton(
                  label: "Passengers",
                  selectedValue: passengers?.description,
                  placeholder: "Passenger",
                  onTap: _showPassengerSelection,
                ),
              ),
            ],
          ),
          const Spacer(),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppButton.primary(
              title: "Continue",
              onTap: () {
                showComingSoonPopup();
              },
            ),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
