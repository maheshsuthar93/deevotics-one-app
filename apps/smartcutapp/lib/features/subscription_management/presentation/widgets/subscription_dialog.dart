import 'dart:math' as math;

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

class SubscriptionModalRequest {
  SubscriptionModalRequest(this.builder, this.controllers);

  static final Map<String, SubscriptionModalRequest> _requests = {};
  static int _sequence = 0;

  final WidgetBuilder builder;
  final List<TextEditingController> controllers;

  static String register(
    WidgetBuilder builder,
    List<TextEditingController> controllers,
  ) {
    final id = '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';
    _requests[id] = SubscriptionModalRequest(builder, controllers);
    return id;
  }

  static SubscriptionModalRequest? lookup(String id) => _requests[id];

  static void release(String id) {
    final request = _requests.remove(id);
    for (final controller in request?.controllers ?? const []) {
      controller.dispose();
    }
  }
}

class SubscriptionModalHost extends StatefulWidget {
  const SubscriptionModalHost({super.key, required this.requestId});

  final String requestId;

  @override
  State<SubscriptionModalHost> createState() => _SubscriptionModalHostState();
}

class _SubscriptionModalHostState extends State<SubscriptionModalHost> {
  @override
  Widget build(BuildContext context) {
    final request = SubscriptionModalRequest.lookup(widget.requestId);
    return request?.builder(context) ??
        const Scaffold(
          backgroundColor: AppColors.transparent,
          body: Center(child: Text('This form is no longer available.')),
        );
  }

  @override
  void dispose() {
    SubscriptionModalRequest.release(widget.requestId);
    super.dispose();
  }
}

class SubscriptionDialog extends StatefulWidget {
  const SubscriptionDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    required this.onClose,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;
  final VoidCallback onClose;

  @override
  State<SubscriptionDialog> createState() => _SubscriptionDialogState();
}

class _SubscriptionDialogState extends State<SubscriptionDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveHelper.getScreenType(context);
    final isSmall = screenType != ScreenType.desktop;
    final screenSize = MediaQuery.sizeOf(context);
    final availableHeight =
        (screenSize.height - MediaQuery.viewInsetsOf(context).vertical - 32)
            .clamp(320.0, screenSize.height);
    final height = math.min(
      ResponsiveHelper.determineDialogHeight(screenType),
      availableHeight,
    );

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Center(
        child: Container(
          width: isSmall ? double.maxFinite : AppSize.dialogWidth,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              DialogHeaderWidget(title: widget.title, onClose: widget.onClose),
              const SizedBox(height: 12),
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(right: 8, bottom: 4),
                    child: SizedBox(
                      width: double.infinity,
                      child: widget.content,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (
                    var index = 0;
                    index < widget.actions.length;
                    index++
                  ) ...[
                    if (index > 0) const SizedBox(width: 12),
                    widget.actions[index],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SubscriptionFieldGrid extends StatelessWidget {
  const SubscriptionFieldGrid({
    super.key,
    required this.children,
    this.fullWidthIndexes = const {},
  });

  final List<Widget> children;
  final Set<int> fullWidthIndexes;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 12.0;
      final screenType = ResponsiveHelper.getScreenType(context);
      final columns =
          screenType == ScreenType.desktop && constraints.maxWidth >= 560
          ? 2
          : 1;
      final columnWidth = columns == 1
          ? constraints.maxWidth
          : (constraints.maxWidth - spacing) / columns;

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (var index = 0; index < children.length; index++)
            SizedBox(
              width: fullWidthIndexes.contains(index)
                  ? constraints.maxWidth
                  : columnWidth,
              child: children[index],
            ),
        ],
      );
    },
  );
}
