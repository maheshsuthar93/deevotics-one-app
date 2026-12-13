import 'package:deevotics_one/gen/assets.gen.dart';
import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/login/presentation/viewmodels/login_view_model.dart';
import 'package:deevotics_one/features/login/presentation/widgets/login_left.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginPage extends BaseStatefulScreen {
  const LoginPage({super.key, this.platform = false});
  final bool platform;

  @override
  BaseState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends BaseState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _viewModel = sl<LoginViewModel>();

  bool _isSmallScreen = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    _isSmallScreen =
        screenType == ScreenType.mobile || screenType == ScreenType.tablet;
    final page = switch (screenType) {
      ScreenType.mobile || ScreenType.tablet => _mobile(),
      ScreenType.desktop => _desktop(),
    };
    return ChangeNotifierProvider.value(value: _viewModel, child: page);
  }

  Widget _mobile() => Scaffold(
    backgroundColor: AppColors.surface,
    body: SafeArea(child: _right()),
  );

  Widget _desktop() {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Row(
        children: [
          SizedBox(width: width * .4, child: _left()),
          SizedBox(width: width * .6, child: _right()),
        ],
      ),
    );
  }

  Widget _left() => const LoginLeftPanel();

  Widget _right() => Consumer<LoginViewModel>(
    builder: (context, vm, _) => ColoredBox(
      color: AppColors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final form = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Assets.images.logoLogin.image(
                  width: _isSmallScreen ? 220 : 250,
                  semanticLabel: '${AppBrand.product} ${AppBrand.endorsement}',
                ),
                const SizedBox(height: 24),
                Text(
                  widget.platform ? 'Super Admin Login' : 'Welcome back!',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.headlineSmall
                      .responsive(context)
                      .bold
                      .copyWith(color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sign in to your account to continue.',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.bodyMedium
                      .responsive(context)
                      .regular
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormFieldWidget(
                        controller: _emailController,
                        labelText: 'Email Address',
                        hintText: 'Enter your email address',
                        keyboardType: TextInputType.emailAddress,
                        isRequired: true,
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) return 'Email is required';
                          final separator = email.indexOf('@');
                          if (separator <= 0 ||
                              separator == email.length - 1 ||
                              !email.substring(separator + 1).contains('.')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormFieldWidget(
                        controller: _passwordController,
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        obscureText: true,
                        isRequired: true,
                        validator: (value) => value == null || value.isEmpty
                            ? 'Password is required'
                            : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (vm.error != null) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            vm.error!,
                            style: AppTextStyle.bodySmall
                                .responsive(context)
                                .regular
                                .copyWith(color: AppColors.errorColor),
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.maxFinite,
                        child: ButtonWidget.primary(
                          label: vm.isLoading ? 'Signing in...' : 'Login',
                          icon: vm.isLoading ? null : Icons.arrow_forward,
                          onPressed: vm.isLoading ? null : _submit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: _isSmallScreen ? 24 : 32),
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: form,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Text(
                    AppBrand.copyright,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.labelMedium
                        .responsive(context)
                        .regular
                        .copyWith(color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final signedIn = await _viewModel.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      platform: widget.platform,
    );
    if (signedIn && mounted) {
      router.go(widget.platform ? '/platform/dashboard' : '/dashboard');
    }
  }
}
