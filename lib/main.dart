// // lib/main.dart
// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:fl_chart/fl_chart.dart';

// /// ---------- STORAGE SERVICE ----------
// class StorageService {
//   static late Box tripsBox;
//   static late Box expensesBox;

//   static Future<void> init() async {
//     tripsBox = await Hive.openBox('trips');
//     expensesBox = await Hive.openBox('expenses');
//   }
// }

// /// ---------- TRIP CONTROLLER ----------
// class TripController {
//   static List getTrips() => StorageService.tripsBox.values.toList();

//   static void addTrip(String name, String destination) {
//     StorageService.tripsBox.add({
//       "name": name,
//       "destination": destination,
//       "members": [],
//     });
//   }

//   static void deleteTrip(int index) =>
//       StorageService.tripsBox.deleteAt(index);

//   static void addMember(int tripIndex, String name, String contact) {
//     final trip = StorageService.tripsBox.getAt(tripIndex) as Map;
//     final members = List.from(trip['members'] ?? []);
//     members.add({"name": name, "contact": contact});
//     trip['members'] = members;
//     StorageService.tripsBox.putAt(tripIndex, trip);
//   }

//   static Map<String, Map<String, String>> getMemberMap() {
//     final trips = getTrips();
//     Map<String, Map<String, String>> map = {};
//     for (var t in trips) {
//       for (var m in t['members'] as List) {
//         map[m['name']] = {"name": m['name'], "contact": m['contact']};
//       }
//     }
//     return map;
//   }

//   static List<String> getAllMembers() => getMemberMap().keys.toList();
// }

// /// ---------- EXPENSE CONTROLLER ----------
// class ExpenseController {
//   static List getExpenses() => StorageService.expensesBox.values.toList();

//   static void addExpense(String title, double amount, String paidBy,
//       List<String> splitBetween,
//       {String category = "Misc"}) {
//     StorageService.expensesBox.add({
//       "title": title,
//       "amount": amount,
//       "paidBy": paidBy,
//       "splitBetween": splitBetween,
//       "category": category,
//     });
//   }

//   static void deleteExpense(int index) =>
//       StorageService.expensesBox.deleteAt(index);

//   static Map<String, double> calculateBalances() {
//     final expenses = getExpenses();
//     Map<String, double> balances = {};
//     for (var e in expenses) {
//       double share = e['amount'] / (e['splitBetween'] as List).length;
//       for (String member in e['splitBetween']) {
//         balances[member] = (balances[member] ?? 0) - share;
//       }
//       balances[e['paidBy']] = (balances[e['paidBy']] ?? 0) + e['amount'];
//     }
//     return balances;
//   }

//   static Map<String, double> categoryTotals() {
//     final expenses = getExpenses();
//     Map<String, double> totals = {};
//     for (var e in expenses) {
//       String cat = e['category'] ?? "Misc";
//       totals[cat] = (totals[cat] ?? 0) + (e['amount'] as double);
//     }
//     return totals;
//   }
// }

// /// ---------- MAIN ----------
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Hive.initFlutter();
//   await StorageService.init();
//   runApp(const MyApp());
// }

// /// ---------- APP ----------
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Trip Expense Splitter',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorSchemeSeed: Colors.teal,
//       ),
//       debugShowCheckedModeBanner: false,
//       home: const HomeScreen(),
//     );
//   }
// }

// /// ---------- HOME SCREEN ----------
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _index = 0;

//   final screens = const [
//     TripScreen(),
//     ExpenseScreen(),
//     SummaryScreen(),
//     DashboardScreen(),
//     MembersScreen(), // new screen
//   ];@override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: screens[_index],
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _index,
//         onDestinationSelected: (i) => setState(() => _index = i),
//         destinations: const [
//           NavigationDestination(icon: Icon(Icons.card_travel), label: "Trips"),
//           NavigationDestination(icon: Icon(Icons.money), label: "Expenses"),
//           NavigationDestination(icon: Icon(Icons.balance), label: "Summary"),
//           NavigationDestination(icon: Icon(Icons.dashboard), label: "Dashboard"),
//           NavigationDestination(icon: Icon(Icons.group), label: "Members"), // new
//         ],
//       ),
//     );
//   }
// }


// /// ---------- TRIP SCREEN ----------
// class TripScreen extends StatefulWidget {
//   const TripScreen({super.key});

//   @override
//   State<TripScreen> createState() => _TripScreenState();
// }

// class _TripScreenState extends State<TripScreen> {
//   final nameCtrl = TextEditingController();
//   final destCtrl = TextEditingController();
//   final memberNameCtrl = TextEditingController();
//   final memberContactCtrl = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     final trips = TripController.getTrips();

//     return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Trips"))),
//       body: ListView.builder(
//         itemCount: trips.length,
//         itemBuilder: (context, i) {
//           final t = trips[i];
//           final members = t['members'] as List;
//           return Card(
//             margin: const EdgeInsets.all(8),
//             child: ExpansionTile(
//               title: Text(t["name"]),
//               subtitle: Text(t["destination"]),
//               children: [
//                 ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: members.length,
//                   itemBuilder: (context, j) {
//                     final m = members[j];
//                     return ListTile(
//                       leading: const Icon(Icons.person),
//                       title: Text(m['name']),
//                       subtitle: Text(m['contact']),
//                     );
//                   },
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.person_add),
//                       onPressed: () {
//                         showDialog(
//                           context: context,
//                           builder: (_) => AlertDialog(
//                             title: const Text("Add Member"),
//                             content: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 TextField(
//                                   controller: memberNameCtrl,
//                                   decoration:
//                                   const InputDecoration(labelText: "Name"),
//                                 ),
//                                 TextField(
//                                   controller: memberContactCtrl,
//                                   decoration: const InputDecoration(
//                                       labelText: "Contact"),
//                                 ),
//                               ],
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () {
//                                   if (memberNameCtrl.text.isNotEmpty &&
//                                       memberContactCtrl.text.isNotEmpty) {
//                                     TripController.addMember(
//                                         i,
//                                         memberNameCtrl.text,
//                                         memberContactCtrl.text);
//                                     memberNameCtrl.clear();
//                                     memberContactCtrl.clear();
//                                     setState(() {});
//                                     Navigator.pop(context);}
//                                 },
//                                 child: const Text("Save"),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.delete),
//                       onPressed: () {
//                         TripController.deleteTrip(i);
//                         setState(() {});
//                       },
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           showDialog(
//             context: context,
//             builder: (_) => AlertDialog(
//               title: const Text("Add Trip"),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: nameCtrl,
//                     decoration: const InputDecoration(labelText: "Trip Name"),
//                   ),
//                   TextField(
//                     controller: destCtrl,
//                     decoration:
//                     const InputDecoration(labelText: "Destination"),
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     if (nameCtrl.text.isNotEmpty &&
//                         destCtrl.text.isNotEmpty) {
//                       TripController.addTrip(nameCtrl.text, destCtrl.text);
//                       nameCtrl.clear();
//                       destCtrl.clear();
//                       setState(() {});
//                       Navigator.pop(context);
//                     }
//                   },
//                   child: const Text("Save"),
//                 ),
//               ],
//             ),
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

// /// ---------- EXPENSE SCREEN ----------
// class ExpenseScreen extends StatefulWidget {
//   const ExpenseScreen({super.key});

//   @override
//   State<ExpenseScreen> createState() => _ExpenseScreenState();
// }

// class _ExpenseScreenState extends State<ExpenseScreen> {
//   final titleCtrl = TextEditingController();
//   final amountCtrl = TextEditingController();
//   String? paidBy;
//   List<String> selectedMembers = [];
//   String category = "Misc";
//   final categories = ["Food", "Travel", "Stay", "Misc"];

//   @override
//   Widget build(BuildContext context) {
//     final expenses = ExpenseController.getExpenses();
//     final memberMap = TripController.getMemberMap(); // name -> {name, contact}
//     final allMembers = memberMap.keys.toList();

//     return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Expenses"))),
//       body: ListView.builder(
//         itemCount: expenses.length,
//         itemBuilder: (context, i) {
//           final e = expenses[i];
//           final paidMember = memberMap[e['paidBy']];
//           final splitMembers = (e['splitBetween'] as List).map((m) {
//             final member = memberMap[m];
//             return "${member?['name']} (${member?['contact']})";
//           }).toList();

//           return Card(
//             margin: const EdgeInsets.all(8),
//             child: ListTile(
//               title: Text(e["title"]),
//               subtitle: Text(
//                   "₹${e["amount"]} paid by ${paidMember?['name']} (${paidMember?['contact']})\nSplit: ${splitMembers.join(', ')}\nCategory: ${e['category']}"),
//               trailing: IconButton(
//                 icon: const Icon(Icons.delete),
//                 onPressed: () {
//                   ExpenseController.deleteExpense(i);
//                   setState(() {});
//                 },
//               ),
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           selectedMembers = [];
//           paidBy = null;
//           category = "Misc";}
//                                 },
//                                 child: const Text("Save"),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.delete),
//                       onPressed: () {
//                         TripController.deleteTrip(i);
//                         setState(() {});
//                       },
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           showDialog(
//             context: context,
//             builder: (_) => AlertDialog(
//               title: const Text("Add Trip"),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: nameCtrl,
//                     decoration: const InputDecoration(labelText: "Trip Name"),
//                   ),
//                   TextField(
//                     controller: destCtrl,
//                     decoration:
//                     const InputDecoration(labelText: "Destination"),
//                   ),
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     if (nameCtrl.text.isNotEmpty &&
//                         destCtrl.text.isNotEmpty) {
//                       TripController.addTrip(nameCtrl.text, destCtrl.text);
//                       nameCtrl.clear();
//                       destCtrl.clear();
//                       setState(() {});
//                       Navigator.pop(context);
//                     }
//                   },
//                   child: const Text("Save"),
//                 ),
//               ],
//             ),
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

// /// ---------- EXPENSE SCREEN ----------
// class ExpenseScreen extends StatefulWidget {
//   const ExpenseScreen({super.key});

//   @override
//   State<ExpenseScreen> createState() => _ExpenseScreenState();
// }

// class _ExpenseScreenState extends State<ExpenseScreen> {
//   final titleCtrl = TextEditingController();
//   final amountCtrl = TextEditingController();
//   String? paidBy;
//   List<String> selectedMembers = [];
//   String category = "Misc";
//   final categories = ["Food", "Travel", "Stay", "Misc"];

//   @override
//   Widget build(BuildContext context) {
//     final expenses = ExpenseController.getExpenses();
//     final memberMap = TripController.getMemberMap(); // name -> {name, contact}
//     final allMembers = memberMap.keys.toList();

//     return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Expenses"))),
//       body: ListView.builder(
//         itemCount: expenses.length,
//         itemBuilder: (context, i) {
//           final e = expenses[i];
//           final paidMember = memberMap[e['paidBy']];
//           final splitMembers = (e['splitBetween'] as List).map((m) {
//             final member = memberMap[m];
//             return "${member?['name']} (${member?['contact']})";
//           }).toList();

//           return Card(
//             margin: const EdgeInsets.all(8),
//             child: ListTile(
//               title: Text(e["title"]),
//               subtitle: Text(
//                   "₹${e["amount"]} paid by ${paidMember?['name']} (${paidMember?['contact']})\nSplit: ${splitMembers.join(', ')}\nCategory: ${e['category']}"),
//               trailing: IconButton(
//                 icon: const Icon(Icons.delete),
//                 onPressed: () {
//                   ExpenseController.deleteExpense(i);
//                   setState(() {});
//                 },
//               ),
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           selectedMembers = [];
//           paidBy = null;
//           category = "Misc";

// showDialog(
//             context: context,
//             builder: (_) => StatefulBuilder(
//               builder: (context, setDialogState) => AlertDialog(
//                 title: const Text("Add Expense"),
//                 content: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       TextField(
//                         controller: titleCtrl,
//                         decoration:
//                         const InputDecoration(labelText: "Title"),
//                       ),
//                       TextField(
//                         controller: amountCtrl,
//                         decoration:
//                         const InputDecoration(labelText: "Amount"),
//                         keyboardType: TextInputType.number,
//                       ),
//                       const SizedBox(height: 10),
//                       DropdownButtonFormField<String>(
//                         value: paidBy,
//                         hint: const Text("Paid By"),
//                         items: allMembers
//                             .map((m) => DropdownMenuItem(
//                           value: m,
//                           child: Text(
//                               "${memberMap[m]?['name']} (${memberMap[m]?['contact']})"),
//                         ))
//                             .toList(),
//                         onChanged: (v) {
//                           setDialogState(() => paidBy = v);
//                         },
//                       ),
//                       const SizedBox(height: 10),
//                       DropdownButtonFormField<String>(
//                         value: category,
//                         hint: const Text("Category"),
//                         items: categories
//                             .map((c) =>
//                             DropdownMenuItem(value: c, child: Text(c)))
//                             .toList(),
//                         onChanged: (v) {
//                           setDialogState(() => category = v ?? "Misc");
//                         },
//                       ),
//                       const SizedBox(height: 10),
//                       const Text("Split Between"),
//                       Wrap(
//                         spacing: 8,
//                         children: allMembers.map((m) {
//                           final selected = selectedMembers.contains(m);
//                           return FilterChip(
//                             label: Text(
//                                 "${memberMap[m]?['name']} (${memberMap[m]?['contact']})"),
//                             selected: selected,
//                             onSelected: (s) {
//                               setDialogState(() {
//                                 if (s) {
//                                   selectedMembers.add(m);
//                                 } else {
//                                   selectedMembers.remove(m);
//                                 }
//                               });
//                             },
//                           );
//                         }).toList(),
//                       ),
//                     ],
//                   ),
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () {
//                       if (paidBy != null && selectedMembers.isNotEmpty) {
//                         ExpenseController.addExpense(
//                           titleCtrl.text,
//                           double.tryParse(amountCtrl.text) ?? 0,
//                           paidBy!,
//                           selectedMembers,
//                           category: category,
//                         );
//                         titleCtrl.clear();
//                         amountCtrl.clear();
//                         paidBy = null;
//                         selectedMembers = [];
//                         Navigator.pop(context);
//                         setState(() {});
//                       }
//                     },
//                     child: const Text("Save"),
//                   )
//                 ],
//               ),
//             ),
//           );
//         },child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

// /// ---------- SUMMARY SCREEN ----------
// class SummaryScreen extends StatelessWidget {
//   const SummaryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final balances = ExpenseController.calculateBalances();
//     final expenses = ExpenseController.getExpenses();
//     final memberMap = TripController.getMemberMap();

//     // Calculate how much each member paid
//     Map<String, double> paidAmounts = {};
//     for (var e in expenses) {
//       final paidBy = e['paidBy'] as String;
//       paidAmounts[paidBy] = (paidAmounts[paidBy] ?? 0) + (e['amount'] as double);
//     }

//     double total = expenses.fold<double>(0.0, (sum, e) => sum + (e['amount'] as double));

//     return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Summary"))),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Text("Total Trip Expense: ₹$total",
//                 style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 20),
//             const Text("Balances & Paid Amounts",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 10),
//             Expanded(
//               child: ListView(
//                 children: balances.entries.map((e) {
//                   final member = memberMap[e.key];
//                   final paid = paidAmounts[e.key] ?? 0.0;
//                   return ListTile(
//                     title: Text("${member?['name']}"),
//                     subtitle: Text("${member?['contact']}"),
//                     trailing: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         Text("Balance: ₹${e.value.toStringAsFixed(2)}"),
//                         Text("Paid: ₹${paid.toStringAsFixed(2)}"),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /// ---------- DASHBOARD SCREEN ----------
// class DashboardScreen extends StatelessWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final categoryTotals = ExpenseController.categoryTotals();

//     final sections = categoryTotals.entries
//         .map((e) => PieChartSectionData(
//       value: e.value,
//       title: "${e.key}\n₹${e.value.toStringAsFixed(0)}",
//       radius: 50,
//       titleStyle: const TextStyle(fontSize: 12, color: Colors.black),
//     ))
//         .toList();

//     return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Dashboard"))),
//       body: Center(
//         child: sections.isEmpty
//             ? const Text("No Expenses yet")
//             : SizedBox(
//           height: 300,
//           child: PieChart(
//             PieChartData(
//               sections: sections,
//               centerSpaceRadius: 0,
//               sectionsSpace: 2,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// class MembersScreen extends StatefulWidget {
//   const MembersScreen({super.key});

//   @override
//   State<MembersScreen> createState() => _MembersScreenState();
// }

// class _MembersScreenState extends State<MembersScreen> {
//   final nameCtrl = TextEditingController();
//   final contactCtrl = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     final trips = TripController.getTrips();return Scaffold(
//       appBar: AppBar(title: const Center(child: Text("Members"))),
//       body: ListView.builder(
//         itemCount: trips.length,
//         itemBuilder: (context, i) {
//           final t = trips[i];
//           final members = t['members'] as List;
//           return Card(
//             margin: const EdgeInsets.all(8),
//             child: ExpansionTile(
//               title: Text(t["name"]),
//               subtitle: Text(t["destination"]),
//               children: [
//                 ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: members.length,
//                   itemBuilder: (context, j) {
//                     final m = members[j];
//                     return ListTile(
//                       leading: const Icon(Icons.person),
//                       title: Text(m['name']),
//                       subtitle: Text(m['contact']),
//                     );
//                   },
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.person_add),
//                       onPressed: () {
//                         showDialog(
//                           context: context,
//                           builder: (_) => AlertDialog(
//                             title: const Text("Add Member"),
//                             content: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 TextField(
//                                   controller: nameCtrl,
//                                   decoration:
//                                   const InputDecoration(labelText: "Name"),
//                                 ),
//                                 TextField(
//                                   controller: contactCtrl,
//                                   decoration:
//                                   const InputDecoration(labelText: "Contact"),
//                                 ),
//                               ],
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () {
//                                   if (nameCtrl.text.isNotEmpty &&
//                                       contactCtrl.text.isNotEmpty) {
//                                     TripController.addMember(
//                                         i,
//                                         nameCtrl.text,
//                                         contactCtrl.text);
//                                     nameCtrl.clear();
//                                     contactCtrl.clear();
//                                     setState(() {});
//                                     Navigator.pop(context);
//                                   }
//                                 },
//                                 child: const Text("Save"),
//                               )
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }






















import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tripapp/screen.dart';

/// ---------- STORAGE SERVICE ----------
class StorageService {
  static late Box tripsBox;
  static late Box expensesBox;

  static Future<void> init() async {
    tripsBox = await Hive.openBox('trips');
    expensesBox = await Hive.openBox('expenses');
  }
}

/// ---------- TRIP CONTROLLER ----------
class TripController {
  static List getTrips() => StorageService.tripsBox.values.toList();

  static void addTrip(String name, String destination) {
    StorageService.tripsBox.add({
      "name": name,
      "destination": destination,
      "members": [],
    });
  }

  static void deleteTrip(int index) => StorageService.tripsBox.deleteAt(index);

  static void addMember(int tripIndex, String name, String contact) {
    final trip = StorageService.tripsBox.getAt(tripIndex) as Map;
    final members = List.from(trip['members'] ?? []);
    members.add({"name": name, "contact": contact});
    trip['members'] = members;
    StorageService.tripsBox.putAt(tripIndex, trip);
  }

  static Map<String, Map<String, String>> getMemberMap() {
    final trips = getTrips();
    Map<String, Map<String, String>> map = {};
    for (var t in trips) {
      for (var m in t['members'] as List) {
        map[m['name']] = {"name": m['name'], "contact": m['contact']};
      }
    }
    return map;
  }

  static List<String> getAllMembers() => getMemberMap().keys.toList();
}

/// ---------- EXPENSE CONTROLLER ----------
class ExpenseController {
  static List getExpenses() => StorageService.expensesBox.values.toList();

  static void addExpense(String title, double amount, String paidBy,
      List<String> splitBetween,
      {String category = "Misc"}) {
    StorageService.expensesBox.add({
      "title": title,
      "amount": amount,
      "paidBy": paidBy,
      "splitBetween": splitBetween,
      "category": category,
    });
  }

  static void deleteExpense(int index) =>
      StorageService.expensesBox.deleteAt(index);

  static Map<String, double> calculateBalances() {
    final expenses = getExpenses();
    Map<String, double> balances = {};
    for (var e in expenses) {
      double share = e['amount'] / (e['splitBetween'] as List).length;
      for (String member in e['splitBetween']) {
        balances[member] = (balances[member] ?? 0) - share;
      }
      balances[e['paidBy']] = (balances[e['paidBy']] ?? 0) + e['amount'];
    }
    return balances;
  }

  static Map<String, double> categoryTotals() {
    final expenses = getExpenses();
    Map<String, double> totals = {};
    for (var e in expenses) {
      String cat = e['category'] ?? "Misc";
      totals[cat] = (totals[cat] ?? 0) + (e['amount'] as double);
    }
    return totals;
  }
}

/// ---------- MAIN ----------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await StorageService.init();
  runApp(const MyApp());
}

/// ---------- APP ----------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trip Expense Splitter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        brightness: Brightness.dark,
        scaffoldBackgroundColor: null, // will override below with gradient
      ),
      home: const HomeScreen(),
    );
  }
}

/// Gradient background container with glass effect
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

/// Glass card style container used widely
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

/// ---------- HOME SCREEN ----------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final screens = [
    const TripScreen(),
    ExpenseScreen(),
    SummaryScreen(),
    DashboardScreen(),
    MembersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: screens[_index],
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.black.withOpacity(0.6),
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.card_travel), label: "Trips"),
            NavigationDestination(icon: Icon(Icons.money), label: "Expenses"),
            NavigationDestination(icon: Icon(Icons.balance), label: "Summary"),
            NavigationDestination(icon: Icon(Icons.dashboard), label: "Dashboard"),
            NavigationDestination(icon: Icon(Icons.group), label: "Members"),
          ],
        ),
      ),
    );
  }
}

/// ---------- TRIP SCREEN ----------
class TripScreen extends StatefulWidget {
  const TripScreen({super.key});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  final nameCtrl = TextEditingController();
  final destCtrl = TextEditingController();
  final memberNameCtrl = TextEditingController();
  final memberContactCtrl = TextEditingController();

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
          title: const Text("Trips"),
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
                title: Text(t["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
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
                        subtitle: Text(m['contact'], style: const TextStyle(color: Colors.white60)),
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
                              title: const Text("Add Member", style: TextStyle(color: Colors.white)),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    style: const TextStyle(color: Colors.white),
                                    controller: memberNameCtrl,
                                    decoration: const InputDecoration(
                                      labelText: "Name",
                                      labelStyle: TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                  TextField(
                                    style: const TextStyle(color: Colors.white),
                                    controller: memberContactCtrl,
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
                                    if (memberNameCtrl.text.isNotEmpty && memberContactCtrl.text.isNotEmpty) {
                                      TripController.addMember(i, memberNameCtrl.text, memberContactCtrl.text);
                                      memberNameCtrl.clear();
                                      memberContactCtrl.clear();
                                      setState(() {});
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text("Save"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.white70),
                        onPressed: () {
                          TripController.deleteTrip(i);
                          setState(() {});
                        },
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: Colors.black87,
                title: const Text("Add Trip", style: TextStyle(color: Colors.white)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Trip Name",
                        labelStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      controller: destCtrl,
                      decoration: const InputDecoration(
                        labelText: "Destination",
                        labelStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      if (nameCtrl.text.isNotEmpty && destCtrl.text.isNotEmpty) {
                        TripController.addTrip(nameCtrl.text, destCtrl.text);
                        nameCtrl.clear();
                        destCtrl.clear();
                        setState(() {});
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Save"),
                  ),
                ],
              ),
            );
          },
          backgroundColor: Colors.indigoAccent.shade400,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
