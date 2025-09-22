import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/group.dart';
import '../models/expense.dart';

class ApiService {
  static const baseUrl = "http://127.0.0.1:8000";

  Future<List<Group>> fetchGroups() async {
    final res = await http.get(Uri.parse("$baseUrl/groups"));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((g) => Group.fromJson(g)).toList();
    } else {
      throw Exception("Failed to load groups");
    }
  }

  Future<List<Expense>> fetchExpenses(int groupId) async {
    final res = await http.get(Uri.parse("$baseUrl/groups/$groupId/expenses"));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Expense.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load expenses");
    }
  }

  Future<Map<String, dynamic>> fetchBalances(int groupId) async {
    final res = await http.get(Uri.parse("$baseUrl/groups/$groupId/balances"));
    if (res.statusCode == 200) {
      return json.decode(res.body);
    } else {
      throw Exception("Failed to load balances");
    }
  }
}
