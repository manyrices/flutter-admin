import 'dart:async';

import 'package:admin/config/store.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class Sign extends StatelessWidget {
  const Sign({super.key});
  @override
  Widget build(BuildContext context) {
    return ShadButton(
      child: Text('点我登录'),
      onPressed: () => showSignDialog(context),
    );
  }
}

/// 弹出登录框：Sign 按钮点击、UserPage 未登录自动弹出，都走这里
Future<void> showSignDialog(BuildContext context) {
  return showShadDialog(
    context: context,
    builder: ((context) => ShadDialog(child: SignDialog())),
  );
}

class SignDialog extends StatelessWidget {
  const SignDialog({super.key});
  @override
  Widget build(BuildContext context) {
    // 内容区必须有确定高度：dialog 默认 scrollable: true，给的是无界高度，
    // 不定死高度的话 expandContent 的 Expanded 会拿到 unbounded 约束
    return ShadTabs<String>(
        value: 'phone',
        tabs: [
          ShadTab(
            value: 'phone',
            content: LoginForm(),
            // expandContent: true,
            child: Text('手机号登录'),
          ),
          ShadTab(
            value: 'qrcode',
            content: QRcode(),
            // expandContent: true,
            child: Text('扫码登录'),
          ),
        ],
      );
  }
}

class QRcode extends StatefulWidget {
  const QRcode({super.key});
  @override
  State<QRcode> createState() {
    return _QRcodeState();
  }
}

class _QRcodeState extends State<QRcode> {
  static const double _size = 250;
  static const Duration _timeoutDuration = Duration(seconds: 10);
  final _timeout = ValueNotifier(false);
  Timer? _timer;
  String _qrData = 'This QR code has an embedded image as well';

  void _timing() {
    _timer?.cancel();
    _timeout.value = false;
    _timer = Timer(_timeoutDuration, () {
      _timeout.value = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _timing();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timeout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          _timing();
          setState(() {
            _qrData = '新内容 ${DateTime.now().millisecondsSinceEpoch}';
          });
        },
        child: ValueListenableBuilder(
          valueListenable: _timeout,
          builder: (context, value, qrChild) {
            return Container(
              color: Colors.white,
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  Stack(
                    children: [
                      QrImageView(
                        data: _qrData,
                        version: QrVersions.auto,
                        size: _size,
                        gapless: false,
                        embeddedImage: AssetImage('assets/logo.png'),
                        embeddedImageStyle: QrEmbeddedImageStyle(
                          size: Size(40, 40),
                        ),
                      ),
                      if (_timeout.value) ...[
                        Positioned.fill(
                          child: ColoredBox(
                            color: Colors.black.withValues(alpha: 0.45),
                          ),
                        ),
                        const Positioned.fill(
                          child: Icon(
                            LucideIcons.rotateCw,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(value ? '二维码已过期' : '手机扫一扫'),
                  SizedBox(height: 10),
                  Text(
                    value ? '点击二维码刷新' : '即可登录 / 注册',
                    style: TextStyle(color: value ? Colors.redAccent : null),
                  ),
                ],
              ),
            );
          },
        ),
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
        // mainAxisAlignment: .center,
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 20),
            height: 100,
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
          ShadSwitchFormField(
            id: 'isLogin',
            initialValue: isLogin.value,
            inputLabel: Text('游客模式'),
            onChanged: (v) {
              setState(() {
                isLogin.value = v;
                if (v == true) Navigator.pop(context);
              });

            },
            // validator: (v) {
            //   if (!v) {
            //     return 'You must accept the terms and conditions';
            //   }
            //   return null;
            // },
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
                // 异步回调里要用 navigator，先在同步阶段捕获好
                final navigator = Navigator.of(context);
                Future.delayed(Duration(milliseconds: 2000), () {
                  if (!mounted) return;
                  setState(() {
                    _loading = false;
                  });
                  // 模拟登录成功；接真实接口后在成功回调里做同样两步即可：
                  isLogin.value = true;
                  // 关掉登录框（dialog 挂在 root navigator 上，
                  // LoginForm 的 context 最近的 Navigator 就是它）
                  navigator.pop();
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
