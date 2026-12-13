import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

/// Mobile replacement for the `<iframe>` PDF preview in the frontend.
class PdfPreview extends StatefulWidget {
  final Uint8List bytes;

  const PdfPreview({super.key, required this.bytes});

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: PdfDocument.openData(widget.bytes),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(
      controller: _controller,
      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        pageLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, error) => PreviewPlaceholder(
          text: 'Preview not available',
          details: error.toString(),
        ),
      ),
    );
  }
}

class PreviewPlaceholder extends StatelessWidget {
  final String text;
  final String? details;

  const PreviewPlaceholder({super.key, required this.text, this.details});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.picture_as_pdf,
              size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(text),
          if (details != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(details!,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
