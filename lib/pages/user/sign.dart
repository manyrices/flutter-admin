import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class Sign extends StatelessWidget {
  const Sign({super.key});
  @override
  Widget build(BuildContext context) {
    return SignDialog();
  }
}

class SignDialog extends StatelessWidget {
  const SignDialog({super.key});
  @override
  Widget build(BuildContext context) {
    return ShadTabs<String>(
      value: 'phone',
      tabs: [
        ShadTab(value: 'phone', content: LoginForm(), child: Text('手机号登录')),
        ShadTab(value: 'edcode', child: Text('扫码登录')),
      ],
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final formKey = GlobalKey<ShadFormState>();
  bool _loading = false;
  bool _isCounting = false;
  int _count = 60;
  Timer? _timer;
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadForm(
      key: formKey,
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 20),
            height: 120,
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Image.asset('assets/logo.png'),
                SizedBox(width: 12),
                Text('Flutter Center', style: TextStyle(fontSize: 30)),
              ],
            ),
          ),
          ShadInputFormField(
            id: 'phoneNumber',
            label: const Text('手机号码'),
            placeholder: const Text('请输入手机号'),
            validator: (v) {
              final value = v.trim();
              final reg = RegExp(r'^1[3-9]\d{9}$');
              if (reg.hasMatch(value)) {
                return null;
              }
              return '请输入正确的手机号';
            },
          ),
          const SizedBox(height: 16),
          ShadInputFormField(
            trailing: SizedBox(
              height: 22,
              child: ShadButton.ghost(
                enabled: !_isCounting,
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  _isCounting ? '${_count}s' : '获取验证码',
                  style: TextStyle(fontSize: 13),
                ),
                onPressed: () {
                  final formState = formKey.currentState;
                  final phoneState = formState?.fields['phoneNumber'];
                  if (phoneState == null) return;
                  if (phoneState.validate()) {
                    // 校验通过，调用发送验证码接口
                    setState(() {
                      _isCounting = true;
                      _count = 60;
                    });
                    _timer = Timer.periodic(const Duration(seconds: 1), (
                      timer,
                    ) {
                      setState(() {
                        _count--;
                        if (_count <= 0) {
                          _isCounting = false;
                          timer.cancel();
                        }
                      });
                    });
                  }
                },
              ),
            ),
            id: 'code',
            label: const Text('验证码'),
            placeholder: const Text('短信验证码'),
            validator: (v) {
              final value = v.trim();
              final reg = RegExp(r'^\d{6}$');
              if (reg.hasMatch(value)) {
                return null;
              }
              return '请输入正确的验证码';
            },
          ),
          const SizedBox(height: 26),
          ShadCheckboxFormField(
            id: 'terms',
            initialValue: false,
            inputLabel: RichText(
              text: TextSpan(
                children: [
                  const TextSpan(text: "我已阅读并同意《"),
                  TextSpan(
                    text: "用户协议",
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()..onTap = () => {},
                  ),
                  const TextSpan(text: "》和《"),
                  TextSpan(
                    text: "隐私政策",
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()..onTap = () => {},
                  ),
                  const TextSpan(text: "》"),
                ],
              ),
            ),
            validator: (v) {
              if (!v) {
                return 'You must accept the terms and conditions';
              }
              return null;
            },
          ),
          const SizedBox(height: 26),
          ShadButton(
            size: ShadButtonSize.lg,
            width: double.infinity,
            onPressed: () {
              if (formKey.currentState!.saveAndValidate()) {
                setState(() {
                  _loading = true;
                });
                final value = formKey.currentState!.value;
                print(value);
                Future.delayed(Duration(milliseconds: 2000), () {
                  setState(() {
                    _loading = false;
                  });
                });
              }
            },
            leading: SizedBox.square(
              dimension: 16,
              child: _loading
                  ? CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ShadTheme.of(context)
                          .colorScheme
                          .primaryForeground,
                    )
                  : Icon(LucideIcons.send),
            ),
            child: Text(_loading ? 'Please wait' : ' 登 录'),
          ),
        ],
      ),
    );
  }
}