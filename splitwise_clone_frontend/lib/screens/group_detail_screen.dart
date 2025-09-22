import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/group.dart';
import '../models/expense.dart';

class GroupDetailScreen extends StatefulWidget {
  final Group group;
  GroupDetailScreen({required this.group});

  @override
  _GroupDetailScreenState createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final api = ApiService();
  late Future<List<Expense>> expenses;

  @override
  void initState() {
    super.initState();
    expenses = api.fetchExpenses(widget.group.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: FutureBuilder<List<Expense>>(
        future: expenses,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No expenses yet"));
          }

          final data = snapshot.data!;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              final e = data[i];
              return ListTile(
                title: Text(e.description),
                subtitle: Text("${e.category} • \$${e.amount}"),
              );
            },
          );
        },
      ),
    );
  }
}
