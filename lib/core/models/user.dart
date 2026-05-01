import 'package:flutter/foundation.dart';

enum Rank { KING, QUEEN, ROOK, KNIGHT, BISHOP,  PAWN_SIPAHI }
enum Bty { P, Q, R, H, OC }
enum AccountStatus { PENDING_VERIFICATION, ACTIVE, INACTIVE }

@immutable
class UserInfo {
  final int id;
  final String name;
  final String email;
  final String armyId;
  final AccountStatus accountStatus;
  final Rank rank;
  final Bty bty;

  const UserInfo({
    required this.id,
    required this.name,
    required this.email,
    required this.armyId,
    required this.accountStatus,
    required this.rank,
    required this.bty,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      armyId: json['armyId'],
      accountStatus: AccountStatus.values.firstWhere(
              (e) => e.name == json['accountStatus'],
          orElse: () => AccountStatus.PENDING_VERIFICATION),
      rank: Rank.values.firstWhere(
              (e) => e.name == json['rank'],
          orElse: () => Rank.PAWN_SIPAHI),
      bty: Bty.values.firstWhere(
              (e) => e.name == json['bty'],
          orElse: () => Bty.P),
    );
  }
}