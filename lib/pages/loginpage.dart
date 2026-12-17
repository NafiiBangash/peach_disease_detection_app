import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:peach_detect/pages/singup.dart';
import 'package:peach_detect/utils/app_color.dart';
import 'package:peach_detect/utils/size_config.dart';
import 'dashboard_screen.dart';
import '../database/db_helper.dart';


// Predefined users
const Map<String, String> registeredUsers = {
  'admin': '1234',
  'Asif': 'asif123',
  'Hamid': 'khan12',
};

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<Loginpage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  @override
  void initState() {
    super.initState();
  }

  Future<void> _login(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      String message;
      switch (e.code) {
        case 'user-not-found':
        case 'invalid-credential':
          message = 'Invalid email or password.';
          break;
        case 'wrong-password':
          message = 'Incorrect password.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        default:
          message = e.message ?? 'Login failed.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    MySize().init(context);
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        padding:  EdgeInsets.symmetric(horizontal: MySize.size20),
        child: Column(
          children: [
            SizedBox(height: MySize.size80),
            Text(
              'Peach Doctor',
              style: TextStyle(
                fontSize: MySize.size28,
                fontWeight: FontWeight.bold,
                color: primaryTextColor,
              ),
            ),
            SizedBox(height: MySize.size20),
            Image.asset(
              'assets/peach-logo.png', // Ensure this image is added in assets
              height: MySize.size300,
            ),
            const SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(MySize.size20),
              decoration: BoxDecoration(
                color: cardBackground,
                borderRadius: BorderRadius.circular(MySize.size20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      'Login',
                      style: TextStyle(
                        fontSize: MySize.size22,
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor
                      ),
                    ),
                  ),
                  SizedBox(height: MySize.size20),
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.email,color: iconColor,),
                      hintText: 'Email',
                      hintStyle: TextStyle(color: primaryTextColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  SizedBox(height: MySize.size20),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.lock,color: iconColor,),
                      hintText: 'Password',
                      hintStyle: TextStyle(color: primaryTextColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  SizedBox(height: MySize.size25),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonOrange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                    onPressed: (){
                      _login(context);
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: whiteColor
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: MySize.size20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have account? ",style: TextStyle(color: primaryTextColor),),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/signup');
                  },
                  child: const Text(
                    "Signup",
                    style: TextStyle(
                      color: buttonOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            ),
            SizedBox(height: MySize.size20),
          ],
        ),
      ),
    );
  }
}