import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:deevotics_one/shared/shared.dart' hide CompanyModel;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

String? normalizedBrandColor(String? input) {
  final text = (input ?? '').trim().toUpperCase();
  if (!RegExp(r'^#?([A-F0-9]{3}|[A-F0-9]{6})$').hasMatch(text)) return null;
  final digits = text.replaceFirst('#', '');
  return '#${digits.length == 3 ? digits.split('').map((c) => c + c).join() : digits}';
}

class QuotationBrandingDraft {
  QuotationBrandingDraft(CompanyModel? company)
    : primary = normalizedBrandColor(company?.primaryColor) ?? '',
      secondary = normalizedBrandColor(company?.secondaryColor) ?? '',
      logo = company?.quotationLogoUrl;
  String primary, secondary;
  String? logo;
  bool picking = false;
  Map<String, String?> toJson() => {
    'primaryColor': normalizedBrandColor(primary),
    'secondaryColor': normalizedBrandColor(secondary),
    'quotationLogoUrl': logo,
  };
}

// PDFKit accepts PNG/JPEG data URLs. Keep original bytes whenever they fit.
Future<String> quotationLogoData(Uint8List bytes) async {
  final png =
      bytes.length >= 8 &&
      bytes[0] == 137 &&
      bytes[1] == 80 &&
      bytes[2] == 78 &&
      bytes[3] == 71;
  final jpeg =
      bytes.length >= 3 &&
      bytes[0] == 255 &&
      bytes[1] == 216 &&
      bytes[2] == 255;
  if (!png && !jpeg) throw const FormatException();
  // Encoded ImageDescriptor dimensions are unavailable on Flutter Web.
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      const maxBytes =
          59982; // 80,000 characters including the data URL prefix.
      if (bytes.length <= maxBytes) {
        return 'data:image/${png ? "png" : "jpeg"};base64,${base64Encode(bytes)}';
      }
      final source = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      final paint = Paint()..filterQuality = FilterQuality.medium;
      for (final size in [512, 320, 224, 160, 112]) {
        final scale = math.min(1.0, size / source.longestSide);
        final width = math.max(1, (image.width * scale).round());
        final height = math.max(1, (image.height * scale).round());
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawImageRect(
          image,
          source,
          Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
          paint,
        );
        final picture = recorder.endRecording();
        try {
          final resized = await picture.toImage(width, height);
          try {
            final data = await resized.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (data != null && data.lengthInBytes <= maxBytes) {
              return 'data:image/png;base64,${base64Encode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes))}';
            }
          } finally {
            resized.dispose();
          }
        } finally {
          picture.dispose();
        }
      }
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
  throw const FormatException();
}

class QuotationBrandingFields extends StatefulWidget {
  const QuotationBrandingFields({super.key, required this.draft});
  final QuotationBrandingDraft draft;
  @override
  State<QuotationBrandingFields> createState() =>
      _QuotationBrandingFieldsState();
}

class _QuotationBrandingFieldsState extends State<QuotationBrandingFields> {
  QuotationBrandingDraft get draft => widget.draft;
  late final primary = TextEditingController(text: draft.primary);
  late final secondary = TextEditingController(text: draft.secondary);
  String? error;
  Uint8List? preview;

  @override
  void initState() {
    super.initState();
    primary.addListener(_changed);
    secondary.addListener(_changed);
    preview = _bytes(draft.logo);
  }

  Uint8List? _bytes(String? data) {
    if (data == null ||
        !RegExp(r'^data:image/(png|jpeg);base64,').hasMatch(data)) {
      return null;
    }
    try {
      return base64Decode(data.split(',').last);
    } on FormatException {
      return null;
    }
  }

  void _changed() => setState(() {
    draft.primary = primary.text;
    draft.secondary = secondary.text;
  });
  @override
  void dispose() {
    primary.dispose();
    secondary.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    if (draft.picking) return;
    final current = draft;
    setState(() {
      current.picking = true;
      error = null;
    });
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
      );
      if (file == null || !mounted) return;
      final data = await quotationLogoData(await file.readAsBytes());
      if (!mounted) return;
      current.logo = data;
      preview = _bytes(data);
    } catch (_) {
      if (mounted) {
        error = 'Could not read this logo. Choose a valid PNG or JPEG image.';
      }
    } finally {
      current.picking = false;
      if (mounted) setState(() {});
    }
  }

  Color _color(String hex) =>
      Color(int.parse('FF${hex.substring(1)}', radix: 16));
  Future<void> _pickColor(
    String label,
    Color initial,
    TextEditingController controller,
  ) async {
    var hsv = HSVColor.fromColor(initial);
    final result = await showDialog<Color>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Widget slider(
            String title,
            double value,
            double max,
            HSVColor Function(double) change,
          ) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyle.labelSmall.bold),
              Slider(
                value: value,
                max: max,
                label: title,
                onChanged: (v) => set(() => hsv = change(v)),
              ),
            ],
          );
          return AlertDialog(
            title: Text(label),
            scrollable: true,
            content: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: hsv.toColor(),
                      border: Border.all(color: AppColors.borderColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  slider('Hue', hsv.hue, 360, hsv.withHue),
                  slider('Saturation', hsv.saturation, 1, hsv.withSaturation),
                  slider('Brightness', hsv.value, 1, hsv.withValue),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ButtonWidget.primary(
                compact: true,
                label: 'Apply',
                onPressed: () => Navigator.pop(ctx, hsv.toColor()),
              ),
            ],
          );
        },
      ),
    );
    if (mounted && result != null) {
      controller.text =
          '#${result.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String fallback,
  ) {
    final color = _color(normalizedBrandColor(controller.text) ?? fallback);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormFieldWidget(
            labelText: label,
            hintText: fallback,
            controller: controller,
            prefixIcon: const Icon(Icons.tag, size: 16),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) =>
                (v ?? '').trim().isEmpty || normalizedBrandColor(v) != null
                ? null
                : 'Use #RGB or #RRGGBB',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: IconButton(
            tooltip: 'Pick ${label.toLowerCase()}',
            onPressed: () => _pickColor(label, color, controller),
            icon: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderColor),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      _field('Primary color', primary, '#17344A'),
      _field('Secondary color', secondary, '#087D78'),
    ];
    final fallback = Icon(
      Icons.business_outlined,
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Quotation branding', style: AppTextStyle.titleSmall.bold),
        Text(
          'These settings apply to quotation PDFs. Without a logo, the company name appears in its place.',
          style: AppTextStyle.bodySmall,
        ),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: 72,
              height: 64,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: preview == null
                  ? fallback
                  : Image.memory(
                      preview!,
                      fit: BoxFit.contain,
                      semanticLabel: 'Company logo',
                      cacheWidth: 144,
                      errorBuilder: (_, _, _) => fallback,
                    ),
            ),
            TextButton.icon(
              onPressed: draft.picking ? null : _pickLogo,
              icon: const Icon(Icons.upload_outlined, size: 18),
              label: Text(
                draft.picking
                    ? 'Loading…'
                    : draft.logo == null
                    ? 'Upload logo'
                    : 'Replace logo',
              ),
            ),
            if (draft.logo != null)
              TextButton(
                onPressed: draft.picking
                    ? null
                    : () => setState(() {
                        draft.logo = null;
                        preview = null;
                        error = null;
                      }),
                child: const Text('Remove logo'),
              ),
          ],
        ),
        Text(
          error ?? 'PNG or JPEG. Large images are resized automatically.',
          style: AppTextStyle.bodyXSmall.copyWith(
            color: error == null
                ? AppColors.textSecondary
                : AppColors.errorColor,
          ),
        ),
        LayoutBuilder(
          builder: (_, box) => box.maxWidth < 480
              ? Column(spacing: 12, children: colors)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    for (final field in colors) Expanded(child: field),
                  ],
                ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              primary.clear();
              secondary.clear();
            },
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Reset colors to PDF defaults'),
          ),
        ),
      ],
    );
  }
}
