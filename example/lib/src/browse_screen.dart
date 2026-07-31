import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';

import '../widgets/section_header.dart';
import 'extractor.dart';
import 'log.dart';
import 'result_screen.dart';

/// Browse the supported services and their kiosks (Trending, Music, …).
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  List<StreamingServiceInfo> _services = const [];
  List<KioskInfo> _kiosks = const [];
  int? _serviceId;
  bool _loadingServices = true;
  bool _loadingKiosks = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadingServices = true;
      _error = null;
    });
    try {
      Log.info('BrowseScreen', 'loading services');
      final services = await extractor.getServices();
      Log.info('BrowseScreen', 'got ${services.length} services');
      if (!mounted) return;
      final serviceId =
          _serviceId ?? (services.isEmpty ? 0 : services.first.id);
      setState(() {
        _services = services;
        _serviceId = serviceId;
        _loadingServices = false;
      });
      await _loadKiosks(serviceId);
    } catch (e) {
      Log.error('BrowseScreen', 'load services failed', e);
      if (!mounted) return;
      setState(() {
        _loadingServices = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadKiosks(int serviceId) async {
    setState(() {
      _loadingKiosks = true;
      _kiosks = const [];
    });
    try {
      Log.debug('BrowseScreen', 'loading kiosks for service $serviceId');
      final kiosks = await extractor.getKiosks(serviceId: serviceId);
      Log.debug('BrowseScreen', 'got ${kiosks.length} kiosks');
      if (!mounted) return;
      setState(() {
        _kiosks = kiosks;
        _loadingKiosks = false;
      });
    } catch (e) {
      Log.error('BrowseScreen', 'load kiosks failed', e);
      if (!mounted) return;
      setState(() {
        _loadingKiosks = false;
        _error = '$e';
      });
    }
  }

  Future<void> _openKiosk(KioskInfo kiosk) async {
    final serviceId = _serviceId;
    if (serviceId == null) return;
    try {
      Log.debug('BrowseScreen', 'opening kiosk ${kiosk.id}');
      final page = await extractor.getKiosk(kiosk.id, serviceId: serviceId);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultListScreen(
            title: kiosk.name.isEmpty ? kiosk.id : kiosk.name,
            firstPage: page,
            loadMore: extractor.loadMore,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Browse')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loadingServices) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const SectionHeader('Service'),
        if (_services.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No services registered'),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<int>(
              initialValue: _serviceId,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final service in _services)
                  DropdownMenuItem<int>(
                    value: service.id,
                    child: Text(service.name),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _serviceId = value);
                _loadKiosks(value);
              },
            ),
          ),
        const SectionHeader('Kiosks'),
        if (_loadingKiosks)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_kiosks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('This service has no kiosks.'),
          )
        else
          for (final kiosk in _kiosks)
            ListTile(
              leading: const Icon(Icons.trending_up),
              title: Text(kiosk.name.isEmpty ? kiosk.id : kiosk.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openKiosk(kiosk),
            ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: TextButton(
                onPressed: () {
                  final id = _serviceId;
                  if (id != null) _loadKiosks(id);
                },
                child: Text('Retry kiosks ($_error)'),
              ),
            ),
          ),
      ],
    );
  }
}
