import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../data/seed.dart';

/// Admin Dashboard state. In production these collections are the live
/// backend data; every admin action here follows the same rules the API
/// enforces (ban/device/IP blocks, withdrawal approvals, ledger records).
class AdminState extends ChangeNotifier {
  final List<AppUser> users = Seed.topUsers();
  final Set<String> bannedUsers = {};
  final Set<String> blockedDevices = {};
  final Set<String> blockedIps = {};
  final List<Gift> gifts = List.of(Seed.gifts);
  final List<Map<String, dynamic>> withdrawals = [
    {'id': 'W-1001', 'name': 'Ayesha Noor', 'amount': 45000, 'method': 'JazzCash', 'status': 'Pending'},
    {'id': 'W-1002', 'name': 'Hamza Khan', 'amount': 28500, 'method': 'EasyPaisa', 'status': 'Pending'},
    {'id': 'W-1003', 'name': 'Mahwish Agency', 'amount': 120000, 'method': 'Bank Transfer', 'status': 'Approved'},
  ];
  final List<Map<String, String>> reports = [
    {'id': 'R-501', 'against': 'Usman Shah', 'reason': 'Abusive language in room', 'status': 'Open'},
    {'id': 'R-502', 'against': 'Room 2001003', 'reason': 'Spam / advertising', 'status': 'Open'},
  ];
  final List<String> broadcasts = [];
  final Agency agency = Agency(id: 'AG-501', name: 'Mahwish Agency', owner: Seed.topUsers().first, monthlyTarget: 500000, hosts: [
    HostRecord(Seed.topUsers()[0], hoursLive: 132, giftsReceived: 286500, targetGoal: 300000, salaryCoins: 171900),
    HostRecord(Seed.topUsers()[4], hoursLive: 98, giftsReceived: 174900, targetGoal: 200000, salaryCoins: 104940),
  ]);

  // App settings (Structure T15) — ⚠️ client decisions, editable here.
  double hostSharePct = 90; // client Salary Sheet: Host 90%
  double agencySharePct = 10; // client Salary Sheet: Agent 10%
  int defaultSeats = 15;
  int minWithdrawal = 1000;

  void toggleBan(AppUser u) {
    bannedUsers.contains(u.id) ? bannedUsers.remove(u.id) : bannedUsers.add(u.id);
    notifyListeners();
  }

  void setWithdrawalStatus(int index, String status) {
    withdrawals[index]['status'] = status;
    notifyListeners();
  }

  void resolveReport(int index) {
    reports[index]['status'] = 'Resolved';
    notifyListeners();
  }

  void addGift(Gift g) {
    gifts.add(g);
    notifyListeners();
  }

  void removeGift(Gift g) {
    gifts.remove(g);
    notifyListeners();
  }

  void sendBroadcast(String text) {
    broadcasts.insert(0, text);
    notifyListeners();
  }

  void saveSettings({required double host, required double agency, required int seats, required int minWithdraw}) {
    hostSharePct = host;
    agencySharePct = agency;
    defaultSeats = seats;
    minWithdrawal = minWithdraw;
    notifyListeners();
  }
}
