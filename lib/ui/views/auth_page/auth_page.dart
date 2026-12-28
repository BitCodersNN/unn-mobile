// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/viewmodels/auth_page/auth_page_view_model.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/content_column.dart';
import 'package:unn_mobile/ui/views/auth_page/widgets/auth_error_text.dart';
import 'package:unn_mobile/ui/views/auth_page/widgets/auth_text_field.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/widgets/dialogs/analytics_confirm_dialog.dart';
import 'package:unn_mobile/ui/widgets/dialogs/changelog_dialog.dart';
import 'package:unn_mobile/ui/widgets/menu_button.dart';
import 'package:unn_mobile/ui/widgets/wide_button.dart';

enum _InputType { login, password }

class AuthPage extends StatefulWidget {
  final AuthPageViewModel Function() createModel;
  final AppOpenTracker appOpenTracker;

  const AuthPage({
    required this.createModel,
    required this.appOpenTracker,
    super.key,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const String _title = 'Авторизация';
  static const String _buttonText = 'Войти';
  static const String _logoAssetPath = 'assets/images/auth-logo.svg';
  static const double _logoAspectRatio = 338 / 178;
  static const double _maxLogoHeight = 178;
  static const double _titleFontSize = 25;
  static const double _titleHeightFactor = 1.2;
  static const double _titleTopPadding = 32;
  static const double _logoTopPadding = 32;
  static const double _titleBlockHeight =
      _titleTopPadding + _titleFontSize * _titleHeightFactor + _logoTopPadding;
  static const double _minCardHeight = 360;
  static const double _cardTopRadius = 50;
  static const double _cardTopPadding = 20;
  static const double _cardBottomPadding = 20;
  static const double _cardHorizontalPadding = 20;
  static const double _errorToFieldPadding = 27;
  static const double _buttonTopPadding = 56;
  static const Duration _scrollDuration = Duration(milliseconds: 250);
  static const Duration _resizeDuration = Duration(milliseconds: 250);
  static const Curve _scrollCurve = Curves.easeOutCubic;
  static const Curve _resizeCurve = Curves.easeOutCubic;

  final _loginTextController = TextEditingController();
  final _passwordTextController = TextEditingController();
  final _loginFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _formScrollController = ScrollController();

  bool _hasSubmittedOnce = false;

  @override
  void initState() {
    super.initState();

    _loginTextController.addListener(_handleInputChanged);
    _passwordTextController.addListener(_handleInputChanged);
    _loginFocusNode.addListener(_handleFocusChanged);
    _passwordFocusNode.addListener(_handleFocusChanged);

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _showFirstTimeOpenDialogs(),
    );
  }

  @override
  void dispose() {
    _loginTextController
      ..removeListener(_handleInputChanged)
      ..dispose();
    _passwordTextController
      ..removeListener(_handleInputChanged)
      ..dispose();
    _loginFocusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    _passwordFocusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    _formScrollController.dispose();
    super.dispose();
  }

  void _handleInputChanged() => setState(() {});

  void _handleFocusChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealFocusedField());
  }

  bool _handleFormResize(ScrollMetricsNotification notification) {
    if (notification.depth == 0) {
      _revealFocusedField();
    }
    return false;
  }

  void _revealFocusedField() {
    if (!mounted) {
      return;
    }
    final field = _loginFocusNode.hasFocus
        ? _loginFocusNode
        : _passwordFocusNode;
    final fieldContext = field.context;
    if (field.hasFocus && fieldContext != null) {
      Scrollable.ensureVisible(
        fieldContext,
        alignment: 0.5,
        duration: _scrollDuration,
        curve: _scrollCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) => BaseView<AuthPageViewModel>(
    createModel: widget.createModel,
    builder: (context, viewModel, child) {
      final theme = Theme.of(context);

      return Scaffold(
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        appBar: AppBar(
          titleTextStyle: TextStyle(
            fontSize: _titleFontSize,
            height: _titleHeightFactor,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
          centerTitle: true,
          title: const Text(_title),
          actions: [
            MenuButton(
              entries: [
                AppMenuAction(
                  title: 'Настройки',
                  onSelected: () =>
                      GoRouter.of(context).go('$authPageRoute/$settingsPath'),
                ),
                AppMenuAction(
                  title: 'Поддержать',
                  onSelected: () =>
                      GoRouter.of(context).go('$authPageRoute/$supportPath'),
                ),
                AppMenuAction(
                  title: 'О нас',
                  onSelected: () =>
                      GoRouter.of(context).go('$authPageRoute/$aboutPath'),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: ContentColumn(
            constraints: ContentColumn.settings,
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  _logo(context, constraints.maxHeight),
                  Expanded(child: _formCard(context, viewModel)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _formCard(BuildContext context, AuthPageViewModel viewModel) {
    final theme = Theme.of(context);
    final authErrorText = viewModel.authErrorText;
    final authError = authErrorText.isEmpty ? null : '$authErrorText!';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(_cardTopRadius),
        ),
        boxShadow: [
          BoxShadow(
            offset: Offset.zero,
            blurRadius: 10,
            color: theme.shadowColor.withValues(alpha: 0.2),
          ),
        ],
      ),
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _handleFormResize,
        child: SingleChildScrollView(
          controller: _formScrollController,
          padding: const EdgeInsets.fromLTRB(
            _cardHorizontalPadding,
            _cardTopPadding,
            _cardHorizontalPadding,
            _cardBottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthErrorText(text: authError, boldPrefix: 'Ошибка: '),
              const SizedBox(height: _errorToFieldPadding),
              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _loginField(),
                    _passwordField(viewModel),
                    const SizedBox(height: _buttonTopPadding),
                    _loginButton(context, viewModel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginField() => AuthTextField(
    controller: _loginTextController,
    focusNode: _loginFocusNode,
    labelText: 'Логин',
    errorText: _validateInputOrElseReturnError(_InputType.login),
    obscured: false,
    autofillHints: const [AutofillHints.username],
    textInputAction: TextInputAction.next,
    onSubmitted: (value) => _passwordFocusNode.requestFocus(),
  );

  Widget _passwordField(AuthPageViewModel viewModel) => AuthTextField(
    controller: _passwordTextController,
    focusNode: _passwordFocusNode,
    labelText: 'Пароль',
    errorText: _validateInputOrElseReturnError(_InputType.password),
    obscured: true,
    autofillHints: const [AutofillHints.password],
    textInputAction: TextInputAction.done,
    onSubmitted: (value) => _submit(viewModel),
  );

  Widget _loginButton(BuildContext context, AuthPageViewModel viewModel) {
    final theme = Theme.of(context);

    return WideButton(
      onPressed: () => _submit(viewModel),
      child: viewModel.state == ViewState.busy
          ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                color: theme.colorScheme.onPrimary,
                strokeWidth: 2.5,
              ),
            )
          : Text(
              _buttonText,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimary,
              ),
            ),
    );
  }

  Widget _logo(BuildContext context, double availableHeight) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final space = availableHeight - _minCardHeight;
    final height = (space - _titleBlockHeight).clamp(0.0, _maxLogoHeight);

    // Ограничиваем и промежуточные кадры анимации при повороте экрана.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: space.clamp(0.0, _maxLogoHeight + _logoTopPadding),
      ),
      child: AnimatedContainer(
        duration: _resizeDuration,
        curve: _resizeCurve,
        height: _logoTopPadding + (keyboardVisible ? 0 : height),
        padding: const EdgeInsets.only(top: _logoTopPadding),
        child: AspectRatio(
          aspectRatio: _logoAspectRatio,
          child: SvgPicture.asset(
            _logoAssetPath,
            fit: BoxFit.contain,
            colorMapper: _AuthLogoColorMapper(Theme.of(context).colorScheme),
          ),
        ),
      ),
    );
  }

  void _scrollFormToTop() {
    if (!_formScrollController.hasClients) {
      return;
    }

    _formScrollController.animateTo(
      0,
      duration: _scrollDuration,
      curve: _scrollCurve,
    );
  }

  Future<void> _submit(AuthPageViewModel viewModel) async {
    if (viewModel.state == ViewState.busy) {
      return;
    }

    setState(() {
      _hasSubmittedOnce = true;
    });

    if (_validateInputOrElseReturnError(_InputType.login) != null) {
      _loginFocusNode.requestFocus();
      return;
    }

    if (_validateInputOrElseReturnError(_InputType.password) != null) {
      _passwordFocusNode.requestFocus();
      return;
    }

    final isLoginSuccess = await viewModel.login(
      _loginTextController.text,
      _passwordTextController.text,
    );

    if (!mounted) {
      return;
    }

    if (!isLoginSuccess) {
      _scrollFormToTop();
      return;
    }

    TextInput.finishAutofillContext(shouldSave: true);
    GoRouter.of(context).go(loadingPageRoute);
  }

  String? _validateInputOrElseReturnError(_InputType type) {
    final value = type == _InputType.login
        ? _loginTextController.text
        : _passwordTextController.text;

    if (_hasSubmittedOnce && value.isEmpty) {
      return 'Введите ${type == _InputType.login ? 'логин' : 'пароль'}!';
    }

    if (type == _InputType.login && value.contains(' ')) {
      return 'Пробелы не допустимы!';
    }

    return null;
  }

  Future<void> _showFirstTimeOpenDialogs() async {
    if (!await widget.appOpenTracker.isFirstTimeOpenOnVersion()) {
      return;
    }

    if (!mounted) {
      return;
    }

    await showAnalyticsConfirmation(context);

    if (!mounted) {
      return;
    }

    await showChangelogDialog(context);
  }
}

class _AuthLogoColorMapper extends ColorMapper {
  final ColorScheme colors;

  const _AuthLogoColorMapper(this.colors);

  Color _accentTint(double amount) =>
      Color.lerp(colors.surfaceContainerLowest, colors.primary, amount)!;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color.toARGB32()) {
    0xFF1D60AD => colors.primary,
    0xFF61A9FF =>
      colors.brightness == Brightness.dark
          ? colors.onPrimary
          : colors.primaryContainer,
    0xFF283252 => colors.onSurface,
    0xFFA8BAE0 => _accentTint(0.36),
    0xFFC6D3ED => _accentTint(0.23),
    0xFFE5EAF2 => _accentTint(0.10),
    0xFFF2F7FC => colors.surfaceContainerLow,
    0xFFF9F9F9 => colors.onPrimary,
    0xFFFFFFFF => colors.surfaceBright,
    _ => color,
  };

  @override
  bool operator ==(Object other) =>
      other is _AuthLogoColorMapper && other.colors == colors;

  @override
  int get hashCode => colors.hashCode;
}
