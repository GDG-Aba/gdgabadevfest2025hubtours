import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/exam_provider/examdataoptionmodel.dart';

class ExamDataNotifier extends StateNotifier<List<ExamDataOption>> {
  // Hardcoded Exam Data (Simulating API fetch)
  static final List<Map<String, dynamic>> rawExamData = [
    {
      "id": "1",
      "provider": "Databeta",
      "name": "WAEC",
      "price": "3600",
      "status": "On",
      "planId": "1",
      "buydiscount": "0.40",
      "smartdiscount": "0.10",
      "topdiscount": "0.15",
      "apidiscount": "0.30",
      "affidiscount": "0.30",
      "admindiscount": "1000",
      "primediscount": "0.1",
      "created_at": "2024-08-15 11:56:55",
      "updated_at": "2025-06-27 20:41:22",
      "discount": " - 0.10% discount",
    },
    {
      "id": "2",
      "provider": "Databeta",
      "name": "NECO",
      "price": "1250",
      "status": "On",
      "planId": "14",
      "buydiscount": "0.40",
      "smartdiscount": "0.10",
      "topdiscount": "0.15",
      "apidiscount": "0.30",
      "affidiscount": "0.30",
      "admindiscount": "1000",
      "primediscount": "0.1",
      "created_at": "2024-08-15 11:56:55",
      "updated_at": "2025-04-06 14:37:49",
      "discount": " - 0.10% discount",
    },
    {
      "id": "3",
      "provider": "Databeta",
      "name": "NABTEB",
      "price": "1000",
      "status": "On",
      "planId": "15",
      "buydiscount": "0.40",
      "smartdiscount": "0.10",
      "topdiscount": "0.15",
      "apidiscount": "0.30",
      "affidiscount": "0.30",
      "admindiscount": "1000",
      "primediscount": "0.1",
      "created_at": "2024-08-15 11:56:55",
      "updated_at": "2025-04-06 14:37:52",
      "discount": " - 0.10% discount",
    },
    {
      "id": "4",
      "provider": "Databeta",
      "name": "JAMB",
      "price": "1050",
      "status": "On",
      "planId": "90",
      "buydiscount": "0.40",
      "smartdiscount": "0.10",
      "topdiscount": "0.15",
      "apidiscount": "0.30",
      "affidiscount": "0.30",
      "admindiscount": "1000",
      "primediscount": "0.1",
      "created_at": "2024-08-15 11:56:55",
      "updated_at": "2025-04-06 14:37:55",
      "discount": " - 0.10% discount",
    },
  ];

  ExamDataNotifier() : super(rawExamData.map(ExamDataOption.fromJson).toList());

  Future<List<ExamDataOption>> fetchExamOptions() async {
    // In a real application, this would be your API call
    await Future.delayed(const Duration(milliseconds: 300));
    return state;
  }
}

final examDataNotifierProvider =
    StateNotifierProvider<ExamDataNotifier, List<ExamDataOption>>((ref) {
      return ExamDataNotifier();
    });

// StateProvider to hold the single selected exam option
final selectedExamOptionProvider = StateProvider<ExamDataOption?>(
  (ref) => null,
);
