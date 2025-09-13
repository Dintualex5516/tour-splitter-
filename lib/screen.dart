import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tripapp/main.dart';


/// Common glass effect widgets
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A237E), Colors.black],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(
            color: Colors.white12.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 3,
          )
        ],
      ),
      child: child,
    );
  }
}

/// ---------- EXPENSE SCREEN ----------
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  String? paidBy;
  List<String> selectedMembers = [];
  String category = "Misc";
  final categories = ["Food", "Travel", "Stay", "Misc"];

  @override
  Widget build(BuildContext context) {
    final expenses = ExpenseController.getExpenses();
    final memberMap = TripController.getMemberMap();
    final allMembers = memberMap.keys.toList();

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text("Expenses"),
          elevation: 0,
        ),
        body: ListView.builder(
          itemCount: expenses.length,
          itemBuilder: (context, i) {
            final e = expenses[i];
            final paidMember = memberMap[e['paidBy']];
            final splitMembers = (e['splitBetween'] as List).map((m) {
              final member = memberMap[m];
              return "${member?['name']} (${member?['contact']})";
            }).toList();

            return GlassCard(
              child: ListTile(
                title: Text(e["title"], style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                  "₹${e["amount"]} paid by ${paidMember?['name']} (${paidMember?['contact']})\n"
                  "Split: ${splitMembers.join(', ')}\nCategory: ${e['category']}",
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white70),
                  onPressed: () {
                    ExpenseController.deleteExpense(i);
                    setState(() {});
                  },
                ),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.indigoAccent.shade400,
          onPressed: () {
            selectedMembers = [];
            paidBy = null;
            category = "Misc";

            showDialog(
              context: context,
              builder: (_) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                  backgroundColor: Colors.black87,
                  title: const Text("Add Expense", style: TextStyle(color: Colors.white)),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: "Title",
                            labelStyle: TextStyle(color: Colors.white70),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                        TextField(
                          controller: amountCtrl,
                          decoration: const InputDecoration(
                            labelText: "Amount",
                            labelStyle: TextStyle(color: Colors.white70),
                          ),
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: paidBy,
                          hint: const Text("Paid By"),
                          dropdownColor: Colors.black87,
                          style: const TextStyle(color: Colors.white),
                          items: allMembers
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text("${memberMap[m]?['name']} (${memberMap[m]?['contact']})"),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setDialogState(() => paidBy = v);
                          },
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: category,
                          hint: const Text("Category"),
                          dropdownColor: Colors.black87,
                          style: const TextStyle(color: Colors.white),
                          items: categories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            setDialogState(() => category = v ?? "Misc");
                          },
                        ),
                        const SizedBox(height: 10),
                        const Text("Split Between", style: TextStyle(color: Colors.white)),
                        Wrap(
                          spacing: 8,
                          children: allMembers.map((m) {
                            final selected = selectedMembers.contains(m);
                            return FilterChip(
                              label: Text("${memberMap[m]?['name']} (${memberMap[m]?['contact']})",
                                  style: const TextStyle(color: Colors.white)),
                              selected: selected,
                              selectedColor: Colors.indigoAccent.shade100.withOpacity(0.5),
                              checkmarkColor: Colors.indigo[900],
                              onSelected: (s) {
                                setDialogState(() {
                                  if (s) {
                                    selectedMembers.add(m);
                                  } else {
                                    selectedMembers.remove(m);
                                  }
                                });
                              },
                              backgroundColor: Colors.white10,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        if (paidBy != null && selectedMembers.isNotEmpty) {
                          ExpenseController.addExpense(
                            titleCtrl.text,
                            double.tryParse(amountCtrl.text) ?? 0,
                            paidBy!,
                            selectedMembers,
                            category: category,
                          );
                          titleCtrl.clear();
                          amountCtrl.clear();
                          paidBy = null;
                          selectedMembers = [];
                          Navigator.pop(context);
                          setState(() {});
                        }
                      },
                      child: const Text("Save"),
                    )
                  ],
                ),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

/// ---------- SUMMARY SCREEN ----------
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final balances = ExpenseController.calculateBalances();
    final expenses = ExpenseController.getExpenses();
    final memberMap = TripController.getMemberMap();

    Map<String, double> paidAmounts = {};
    for (var e in expenses) {
      final paidBy = e['paidBy'] as String;
      paidAmounts[paidBy] = (paidAmounts[paidBy] ?? 0) + (e['amount'] as double);
    }

    double total = expenses.fold<double>(0.0, (sum, e) => sum + (e['amount'] as double));

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text("Summary"),
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "Total Trip Expense: ₹$total",
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              const Text(
                "Balances & Paid Amounts",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  children: balances.entries.map((e) {
                    final member = memberMap[e.key];
                    final paid = paidAmounts[e.key] ?? 0.0;
                    return GlassCard(
                      child: ListTile(
                        title: Text("${member?['name']}", style: const TextStyle(color: Colors.white)),
                        subtitle:
                            Text("${member?['contact']}", style: const TextStyle(color: Colors.white70)),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("Balance: ₹${e.value.toStringAsFixed(2)}",
                                style: const TextStyle(color: Colors.white)),
                            Text("Paid: ₹${paid.toStringAsFixed(2)}",
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------- DASHBOARD SCREEN ----------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryTotals = ExpenseController.categoryTotals();

    final sections = categoryTotals.entries
        .map((e) => PieChartSectionData(
              value: e.value,
              title: "${e.key}\n₹${e.value.toStringAsFixed(0)}",
              radius: 50,
              titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
              color: _getCategoryColor(e.key),
            ))
        .toList();

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text("Dashboard"),
          elevation: 0,
        ),
        body: Center(
          child: sections.isEmpty
              ? const Text("No Expenses yet", style: TextStyle(color: Colors.white))
              : SizedBox(
                  height: 300,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 0,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case "food":
        return Colors.deepOrangeAccent;
      case "travel":
        return Colors.indigoAccent;
      case "stay":
        return Colors.tealAccent;
      case "misc":
      default:
        return Colors.grey;
    }
  }
}

/// ---------- MEMBERS SCREEN ----------
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final nameCtrl = TextEditingController();
  final contactCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final trips = TripController.getTrips();
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text("Members"),
          elevation: 0,
        ),
        body: ListView.builder(
          itemCount: trips.length,
          itemBuilder: (context, i) {
            final t = trips[i];
            final members = t['members'] as List;
            return GlassCard(
              child: ExpansionTile(
                textColor: Colors.white,
                iconColor: Colors.white,
                title:
                    Text(t["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(t["destination"]),
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: members.length,
                    itemBuilder: (context, j) {
                      final m = members[j];
                      return ListTile(
                        leading: const Icon(Icons.person, color: Colors.white70),
                        title: Text(m['name'], style: const TextStyle(color: Colors.white70)),
                        subtitle:
                            Text(m['contact'], style: const TextStyle(color: Colors.white60)),
                      );
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.person_add, color: Colors.white70),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: Colors.black87,
                              title: const Text("Add Member",
                                  style: TextStyle(color: Colors.white)),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    style: const TextStyle(color: Colors.white),
                                    controller: nameCtrl,
                                    decoration: const InputDecoration(
                                      labelText: "Name",
                                      labelStyle: TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                  TextField(
                                    style: const TextStyle(color: Colors.white),
                                    controller: contactCtrl,
                                    decoration: const InputDecoration(
                                      labelText: "Contact",
                                      labelStyle: TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    if (nameCtrl.text.isNotEmpty &&
                                        contactCtrl.text.isNotEmpty) {
                                      TripController.addMember(
                                          i, nameCtrl.text, contactCtrl.text);
                                      nameCtrl.clear();
                                      contactCtrl.clear();
                                      setState(() {});
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text("Save"),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
