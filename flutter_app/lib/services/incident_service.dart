import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';


class IncidentService {
  // For Physical Android/iOS Device (USB or same WiFi):
  //static const _baseUrl="http://192.168.100.3:8000/incidents"; 

  // For Android Emulator on PC:
  //static const _baseUrl = "http://10.0.2.2:8000/incidents";

  // For Chrome/Web:
  static const _baseUrl = "http://localhost:8000/incidents";
  
  final _storage=const FlutterSecureStorage();

  Future<bool> createIncident({required String description, dynamic image, String? imageName})async{
    final token=await _storage.read(key: "token");
    if(token==null){
      print("No Token Found!");
      return false;
    }
    try {
      var request=http.MultipartRequest(
        'POST',
        Uri.parse("$_baseUrl/create")
        );
        request.headers['Authorization']='Bearer $token';

        request.fields['description']=description;

        if(image!=null){
          if (kIsWeb) {
            if (image is Uint8List && imageName!=null) {
              request.files.add(
                http.MultipartFile.fromBytes(
                  'image', 
                  image,
                  filename: imageName,
                  contentType: MediaType('image', 'jpeg')
                  )
              );
            }
          }
          else{
            if (image is File) {
              request.files.add(
              await http.MultipartFile.fromPath('image', image.path)
            );
            }
          }
          
        }
        final response=await request.send();
        return response.statusCode==201;
    } catch (e) {
      print("Create incident error: $e");
      return false;
    }
  }

  Future<List<Map<String,dynamic>>> getIncidents() async{
    final token=await _storage.read(key: "token");
    if(token==null) return [];
    try {
      final response=await http.get(
        Uri.parse("$_baseUrl/list"),
        headers: {'Authorization':'Bearer $token'}
      );

      if(response.statusCode==200){
        return List<Map<String,dynamic>>.from(jsonDecode(response.body));
      }
      return[];
    } catch (e) {
      print("Get incidents error $e");
      return [];
    }
  }
}