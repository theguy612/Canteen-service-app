
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'services/service_history_service.dart';
import 'models/service_history_entry.dart';

class ReasonForPauseScreen extends StatefulWidget {
  final DateTime selectedDate;
  final List<String>? pausedMeals;

  const ReasonForPauseScreen({
    super.key,
    required this.selectedDate,
    this.pausedMeals,
  });

  @override
  State<ReasonForPauseScreen> createState() => _ReasonForPauseScreenState();
}

class _ReasonForPauseScreenState extends State<ReasonForPauseScreen> {
  String? _selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();

  final List<String> _reasons = [
    'Out of town',
    'Eating out with friends/family',
    'Feeling unwell',
    'Have other food',
    'Other',
  ];

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  bool get _canConfirm {
    if (_selectedReason == null) return false;
    if (_selectedReason == 'Other' && _otherReasonController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  String _getOrdinalDate(DateTime date) {
    final day = date.day;
    String suffix = 'th';
    
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
        default:
          suffix = 'th';
      }
    }
    
    return '$day$suffix ${DateFormat('MMMM yyyy').format(date)}';
  }

  void _confirmPause() {
    if (!_canConfirm) return;

    final reason = _selectedReason == 'Other'
        ? _otherReasonController.text.trim()
        : _selectedReason!;

    // Log to service history
    final historyService = Provider.of<ServiceHistoryService>(context, listen: false);
    
    if (widget.pausedMeals != null) {
      // Log each paused meal separately
      final entries = widget.pausedMeals!.map((meal) {
        return ServiceHistoryEntry(
          mealType: meal,
          foodNeeded: false,
          reason: reason,
          date: widget.selectedDate,
        );
      }).toList();
      
      historyService.addMultipleEntries(entries);
    } else {
      // Log service pause (all meals)
      final allMeals = ['Breakfast', 'Lunch', 'Dinner'];
      final entries = allMeals.map((meal) {
        return ServiceHistoryEntry(
          mealType: meal,
          foodNeeded: false,
          reason: reason,
          date: widget.selectedDate,
        );
      }).toList();
      
      historyService.addMultipleEntries(entries);
    }

    // Navigate back to dashboard (pop all routes until dashboard)
    Navigator.popUntil(context, (route) => route.isFirst);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.pausedMeals != null
              ? 'Meals paused successfully for ${_getOrdinalDate(widget.selectedDate)}'
              : 'Service paused successfully until ${_getOrdinalDate(widget.selectedDate)}',
          style: GoogleFonts.inter(),
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFromMealUpdate = widget.pausedMeals != null;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reason for Pause',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.black,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: isFromMealUpdate
                              ? "Let us know why you won't be needing "
                              : "Let us know why you won't be needing food on ",
                        ),
                        if (isFromMealUpdate)
                          TextSpan(
                            text: widget.pausedMeals!.join(', '),
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (isFromMealUpdate)
                          TextSpan(
                            text: ' on ',
                          ),
                        TextSpan(
                          text: _getOrdinalDate(widget.selectedDate),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  ..._reasons.map((reason) => Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: _buildReasonOption(reason),
                      )),
                  const SizedBox(height: 24),
                  Text(
                    'Please specify your reason',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _otherReasonController,
                    maxLines: 5,
                    enabled: _selectedReason == 'Other',
                    onChanged: (value) {
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g. Attending a workshop',
                      hintStyle: GoogleFonts.inter(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.blue,
                          width: 2,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[200]!,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canConfirm ? _confirmPause : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  disabledBackgroundColor: Colors.blue.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Confirm Pause',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonOption(String reason) {
    final isSelected = _selectedReason == reason;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedReason = reason;
          if (reason != 'Other') {
            _otherReasonController.clear();
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                reason,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey[400]!,
                  width: 2,
                ),
                color: isSelected ? Colors.blue : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.circle,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
