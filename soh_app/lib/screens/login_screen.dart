import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.auth, super.key});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  Timer? _timer;
  bool _codeRequested = false;
  bool _busy = false;
  int _secondsRemaining = 0;
  int _resendIn = 0;
  String? _developmentCode;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (!RegExp(r'^\d{8}$').hasMatch(value?.trim() ?? '')) {
      return 'Бүртгэлтэй 8 оронтой утасны дугаараа оруулна уу.';
    }
    return null;
  }

  String? _validateCode(String? value) {
    if (!RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')) {
      return '6 оронтой баталгаажуулах код оруулна уу.';
    }
    return null;
  }

  Future<void> _requestCode() async {
    FocusScope.of(context).unfocus();
    if (_busy || (!_codeRequested && !_formKey.currentState!.validate()))
      return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final challenge = await widget.auth.requestOtp(_phoneController.text);
      if (!mounted) return;
      setState(() {
        _codeRequested = true;
        _developmentCode = challenge.developmentCode;
        _secondsRemaining = challenge.expiresIn;
        _resendIn = challenge.expiresIn < 61 ? challenge.expiresIn : 61;
        _codeController.clear();
      });
      _startCountdown();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Код авахад алдаа гарлаа. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyCode() async {
    FocusScope.of(context).unfocus();
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await widget.auth.verifyOtp(
        phone: _phoneController.text,
        code: _codeController.text,
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Нэвтрэх үед алдаа гарлаа. Дахин оролдоно уу.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _secondsRemaining = _secondsRemaining > 0 ? _secondsRemaining - 1 : 0;
        _resendIn = _resendIn > 0 ? _resendIn - 1 : 0;
      });
      if (_secondsRemaining == 0 && _resendIn == 0) timer.cancel();
    });
  }

  void _editPhone() {
    _timer?.cancel();
    setState(() {
      _codeRequested = false;
      _error = null;
      _developmentCode = null;
      _secondsRemaining = 0;
      _resendIn = 0;
      _codeController.clear();
    });
  }

  String _countdownLabel(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: LayoutBuilder(
          builder:
              (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 25, 24, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _brandHeader(),
                        const SizedBox(height: 38),
                        const Text(
                          'ТАНЫ СӨХ-ТЭЙ ХОЛБООТОЙ БҮХ МЭДЭЭЛЭЛ',
                          style: TextStyle(
                            color: Color(0xFF9BB8DC),
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.25,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Тавтай морил',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'СӨХ-д бүртгэлтэй утасны дугаараараа нэвтэрч, зарлал болон төлбөрийн мэдээллээ аваарай.',
                          style: TextStyle(
                            color: Color(0xFFBFCDDF),
                            fontSize: 13,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 27),
                        _loginCard(),
                        const SizedBox(height: 19),
                        const Text(
                          'Утасны дугаар тань бүртгэлгүй бол СӨХ-ийн удирдлагатай холбогдоно уу.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF9EADC1),
                            fontSize: 11,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _brandHeader() => Row(
    children: [
      Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: AppColors.brandBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.apartment_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      const SizedBox(width: 12),
      const Text(
        'СӨХ MANAGER',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    ],
  );

  Widget _loginCard() => Container(
    padding: const EdgeInsets.fromLTRB(20, 23, 20, 20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24101E32),
          blurRadius: 28,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _codeRequested
                ? 'Дугаар баталгаажуулах'
                : 'Утасны дугаараар нэвтрэх',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _codeRequested
                ? 'Бид ${_phoneController.text} дугаарт нэг удаагийн код илгээлээ.'
                : 'Таны бүртгэлтэй дугаар руу нэг удаагийн код илгээнэ.',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 21),
          if (!_codeRequested) ...[
            const _FieldLabel('Утасны дугаар'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 8,
              validator: _validatePhone,
              onFieldSubmitted: (_) => _requestCode(),
              decoration: const InputDecoration(
                hintText: '99112233',
                prefixIcon: Icon(Icons.phone_iphone_rounded, size: 19),
                prefixText: '+976  ',
                counterText: '',
              ),
            ),
          ] else ...[
            const _FieldLabel('6 оронтой код'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _codeController,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 6,
              validator: _validateCode,
              onFieldSubmitted: (_) => _verifyCode(),
              decoration: const InputDecoration(
                hintText: '••••••',
                prefixIcon: Icon(Icons.password_rounded, size: 19),
                counterText: '',
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  color: AppColors.muted,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  _secondsRemaining > 0
                      ? 'Код ${_countdownLabel(_secondsRemaining)} хүчинтэй'
                      : 'Кодын хугацаа дууссан. Шинэ код авна уу.',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
            if (_developmentCode != null) ...[
              const SizedBox(height: 13),
              _DevelopmentCode(code: _developmentCode!),
            ],
            const SizedBox(height: 5),
            Row(
              children: [
                TextButton(
                  onPressed: _busy ? null : _editPhone,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text(
                    'Дугаар солих',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _busy || _resendIn > 0 ? null : _requestCode,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text(
                    _resendIn > 0
                        ? 'Дахин код авах (${_resendIn}с)'
                        : 'Дахин код авах',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 9),
            _LoginError(message: _error!),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 49,
            child: FilledButton(
              onPressed:
                  _busy ? null : (_codeRequested ? _verifyCode : _requestCode),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF233F65),
                disabledBackgroundColor: const Color(0xFF8092AA),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child:
                  _busy
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _codeRequested ? 'Баталгаажуулах' : 'Код авах',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: Color(0xFF334155),
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _DevelopmentCode extends StatelessWidget {
  const _DevelopmentCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7E9),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFF3E1BD)),
    ),
    child: Row(
      children: [
        const Icon(Icons.science_outlined, color: AppColors.orange, size: 17),
        const SizedBox(width: 7),
        const Text(
          'Туршилтын код:',
          style: TextStyle(color: AppColors.ink, fontSize: 11),
        ),
        const SizedBox(width: 5),
        SelectableText(
          code,
          style: const TextStyle(
            color: AppColors.brandBlue,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1F1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFF4D1D3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: AppColors.red,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );
}
