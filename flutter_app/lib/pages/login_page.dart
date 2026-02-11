import 'package:auth_front/pages/profile_page.dart';
import 'package:auth_front/pages/register_page.dart';
import 'package:flutter/material.dart';
import 'package:auth_front/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController=TextEditingController();
  final _passwordController=TextEditingController();
  final _autService=AuthService();
  bool _loading=false;

  void _login() async{
    if(_usernameController.text.isEmpty||_passwordController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all the fields")),
      );
      return;
    }

    setState(() => _loading=true);

    final success=await _autService.login(_usernameController.text,_passwordController.text);

    setState(() => _loading=false);

    if(success){
      if(!mounted) return;
      Navigator.pushReplacement(context,MaterialPageRoute(builder: (_)=> const ProfilePage()));
    }else{
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login failed")));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login"),),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child:Column(
          children: [
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: "Username"),
          ),
          const SizedBox(height: 12,),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: "Password"),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          _loading?const CircularProgressIndicator():ElevatedButton(onPressed: _login, child: const Text("Login")),
          const SizedBox(height: 20),
          TextButton(onPressed: (){
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (_)=>const RegisterPage()));
          }, 
          child: const Text("Create an account")
          )
          ],
          )
        ),
    );
  }
}