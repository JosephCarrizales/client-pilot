import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';

// Step 1 of the password reset flow — user types their email and we send them
// a reset link. Step 2 (actually entering the new password) happens on the
// web page that the emailed link opens, which Supabase/Firebase hosts for us.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {

  // This key connects to the Form widget below so I can call validate() on
  // every field at once when the button is pressed
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  // Flips to true once the link is sent. The build method checks this to decide
  // whether to show the email form or the "check your inbox" confirmation —
  // without it the user taps send and nothing visibly happens
  bool _emailSent = false;

  @override
  void dispose() {
    // Controllers hold onto memory outside the widget tree, so they have to be
    // disposed manually or the page leaks every time it's opened and closed
    _emailController.dispose();
    super.dispose();
  }

  // ── Send the reset link ───────────────────────────────────────────────────
  void _sendResetLink() {
    // validate() runs the email validator below. Bail out early if it fails so
    // we don't send a request with a bad address
    if (!_formKey.currentState!.validate()) return;

    // TODO: this is where the backend call goes once auth is set up.
    //   Supabase → await supabase.auth.resetPasswordForEmail(_emailController.text)
    //   Firebase → await FirebaseAuth.instance.sendPasswordResetEmail(email: ...)
    // Either service generates the token, sends the email, and hosts the page
    // where the user types their new password — none of that is built here.

    // Swap the form out for the confirmation screen
    setState(() => _emailSent = true);
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Back arrow comes free with the AppBar since this page was pushed on top
      // of the login page — tapping it returns to login
      appBar: AppBar(title: const Text('Reset Password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          // One page, two views — which one shows depends on whether we've sent yet
          child: _emailSent ? _buildConfirmation() : _buildForm(),
        ),
      ),
    );
  }

  // ── View 1: the email form ────────────────────────────────────────────────
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text('Forgot your password?',
            style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8.0),

          // Tells the user what's about to happen so the email isn't a surprise
          const Text(
            'Enter the email you signed up with and we\'ll send you a link to '
            'create a new password.',
            style: TextStyle(
              fontSize: 13.0,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32.0),

          TextFormField(
            controller: _emailController,
            // Shows the @ key on the keyboard instead of making them hunt for it
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              border: UnderlineInputBorder(),
              labelText: 'Email',
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Please enter your email';
              // Loose check for "something@something.something" — catches typos
              // without rejecting valid-but-unusual addresses
              if (!val.contains('@') || !val.contains('.')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 40.0),

          // Full-width green button styled by the theme in main.dart
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sendResetLink,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14.0),
                child: Text('Send Reset Link'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── View 2: the confirmation ──────────────────────────────────────────────
  Widget _buildConfirmation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        // Green circle with a mail icon — a visual cue that it worked
        Container(
          width: 72.0,
          height: 72.0,
          decoration: BoxDecoration(
            // withValues keeps the green but drops it to 12% opacity so it
            // reads as a soft tinted background instead of a solid blob
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 32.0,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 24.0),

        const Text('Check your email',
          style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8.0),

        // Echoing the address back catches typos — if they see the wrong email
        // here they know why the link never arrived
        Text(
          'If an account exists for ${_emailController.text.trim()}, '
          'a reset link is on its way.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.0,
            color: AppColors.muted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8.0),

        // Deliberately vague about whether the account exists. Saying "no account
        // found" would let anyone check which emails are registered here
        const Text('The link expires in 1 hour.',
          style: TextStyle(fontSize: 12.0, color: AppColors.muted),
        ),
        const SizedBox(height: 40.0),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            // pop() closes this page and returns to login, which is still
            // sitting underneath on the navigation stack
            onPressed: () => Navigator.pop(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14.0),
              child: Text('Back to Login'),
            ),
          ),
        ),
        const SizedBox(height: 8.0),

        // Flipping _emailSent back to false rebuilds the form with their email
        // still in the controller, so they can fix a typo or just resend
        TextButton(
          onPressed: () => setState(() => _emailSent = false),
          style: TextButton.styleFrom(foregroundColor: AppColors.muted),
          child: const Text('Didn\'t get it? Try a different email'),
        ),
      ],
    );
  }
}
