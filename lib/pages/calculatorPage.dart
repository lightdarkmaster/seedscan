import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _controller = TextEditingController();
  double? _result;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _calculate() {
    final raw = _controller.text.trim();
    final input = double.tryParse(raw);
    if (input == null || input < 0) {
      setState(() {
        _result = null;
        _errorText = 'Please enter a valid non-negative number.';
      });
      return;
    }
    setState(() {
      _result = input * 2;
      _errorText = null;
    });
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Harvest Calculator'),
        content: const Text(
          'Enter the number of viable seeds to estimate the expected harvest. '
          'This calculator uses the app\'s current estimate of 2 corn pieces per viable seed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + bottomNavClearance(context),
          ),
          children: [
            GlassPanel(
              padding: const EdgeInsets.all(20),
              borderRadius: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.leafGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.calculate_rounded,
                            color: AppColors.leafGreen, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Harvest estimator', style: theme.textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text(
                              'Turn a viable seed count into a quick harvest estimate.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline_rounded),
                        onPressed: _showInfoDialog,
                        tooltip: 'How this works',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.35),
                      child: Image.asset(
                        'assets/images/calculator.gif',
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onSubmitted: (_) => _calculate(),
                    decoration: const InputDecoration(
                      labelText: 'Number of viable seeds',
                      hintText: 'e.g. 25',
                      prefixIcon: Icon(Icons.grass_rounded),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(_errorText!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 16),
                  PrimaryGradientButton(
                    label: 'Calculate Harvest',
                    icon: Icons.auto_graph_rounded,
                    onPressed: _calculate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _result == null
                  ? GlassPanel(
                      key: const ValueKey('empty'),
                      padding: const EdgeInsets.all(18),
                      borderRadius: 22,
                      child: Row(
                        children: [
                          Icon(Icons.insights_outlined, color: AppColors.leafGreen),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Enter a value above to see the estimated harvest.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GlassPanel(
                      key: const ValueKey('result'),
                      padding: const EdgeInsets.all(20),
                      borderRadius: 22,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Estimated harvest', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.bottomLeft,
                                  child: Text(
                                    _result!.toStringAsFixed(
                                        _result! % 1 == 0 ? 0 : 2),
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.leafGreen,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text('corn pieces',
                                      style: theme.textTheme.titleMedium),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Based on ${_controller.text.trim()} viable seed(s) × 2.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
