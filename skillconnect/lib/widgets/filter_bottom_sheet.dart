import 'package:flutter/material.dart';
import '../utils/constants.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  int _selectedLeftIndex = 1; // Default to Time slots
  
  // State for filters
  String _selectedRating = "4.0+";
  String _selectedScheduleDay = "Today";
  String _selectedTimeSlot = "10:00 AM - 12:00 PM";
  String _selectedPrice = "Low to High";
  bool _offersEnabled = false;

  final List<String> _leftOptions = [
    "Rating",
    "Time slots",
    "Price",
    "Offers"
  ];

  final List<String> _days = ["Today", "Tomorrow", "Day after"];
  final List<String> _timeSlots = [
    "08:00 AM - 10:00 AM",
    "10:00 AM - 12:00 PM",
    "12:00 PM - 02:00 PM",
    "02:00 PM - 04:00 PM",
    "04:00 PM - 06:00 PM",
    "06:00 PM - 08:00 PM"
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Filters",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.black12),
          // Split Pane Layout
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Panel
                Container(
                  width: 130,
                  color: Colors.grey.shade50,
                  child: ListView.builder(
                    itemCount: _leftOptions.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedLeftIndex == index;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedLeftIndex = index;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.transparent,
                            border: Border(
                              left: BorderSide(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                width: 4,
                              ),
                            ),
                          ),
                          child: Text(
                            _leftOptions[index],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.black : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const VerticalDivider(width: 1, color: Colors.black12),
                // Right Panel Content Area
                Expanded(
                  child: Container(
                    color: Colors.white,
                    child: _buildRightPanelContent(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.black12),
          // Footer / Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    // Reset to defaults
                    setState(() {
                      _selectedRating = "";
                      _selectedScheduleDay = "Today";
                      _selectedTimeSlot = "";
                      _selectedPrice = "";
                      _offersEnabled = false;
                    });
                  },
                  child: const Text("Clear All", style: TextStyle(color: Colors.black54, fontSize: 16)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(context, {
                      'rating': _selectedRating,
                      'day': _selectedScheduleDay,
                      'time': _selectedTimeSlot,
                      'price': _selectedPrice,
                      'offers': _offersEnabled,
                    });
                  },
                  child: const Text(
                    "Apply", 
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRightPanelContent() {
    switch (_selectedLeftIndex) {
      case 0:
        return _buildRatingContent();
      case 1:
        return _buildScheduleContent();
      case 2:
        return _buildPriceContent();
      case 3:
        return _buildOffersContent();
      default:
        return const SizedBox();
    }
  }

  Widget _buildRatingContent() {
    final ratings = ["Any", "3.5+", "4.0+", "4.5+"];
    return ListView.builder(
      itemCount: ratings.length,
      itemBuilder: (context, index) {
        final rating = ratings[index];
        return RadioListTile<String>(
          title: Text(rating),
          activeColor: AppColors.primary,
          value: rating,
          groupValue: _selectedRating,
          onChanged: (value) {
            setState(() {
              _selectedRating = value!;
            });
          },
        );
      },
    );
  }

  Widget _buildScheduleContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Horizontal Tabs for Days
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: _days.map((day) {
              final isSelected = _selectedScheduleDay == day;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(day),
                  selected: isSelected,
                  selectedColor: AppColors.primaryLight.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.primary : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedScheduleDay = day;
                      });
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Select Time Slot",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(height: 8),
        // Scrollable Time Slots List
        Expanded(
          child: ListView.builder(
            itemCount: _timeSlots.length,
            itemBuilder: (context, index) {
              final slot = _timeSlots[index];
              return RadioListTile<String>(
                title: Text(slot, style: const TextStyle(fontSize: 14)),
                activeColor: AppColors.primary,
                value: slot,
                groupValue: _selectedTimeSlot,
                onChanged: (value) {
                  setState(() {
                    _selectedTimeSlot = value!;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPriceContent() {
    final prices = ["Low to High", "High to Low", "Below ₹500", "₹500 - ₹1000", "Above ₹1000"];
    return ListView.builder(
      itemCount: prices.length,
      itemBuilder: (context, index) {
        final price = prices[index];
        return RadioListTile<String>(
          title: Text(price),
          activeColor: AppColors.primary,
          value: price,
          groupValue: _selectedPrice,
          onChanged: (value) {
            setState(() {
              _selectedPrice = value!;
            });
          },
        );
      },
    );
  }

  Widget _buildOffersContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primary,
            title: const Text("Show only discounted workers"),
            value: _offersEnabled,
            onChanged: (val) {
              setState(() {
                _offersEnabled = val ?? false;
              });
            },
          ),
        ],
      ),
    );
  }
}
