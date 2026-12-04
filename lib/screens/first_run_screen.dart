import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../widgets/common.dart';

/// One-time setup shown ONLY on a fresh install, before Microsoft
/// sign-in. Collects the university email, the portal password, and an
/// optional one-time password (OTP) when the portal requires one. The
/// email and password are sent to the server once; only a scrypt hash of
/// the password is stored. The OTP is never persisted.
///
/// After a successful registration (or by choosing "Skip for now") the
/// app proceeds to the normal Microsoft sign-in. Completing the setup
/// marks the install as registered; the screen never appears again for
/// this install (and never for existing users after the update).
class FirstRunScreen extends StatefulWidget {
  /// Called with (email, password, otp) when the user submits. Should
  /// throw with a user-friendly message on failure; the screen stays open
  /// and shows it. On success the parent swaps this screen out. `otp` is
  /// empty when the portal did not ask for a one-time password.
  final Future<void> Function(String email, String password, String otp)
      onSubmit;
  /// "Skip for now": proceed to sign-in without registering. The gate
  /// reappears on the next cold start (nothing is persisted).
  final VoidCallback onSkip;

  const FirstRunScreen({super.key, required this.onSubmit, required this.onSkip});

  @override
  State<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends State<FirstRunScreen> {
  String email = '';
  String password = '';
  String confirm = '';
  String otp = '';
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  bool get _emailOk => email.trim().toLowerCase().endsWith('@ucp.edu.pk');
  bool get _passwordOk => password.length >= 8 && password == confirm;
  bool get _ok => _emailOk && _passwordOk && !_submitting;

  Future<void> _submit() async {
    if (!_ok) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit(
          email.trim().toLowerCase(), password, otp.trim());
      // On success the parent swaps this screen out.
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      setState(() {
        _submitting = false;
        _error = msg.isEmpty
            ? 'Could not create your registration. Please try again.'
            : msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.colorsOf(context);
    final hero = AppScope.paletteOf(context).heroAsset;
    return SingleChildScrollView(
      primary: false,
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.26,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(hero,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0.5, -0.4)),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.teal.withValues(alpha: 0.1),
                          Colors.transparent,
                          c.teal,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  top: 44,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/logo/ucp_logo.png',
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            transform: Matrix4.translationValues(0, -24, 0),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            decoration: BoxDecoration(
              color: c.cream2,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FIRST-TIME SETUP',
                    style: body(c,
                        size: 12,
                        weight: FontWeight.w700,
                        color: c.teal)),
                const SizedBox(height: 6),
                Text('Welcome to UCP.', style: display(c, size: 32)),
                const SizedBox(height: 8),
                Text(
                  'One quick step before sign-in: register this install with '
                  'your university email and portal password.',
                  style: body(c, size: 14, color: c.tealInk.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 16),
                Text('UNIVERSITY EMAIL',
                    style: body(c,
                        size: 12,
                        weight: FontWeight.w600,
                        color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 6),
                TextField(
                  onChanged: (v) => setState(() => email = v),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'you@ucp.edu.pk',
                    filled: true,
                    fillColor: c.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.teal, width: 2),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 12),
                Text('ENTER THE PORTAL PASSWORD',
                    style: body(c,
                        size: 12,
                        weight: FontWeight.w600,
                        color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 6),
                TextField(
                  onChanged: (v) => setState(() => password = v),
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'Enter your portal password',
                    filled: true,
                    fillColor: c.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.teal, width: 2),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(_obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => confirm = v),
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'Confirm portal password',
                    filled: true,
                    fillColor: c.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.teal, width: 2),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                if (confirm.isNotEmpty && password != confirm) ...[
                  const SizedBox(height: 8),
                  Text('Passwords do not match.',
                      style: body(c,
                          size: 12,
                          weight: FontWeight.w600,
                          color: c.clay)),
                ],
                const SizedBox(height: 12),
                Text('ONE-TIME PASSWORD (OTP) — OPTIONAL',
                    style: body(c,
                        size: 12,
                        weight: FontWeight.w600,
                        color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 6),
                TextField(
                  onChanged: (v) => setState(() => otp = v),
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'Enter the code if your portal asks for one',
                    helperText: 'Leave blank if your portal does not send a code.',
                    filled: true,
                    fillColor: c.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.dustSoft, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.teal, width: 2),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.clay.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _error!,
                      style: body(c,
                          size: 13,
                          weight: FontWeight.w600,
                          color: c.clay),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ClayButton(
                  label: _submitting ? 'Creating…' : 'Create account & continue',
                  colors: c,
                  onPressed: _ok ? _submit : null,
                ),
                const SizedBox(height: 10),
                Center(
                  child: GestureDetector(
                    onTap: _submitting ? null : widget.onSkip,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                      child: Text(
                        'Skip for now',
                        style: body(c,
                            size: 13,
                            weight: FontWeight.w600,
                            color: c.tealInk.withValues(alpha: 0.6)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'One-time step. Stored on the UCP server as a secure hash — '
                  'never as plain text.',
                  textAlign: TextAlign.center,
                  style: body(c,
                      size: 11, color: c.tealInk.withValues(alpha: 0.45)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
