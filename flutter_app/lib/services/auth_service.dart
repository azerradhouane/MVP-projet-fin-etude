import 'dart:convert';
import 'package:http/http.dart' as http ;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
// For Physical Android/iOS Device (USB or same WiFi):
//static const _baseUrl="http://192.168.100.3:8000/auth"; 

// For Android Emulator on PC:
//static const _baseUrl = "http://10.0.2.2:8000/auth";

// For Chrome/Web:
static const _baseUrl = "http://localhost:8000/auth";
  final _storage=const FlutterSecureStorage();

  Future<bool> register({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required String role,
  })async{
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
  }

  Future<bool> login(String username,String password) async{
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
  }

  Future<void> logout() async{
    final token=await _storage.read(key: "token");
    if(token!=null){
      await http.post(
        Uri.parse("$_baseUrl/logout"),
        headers: {
          "Authorization": "Bearer $token",
        }
      );
    }
    await _storage.delete(key: "token");
  }

  Future<Map<String,dynamic>?> getProfile() async{
    final token=await _storage.read(key: "token");
    if(token==null) return null;
    final response=await http.get(
      Uri.parse("$_baseUrl/profile"),
      headers: {
        "Authorization": "Bearer $token"
      }
    );
    if(response.statusCode==200) return jsonDecode(response.body);
    return null;
  }
}