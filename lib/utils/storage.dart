import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/models/chore.dart';

class Storage {
  static final Storage _instance = Storage._internal();
  factory Storage() => _instance;
  Storage._internal();

  late SharedPreferences _prefs;

  // ✅ global notifier: kapag may saveMembers/saveChores, tataas revision
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  void _bump() => revision.value++;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User authentication
  Future<bool> signUp(String email, String password) async {
    final users = getUsers();
    if (users.containsKey(email)) return false;

    final hash = sha256.convert(utf8.encode(password)).toString();
    users[email] = hash;
    await _saveUsers(users);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final users = getUsers();
    if (!users.containsKey(email)) return false;

    final hash = sha256.convert(utf8.encode(password)).toString();
    return users[email] == hash;
  }

  Map<String, String> getUsers() {
    final json = _prefs.getString('users') ?? '{}';
    final Map<String, dynamic> data = jsonDecode(json);
    return Map<String, String>.from(data);
  }

  Future<void> _saveUsers(Map<String, String> users) async {
    final json = jsonEncode(users);
    await _prefs.setString('users', json);
  }

  // Session management
  String? getCurrentUser() => _prefs.getString('currentUser');

  Future<void> setCurrentUser(String email) async {
    await _prefs.setString('currentUser', email);
  }

  Future<void> logout() async {
    await _prefs.remove('currentUser');
  }

  // Members
  List<Member> getMembers() {
    final json = _prefs.getString('members') ?? '[]';
    final List<dynamic> data = jsonDecode(json);
    return data.map((item) => Member.fromJson(item)).toList();
  }

  Future<void> saveMembers(List<Member> members) async {
    final json = jsonEncode(members.map((m) => m.toJson()).toList());
    await _prefs.setString('members', json);
    _bump(); // ✅ triggers UI refresh
  }

  // Chores
  List<Chore> getChores() {
    final json = _prefs.getString('chores') ?? '[]';
    final List<dynamic> data = jsonDecode(json);
    return data.map((item) => Chore.fromJson(item)).toList();
  }

  Future<void> saveChores(List<Chore> chores) async {
    final json = jsonEncode(chores.map((c) => c.toJson()).toList());
    await _prefs.setString('chores', json);
    _bump(); // ✅ triggers UI refresh
  }

  Future<void> clearAll() async {
    await _prefs.clear();
    _bump();
  }
}
