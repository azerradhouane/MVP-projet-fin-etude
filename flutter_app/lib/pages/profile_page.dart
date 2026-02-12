import 'package:auth_front/pages/incident_create_page.dart';
import 'package:auth_front/pages/incident_list_page.dart';
import 'package:auth_front/pages/login_page.dart';
import 'package:auth_front/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:auth_front/services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _autService=AuthService();
  Map<String,dynamic>? _profile;

  @override
  void initState(){
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async{
    final data=await _autService.getProfile();
    setState(() => _profile=data);
  }

  void _logout() async{
    await _autService.logout();
    if(!mounted) return;
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (_)=>const LoginPage()), 
      (_)=>false
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile"),),
      body: _profile==null
      ?const Center(child: CircularProgressIndicator())
      :Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Username: ${_profile!['username']}",
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8,),
                    Text("Full Name: ${_profile!['full_name'] ?? 'N/A'}"),
                    const SizedBox(height: 8,),
                    Text("Email: ${_profile!['email']}"),
                    const SizedBox(height: 8,),
                    Text("Role: ${_profile!['role']}")
                  ],
                ),
                ),
            ),
            const SizedBox(height: 30,),
            ElevatedButton.icon(onPressed: (){
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_)=>const IncidentCreatePage())
                ).then((value){
                  if(value==true){
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Incident created!"))
                    );
                  }
                });
            }, 
            label: const Text("Report Incident"),
            icon: const Icon(Icons.add),
            ),
            const SizedBox(height: 10,),
            ElevatedButton.icon(
              onPressed: (){
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_)=>const IncidentListPage())
                  );
              }, 
              label: Text("View My Incidents"),
              icon: const Icon(Icons.list),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
              ),
            const SizedBox(height: 10,),
            ElevatedButton(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFA3060B)
              ), 
              child: const Text("Logout")
              )
          ],
        ),
        )
    );
  }
  
  
}