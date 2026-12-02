import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

/// A picture or diagram on a question or an option (release 2.1). Tap to open it full screen and pinch to zoom.
/// The description is read by screen readers and shown in place of the picture when it cannot load (offline),
/// so the question can still be answered.
class QuestionImage extends StatefulWidget {
  const QuestionImage({
    super.key,
    required this.url,
    this.alt,
    this.maxHeight = 240,
  });

  final String url;
  final String? alt;
  final double maxHeight;

  @override
  State<QuestionImage> createState() => _QuestionImageState();
}

class _QuestionImageState extends State<QuestionImage> {
  int _attempt = 0;

  String get _label {
    final alt = widget.alt?.trim();
    return alt == null || alt.isEmpty ? 'Picture for this question' : alt;
  }

  void _open() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _ZoomView(url: widget.url, label: _label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      image: true,
      label: _label,
      hint: 'Opens the picture full screen',
      button: true,
      child: InkWell(
        onTap: _open,
        borderRadius: BorderRadius.circular(HmRadius.md),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: widget.maxHeight),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(HmRadius.md),
            child: Image.network(
              widget.url,
              key: ValueKey(_attempt),
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : SizedBox(
                      height: 120,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: progress.expectedTotalBytes == null
                              ? null
                              : progress.cumulativeBytesLoaded /
                                    progress.expectedTotalBytes!,
                        ),
                      ),
                    ),
              errorBuilder: (context, _, _) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(HmSpace.md),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outline),
                  borderRadius: BorderRadius.circular(HmRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'The picture did not load. What it shows:',
                      style: text.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(_label, style: text.bodyMedium),
                    TextButton(
                      onPressed: () => setState(() => _attempt++),
                      child: const Text('Load picture again'),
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
}

class _ZoomView extends StatelessWidget {
  const _ZoomView({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Picture')),
    body: Column(
      children: [
        Expanded(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: Image.network(
                url,
                semanticLabel: label,
                fit: BoxFit.contain,
                errorBuilder: (context, _, _) => Padding(
                  padding: const EdgeInsets.all(HmSpace.xl),
                  child: Text(label),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(HmSpace.lg),
          child: Text(
            'Pinch to zoom. $label',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}
