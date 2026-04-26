import 'package:flutter/material.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';

class LocationPickerField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;
  final Function(double lat, double lng)? onLocationFetched;
  final String? Function(String?)? validator;
  final int maxLines;

  const LocationPickerField({
    super.key,
    required this.controller,
    required this.labelText,
    this.prefixIcon = Icons.location_on_outlined,
    this.onLocationFetched,
    this.validator,
    this.maxLines = 1,
  });

  @override
  State<LocationPickerField> createState() => _LocationPickerFieldState();
}

class _LocationPickerFieldState extends State<LocationPickerField> {
  bool _isLoading = false;

  Future<void> _fetchLocation() async {
    setState(() => _isLoading = true);
    try {
      final result = await LocationService.getCurrentLocation();
      if (result != null) {
        widget.controller.text = result.address;
        widget.onLocationFetched?.call(result.latitude, result.longitude);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location fetched successfully! ✓'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      maxLines: widget.maxLines,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: Icon(widget.prefixIcon),
        alignLabelWithHint: widget.maxLines > 1,
        suffixIcon: _isLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(
                icon: const Icon(Icons.my_location, color: AppColors.primary),
                tooltip: 'Fetch current location',
                onPressed: _fetchLocation,
              ),
      ),
    );
  }
}
