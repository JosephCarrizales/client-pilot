import 'package:client_pilot/pages/forgot_password_page.dart';
import 'package:client_pilot/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar with no title gives us the back arrow to return to LandingPage —
      // that's intentional so the user can switch to Sign Up if they landed here by mistake.
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    border: UnderlineInputBorder(),
                    labelText: 'Email',
                  ),
                ),
                const SizedBox(height: 20.0),
                TextFormField(
                  decoration: const InputDecoration(
                    border: UnderlineInputBorder(),
                    labelText: 'Password',
                  ),
                ),

                // Sits right under the password field where users look for it.
                // Align pushes it to the right edge instead of centering it
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // Plain push here, not pushAndRemoveUntil — I want login to
                      // stay on the stack so the back arrow returns here
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                    ),
                    child: const Text('Forgot Password?',
                      style: TextStyle(fontSize: 13.0),
                    ),
                  ),
                ),
                const SizedBox(height: 30.0),
                ElevatedButton(
                  onPressed: () {
                    // pushAndRemoveUntil clears the entire navigation stack — LandingPage
                    // and LoginPage are both removed. HomePage becomes the only screen.
                    // This is why there's no back arrow once you're inside the app.
                    // The only way back to login is through Log Out in Settings.
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false, // false = remove every route below
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.0),
                    child: Text('Login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
