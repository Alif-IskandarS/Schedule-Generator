import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import '../model/schedule.dart';

class SummaryPage extends StatefulWidget {
  final List<Schedule> schedules;

  const SummaryPage({super.key, required this.schedules});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  // final Gemini gemini = Gemini.instance;
  String? _summary;
  bool _isLoading = true;
  String? _error;
  bool _loaded = false;

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  if (!_loaded) {
    _loaded = true;
    _generateSummary();
  }
}


  Future<void> _generateSummary() async {
    if (widget.schedules.isEmpty) {
      setState(() {
        _summary =
            "You don't have any schedules yet. Add some to get a summary!";
        _isLoading = false;
      });
      return;
    }

    final scheduleText = widget.schedules
        .map(
          (s) => "- ${s.time.format(context)}: ${s.title} (${s.description})",
        )
        .join("\n");

    final prompt =
        """
Summarize my daily schedule and give me some productivity advice or motivation based on it.
Keep it concise but encouraging.

My schedule:
$scheduleText
""";

    try {
final response = await Gemini.instance
    .text(prompt)
    .timeout(const Duration(seconds: 20));

if (!mounted) return;
setState(() {
  _summary = response?.output ?? "No response.";
  _isLoading = false;
});


    } catch (e) {
      setState(() {
        _error = "Error generating summary: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Daily Summary'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SHeader(text: 'Analyzing your day...'),
                    ],
                  ),
                )
              : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Gemini AI Summary',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                  ),
                                ],
                              ),
                              const Divider(height: 32),
                              Text(
                                _summary ?? '',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _generateSummary,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh Summary'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class SHeader extends StatelessWidget {
  final String text;
  const SHeader({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
