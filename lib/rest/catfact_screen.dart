import 'package:flutter/material.dart';
import 'catfact_service.dart';

class CatFactScreen extends StatefulWidget {
  const CatFactScreen({super.key});

  @override
  State<CatFactScreen> createState() => _CatFactScreenState();
}

class _CatFactScreenState extends State<CatFactScreen> with SingleTickerProviderStateMixin {
  String? fact;
  bool loading = true;
  String? error;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    fetchFact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> fetchFact() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final fetchedFact = await CatFactService.fetchCatFact();
      setState(() {
        fact = fetchedFact;
        loading = false;
      });
      _controller.forward(from: 0);
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Datos random de gatos (REST)')),
      backgroundColor: Colors.blueGrey[50],
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : FadeTransition(
                opacity: _fadeAnim,
                child: error != null
                    ? Card(
                        color: Colors.red[100],
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
                        ),
                      )
                    : Card(
                        elevation: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.pets, color: Colors.blue, size: 48),
                              const SizedBox(height: 16),
                              Text(
                                fact ?? '',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: fetchFact,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Obtener otro dato'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[700],
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
      ),
    );
  }
}
