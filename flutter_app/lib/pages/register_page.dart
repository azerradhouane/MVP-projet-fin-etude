import 'package:flutter/material.dart';
import 'package:auth_front/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _authService=AuthService();

  final _usernameController=TextEditingController();
  final _passwordController=TextEditingController();
  final _emailController=TextEditingController();
  final _fullNameController=TextEditingController();

  String _role="agent";
  bool _loading=false;

  void _register() async{
    if(_usernameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all requeired fields'))
      );
      return;
    }
    setState(()=>_loading=true);

    final success=await _authService.register(
      username: _usernameController.text, 
      fullName: _fullNameController.text, 
      email: _emailController.text, 
      password: _passwordController.text, 
      role: _role
      );

    setState(() =>_loading=false);
    if(success){
      if(!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!"))
      );
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration failed!"))
      );
    }
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: "Username *"),
            ),
            const SizedBox(height: 12,),
            TextField(
              controller: _fullNameController,
              decoration: const InputDecoration(labelText: "Full Name"),
            ),
            const SizedBox(height: 12,),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email *"),
            ),
            const SizedBox(height: 12,),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password *"),
            ),
            const SizedBox(height: 12,),
            DropdownButtonFormField<String>(
              initialValue:_role,
              items: const[
                DropdownMenuItem(value:"agent",child: Text("Agent")),
                DropdownMenuItem(value:"moderator",child: Text("Moderator"))
              ],
              onChanged: (value) {
                setState(()=>_role=value!);
              },
              decoration: const InputDecoration(labelText: "Role"),
            ),
            const SizedBox(height: 20,),
            _loading
            ?const CircularProgressIndicator()
            :ElevatedButton(
              onPressed: _register, 
              child: const Text("Register")
              )

          ],
        ), 
        ),
    );
  }
}