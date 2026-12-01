part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _key = GlobalKey<FormState>();
  var email = '', password = '';
  String? workspace, error;
  Future<void> _login() async {
    if (!_key.currentState!.validate()) return;
    final account = context.read<AccountModel>();
    setState(() => error = null);
    try {
      await account.signIn(
        email,
        password,
        (workspace ?? account.shelfHost).trim(),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    } on Exception {
      if (mounted) {
        setState(() => error = 'Could not save sign-in on this device');
      }
    }
  }

  String? _checkHost(String? input) {
    final text = input?.trim() ?? '';
    if (text.isEmpty || (kDebugMode && text == '10.0.2.2:3000')) return null;
    final uri = Uri.tryParse('https://$text');
    return uri != null &&
            uri.host.isNotEmpty &&
            uri.authority == text &&
            uri.userInfo.isEmpty
        ? null
        : 'Enter a hostname, without a path or scheme';
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reading Tracker')),
      body: SafeArea(
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Demo account: reader@example.org · readbooks'),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) => email = v,
                validator: (v) =>
                    (v ?? '').contains('@') ? null : 'Enter your email',
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (v) => password = v,
                validator: (v) => (v?.length ?? 0) < 8
                    ? 'Use at least eight characters'
                    : null,
              ),
              if (!Env.useFakes)
                TextFormField(
                  initialValue: account.shelfHost,
                  onChanged: (v) => workspace = v,
                  validator: _checkHost,
                  decoration: const InputDecoration(
                    labelText: 'Your shelf server (optional)',
                    helperText: 'HTTPS json-server host; leave blank for catalogue only.',
                  ),
                ),
              if (error != null) Text(error!),
              const SizedBox(height: 16),
              RequestButton(
                label: 'Sign in',
                busy: account.busy,
                onPressed: _login,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
