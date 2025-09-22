import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const SplitwiseApp());
}

class SplitwiseApp extends StatelessWidget {
  const SplitwiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Splitwise',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        primaryColor: const Color(0xFF1CC29F),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1CC29F),
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1CC29F),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF1CC29F),
          foregroundColor: Colors.white,
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          labelStyle: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: const GroupsPage(),
    );
  }
}

// =================== GROUPS PAGE ===================
class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  _GroupsPageState createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  List groups = [];
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchGroups() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      final res = await http.get(Uri.parse('http://127.0.0.1:8000/groups'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          groups = data ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load groups. Status: ${res.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error connecting to server';
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchGroups();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Splitwise'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1CC29F)))
          : errorMessage != null
              ? _buildErrorState()
              : groups.isEmpty
                  ? _buildEmptyState()
                  : _buildGroupsList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Add group functionality
        },
        icon: const Icon(Icons.add),
        label: const Text('Add group'),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Connection Error',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: fetchGroups,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No groups yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a group to split expenses with friends',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final g = groups[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GroupDetailPage(
                      groupId: g['id'] ?? 0,
                      groupName: g['name'] ?? 'Unknown Group',
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF1CC29F),
                      radius: 24,
                      child: Text(
                        (g['name'] ?? 'G')[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g['name'] ?? 'Unknown Group',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.people_outline, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                '${g['member_ids']?.length ?? 0} members',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// =================== GROUP DETAIL (Tabs) ===================
class GroupDetailPage extends StatefulWidget {
  final int groupId;
  final String groupName;
  const GroupDetailPage(
      {super.key, required this.groupId, required this.groupName});

  @override
  _GroupDetailPageState createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: Text(widget.groupName),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.receipt_long), text: "Expenses"),
              Tab(icon: Icon(Icons.balance), text: "Balances"),
              Tab(icon: Icon(Icons.payment), text: "Settle up"),
              Tab(icon: Icon(Icons.analytics_outlined), text: "Summary"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ExpensesTab(groupId: widget.groupId),
            BalancesTab(groupId: widget.groupId),
            SettleUpTab(groupId: widget.groupId),
            SummaryTab(groupId: widget.groupId),
          ],
        ),
      ),
    );
  }
}

// =================== EXPENSES TAB ===================
class ExpensesTab extends StatefulWidget {
  final int groupId;
  const ExpensesTab({super.key, required this.groupId});

  @override
  _ExpensesTabState createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<ExpensesTab> {
  List expenses = [];
  List members = [];
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchExpenses() async {
    try {
      final res = await http
          .get(Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/expenses'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          expenses = data ?? [];
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading expenses';
      });
    }
  }

  Future<void> fetchMembers() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      final res = await http
          .get(Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/members'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          members = data ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load members';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error connecting to server';
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchExpenses();
    fetchMembers();
  }

  void _openAddExpenseDialog() {
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No members available')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AddExpenseDialog(
        groupId: widget.groupId,
        members: members,
        onExpenseAdded: fetchExpenses,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1CC29F)));
    }
    
    if (errorMessage != null) {
      return _buildErrorState();
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: expenses.isEmpty
          ? _buildEmptyExpensesState()
          : RefreshIndicator(
              color: const Color(0xFF1CC29F),
              onRefresh: fetchExpenses,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final e = expenses[index];
                  return _buildExpenseCard(e);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                fetchExpenses();
                fetchMembers();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyExpensesState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No expenses yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add an expense to get started',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseCard(Map expense) {
    final amount = expense['amount'] ?? 0.0;
    final description = expense['description'] ?? 'Unknown expense';
    final paidBy = expense['paid_by'] ?? 'Unknown';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1CC29F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt,
                  color: Color(0xFF1CC29F),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Paid by $paidBy',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1CC29F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =================== ADD EXPENSE DIALOG ===================
class AddExpenseDialog extends StatefulWidget {
  final int groupId;
  final List members;
  final VoidCallback onExpenseAdded;

  const AddExpenseDialog(
      {super.key,
      required this.groupId,
      required this.members,
      required this.onExpenseAdded});

  @override
  _AddExpenseDialogState createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  int? paidById;
  Set<int> splitBetween = {};

  Future<void> submitExpense() async {
    if (descriptionController.text.isEmpty ||
        amountController.text.isEmpty ||
        paidById == null ||
        splitBetween.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all fields'),
          backgroundColor: Colors.red[400],
        ),
      );
      return;
    }

    try {
      final body = {
        "description": descriptionController.text,
        "amount": double.parse(amountController.text),
        "paid_by": paidById,
        "category": "general",
        "split_between": splitBetween.toList(),
      };

      final res = await http.post(
        Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/expenses'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (res.statusCode == 200) {
        widget.onExpenseAdded();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense added successfully'),
            backgroundColor: Color(0xFF1CC29F),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add expense: ${res.statusCode}'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.add_circle_outline, color: Color(0xFF1CC29F), size: 28),
                const SizedBox(width: 12),
                const Text(
                  "Add Expense",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.description_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: paidById,
              decoration: InputDecoration(
                labelText: "Paid by",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              items: widget.members
                  .map((m) => DropdownMenuItem<int>(
                        value: m['id'] as int?,
                        child: Text(m['email'] ?? 'Unknown'),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => paidById = val),
            ),
            const SizedBox(height: 16),
            const Text(
              "Split between:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: Column(
                  children: widget.members
                      .map((m) => CheckboxListTile(
                            activeColor: const Color(0xFF1CC29F),
                            value: splitBetween.contains(m['id'] as int?),
                            title: Text(m['email'] ?? 'Unknown'),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  splitBetween.add(m['id'] as int);
                                } else {
                                  splitBetween.remove(m['id'] as int);
                                }
                              });
                            },
                          ))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: submitExpense,
                    child: const Text("Add Expense"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =================== BALANCES TAB ===================
class BalancesTab extends StatefulWidget {
  final int groupId;
  const BalancesTab({super.key, required this.groupId});

  @override
  _BalancesTabState createState() => _BalancesTabState();
}

class _BalancesTabState extends State<BalancesTab> {
  Map balances = {};
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchBalances() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      final res = await http
          .get(Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/balances'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          balances = data ?? {};
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load balances';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error connecting to server';
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBalances();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1CC29F)));
    }
    
    if (errorMessage != null) {
      return _buildErrorState();
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: balances.isEmpty
          ? _buildEmptyBalancesState()
          : RefreshIndicator(
              color: const Color(0xFF1CC29F),
              onRefresh: fetchBalances,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: balances.entries.length,
                itemBuilder: (context, index) {
                  final entry = balances.entries.elementAt(index);
                  return _buildBalanceCard(entry.key, entry.value);
                },
              ),
            ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchBalances,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyBalancesState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.balance_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'All settled up!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No outstanding balances in this group',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(String userId, double balance) {
    final isPositive = balance >= 0;
    final color = isPositive ? Colors.green[600] : Colors.red[600];
    final icon = isPositive ? Icons.arrow_upward : Icons.arrow_downward;
    final text = isPositive ? 'gets back' : 'owes';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color?.withOpacity(0.1),
                radius: 20,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User $userId',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${balance.abs().toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =================== SETTLE UP TAB ===================
class SettleUpTab extends StatefulWidget {
  final int groupId;
  const SettleUpTab({super.key, required this.groupId});

  @override
  _SettleUpTabState createState() => _SettleUpTabState();
}

class _SettleUpTabState extends State<SettleUpTab> {
  List members = [];
  int? payerId;
  int? payeeId;
  final amountController = TextEditingController();
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchMembers() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      final res = await http
          .get(Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/members'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          members = data ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load members';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error connecting to server';
        isLoading = false;
      });
    }
  }

  Future<void> submitSettlement() async {
    if (payerId == null || payeeId == null || amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all fields'),
          backgroundColor: Colors.red[400],
        ),
      );
      return;
    }
    
    try {
      final body = {
        "paid_by": payerId,
        "amount": double.parse(amountController.text),
        "description": "Settlement",
        "category": "settlement",
        "split_between": [payeeId],
        "settle_up": true,
      };
      
      final res = await http.post(
        Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/expenses'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Settlement recorded successfully"),
            backgroundColor: Color(0xFF1CC29F),
          ),
        );
        amountController.clear();
        setState(() {
          payerId = null;
          payeeId = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to record settlement: ${res.statusCode}"),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMembers();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1CC29F)));
    }
    
    if (errorMessage != null) {
      return _buildErrorState();
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1CC29F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.payment,
                            color: Color(0xFF1CC29F),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Record a payment',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<int>(
                      value: payerId,
                      decoration: InputDecoration(
                        labelText: "Who paid?",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      items: members
                          .map<DropdownMenuItem<int>>(
                              (m) => DropdownMenuItem<int>(
                                    value: m['id'] as int?,
                                    child: Text(m['email'] ?? 'Unknown'),
                                  ))
                          .toList(),
                      onChanged: (val) => setState(() => payerId = val),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: payeeId,
                      decoration: InputDecoration(
                        labelText: "To whom?",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      items: members
                          .map<DropdownMenuItem<int>>(
                              (m) => DropdownMenuItem<int>(
                                    value: m['id'] as int?,
                                    child: Text(m['email'] ?? 'Unknown'),
                                  ))
                          .toList(),
                      onChanged: (val) => setState(() => payeeId = val),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountController,
                      decoration: InputDecoration(
                        labelText: "How much?",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: submitSettlement,
                        icon: const Icon(Icons.check),
                        label: const Text("Record Payment"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'How it works',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Record payments between group members to keep track of who owes what. This will update everyone\'s balances automatically.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchMembers,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// =================== SUMMARY TAB ===================
class SummaryTab extends StatefulWidget {
  final int groupId;
  const SummaryTab({super.key, required this.groupId});

  @override
  _SummaryTabState createState() => _SummaryTabState();
}

class _SummaryTabState extends State<SummaryTab> {
  Map summary = {};
  late String currentMonth;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    currentMonth = "${now.year}-${now.month.toString().padLeft(2, '0')}";
    fetchSummary();
  }

  Future<void> fetchSummary() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      final res = await http.get(
        Uri.parse('http://127.0.0.1:8000/groups/${widget.groupId}/summary?month=$currentMonth'),
      );
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          summary = data ?? {};
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load summary';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error connecting to server';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1CC29F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.analytics,
                            color: Color(0xFF1CC29F),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Monthly Summary',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _getMonthName(currentMonth),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: fetchSummary,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1CC29F)))
                : errorMessage != null
                    ? _buildErrorState()
                    : summary.isEmpty
                        ? _buildEmptySummaryState()
                        : RefreshIndicator(
                            color: const Color(0xFF1CC29F),
                            onRefresh: fetchSummary,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: summary.entries.length,
                              itemBuilder: (context, index) {
                                final entry = summary.entries.elementAt(index);
                                return _buildSummaryCard(entry.key, entry.value);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchSummary,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySummaryState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No activity this month',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some expenses to see your summary',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String key, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1CC29F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bar_chart,
                  color: Color(0xFF1CC29F),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _formatSummaryKey(key),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '\${_formatValue(value)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1CC29F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMonthName(String monthCode) {
    final parts = monthCode.split('-');
    final year = parts[0];
    final month = int.parse(parts[1]);
    
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    return '${months[month - 1]} $year';
  }

  String _formatSummaryKey(String key) {
    return key.replaceAll('_', ' ').split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatValue(dynamic value) {
    if (value is num) {
      return value.toStringAsFixed(2);
    }
    return value.toString();
  }
}
