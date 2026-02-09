import 'dart:convert';
import 'package:http/http.dart' as http ;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
// For Physical Android/iOS Device (USB or same WiFi):
//static const _baseUrl="http://192.168.100.3:8001/auth"; 

// For Android Emulator on PC:
//static const _baseUrl = "http://10.0.2.2:8001/auth";

// For Chrome/Web:
static const _baseUrl = "http://localhost:8001/auth";
  final _storage=const FlutterSecureStorage();

  Future<bool> register({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required String role,
  })async{
    try {
      final response=await http.post(
        Uri.parse("$_baseUrl/register"),
        headers:{
          "content-Type":"application/json"
        },
        body: jsonEncode({
          "username":username,
          "full_name":fullName,
          "email":email,
          "role":role,
          "password":password,
          
        })
      );
      return response.statusCode==200||response.statusCode==201;
    } catch (e) {
      print("Register error: $e");
      return false;
    }
  }

  Future<bool> login(String username,String password) async{
    try {
      final response =await http.post(
        Uri.parse("$_baseUrl/token"),
        headers: {
          "Content-Type":"application/x-www-form-urlencoded"
        },
        body: {
          "username":username,
          "password":password
        }
      );
      if(response.statusCode==200){
        final data=jsonDecode(response.body);
        await _storage.write(key: "token", value: data["access_token"]);
        return true;
      }
      return false;
    } catch (e) {
      print("Register error: $e");
      return false;
    }
  }

  Future<void> logout() async{
    final token=await _storage.read(key: "token");
    try {
      if(token!=null){
        await http.post(
          Uri.parse("$_baseUrl/logout"),
          headers: {
            "Authorization": "Bearer $token",
          }
        );
      }
    } catch (e) {
      print("Logout error: $e");
    }
    await _storage.delete(key: "token");
  }

  Future<Map<String,dynamic>?> getProfile() async{
    final token=await _storage.read(key: "token");
    if(token==null) return null;
    try {
      final response=await http.get(
        Uri.parse("$_baseUrl/profile"),
        headers: {
          "Authorization": "Bearer $token"
        }
      );
      if(response.statusCode==200) return jsonDecode(response.body);
      return null;
    } catch (e) {
     print("Get profile error: $e");
     return null;
    }
  }

  Future<String?> getToken()async{
    return await _storage.read(key: "token");
  }
}